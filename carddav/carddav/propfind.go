package carddav

import (
	"bytes"
	"encoding/xml"
	"fmt"
	"log"
	"net/http"

	carddav "github.com/adauguet/notebook-carddav/carddav/domain"
	"github.com/emersion/go-vcard"
)

func (s *Server) PropfindAddressBook(userId int64, propfind *carddav.Propfind, depth carddav.Depth) (*carddav.Multistatus, error) {
	var dataReq carddav.AddressDataRequest

	var resps []carddav.Response

	ab, err := s.Backend.AddressBook()
	if err != nil {
		return nil, err
	}

	resp, err := s.propfindAddressBook(propfind, ab)
	if err != nil {
		return nil, err
	}
	resps = append(resps, *resp)

	if depth != carddav.DepthZero {
		aos, err := s.Backend.ListAddressObjects(userId, &dataReq)
		log.Printf("address objects count: %d", len(aos))
		if err != nil {
			return nil, err
		}

		for _, ao := range aos {
			resp, err := s.propfindAddressObject(propfind, &ao)
			if err != nil {
				return nil, err
			}
			resps = append(resps, *resp)
		}
	}

	return carddav.NewMultistatus(resps...), nil
}

func (s *Server) propfindAddressBook(propfind *carddav.Propfind, ab *carddav.AddressBook) (*carddav.Response, error) {
	props := map[xml.Name]PropfindFunc{
		carddav.ResourceTypeName: func(*carddav.RawXMLValue) (interface{}, error) {
			return carddav.NewResourceType(carddav.CollectionName, addressBookName), nil
		},
		carddav.DisplayNameName: func(*carddav.RawXMLValue) (interface{}, error) {
			return &carddav.DisplayName{Name: ab.Name}, nil
		},
		addressBookDescriptionName: func(*carddav.RawXMLValue) (interface{}, error) {
			return &addressbookDescription{Description: ab.Description}, nil
		},
		supportedAddressDataName: func(*carddav.RawXMLValue) (interface{}, error) {
			return &supportedAddressData{
				Types: []addressDataType{
					{ContentType: vcard.MIMEType, Version: "3.0"},
					{ContentType: vcard.MIMEType, Version: "4.0"},
				},
			}, nil
		},
		// TODO: this is a principal property
		addressBookHomeSetName: func(*carddav.RawXMLValue) (interface{}, error) {
			return &addressbookHomeSet{Href: carddav.Href{Path: ab.HomeSet}}, nil
		},
		carddav.PrincipalURLName: func(*carddav.RawXMLValue) (interface{}, error) {
			return &carddav.PrincipalURL{Href: carddav.Href{Path: ab.PrincipalURL}}, nil
		},
		// TODO: this should be set on all resources
		carddav.CurrentUserPrincipalName: func(*carddav.RawXMLValue) (interface{}, error) {
			return &carddav.CurrentUserPrincipal{Href: carddav.Href{Path: ab.CurrentUserPrincipal}}, nil
		},
	}

	if ab.MaxResourceSize > 0 {
		props[maxResourceSizeName] = func(*carddav.RawXMLValue) (interface{}, error) {
			return &maxResourceSize{Size: ab.MaxResourceSize}, nil
		}
	}

	return newPropfindResponse("/propfind-response-path/", propfind, props)
}

func (s *Server) propfindAddressObject(propfind *carddav.Propfind, ao *carddav.AddressObject) (*carddav.Response, error) {
	props := map[xml.Name]PropfindFunc{
		carddav.GetContentTypeName: func(*carddav.RawXMLValue) (interface{}, error) {
			return &carddav.GetContentType{Type: vcard.MIMEType}, nil
		},
		// TODO: address-data can only be used in REPORT requests
		addressDataName: func(*carddav.RawXMLValue) (interface{}, error) {
			var buf bytes.Buffer
			if err := vcard.NewEncoder(&buf).Encode(ao.Card); err != nil {
				return nil, err
			}
			return &addressDataResp{Data: buf.Bytes()}, nil
		},
	}

	if !ao.ModTime.IsZero() {
		props[carddav.GetLastModifiedName] = func(*carddav.RawXMLValue) (interface{}, error) {
			return &carddav.GetLastModified{LastModified: carddav.Time(ao.ModTime)}, nil
		}
	}

	if ao.ETag != "" {
		props[carddav.GetETagName] = func(*carddav.RawXMLValue) (interface{}, error) {
			return &carddav.GetETag{ETag: carddav.ETag(ao.ETag)}, nil
		}
	}

	return newPropfindResponse(ao.Path, propfind, props)
}

type PropfindFunc func(raw *carddav.RawXMLValue) (interface{}, error)

func newPropfindResponse(path string, propfind *carddav.Propfind, props map[xml.Name]PropfindFunc) (*carddav.Response, error) {
	resp := carddav.NewOKResponse(path)

	if _, ok := props[carddav.ResourceTypeName]; !ok {
		props[carddav.ResourceTypeName] = func(*carddav.RawXMLValue) (interface{}, error) {
			return carddav.NewResourceType(), nil
		}
	}

	if propfind.PropName != nil {
		for xmlName := range props {
			emptyVal := carddav.NewRawXMLElement(xmlName, nil, nil)
			if err := resp.EncodeProp(http.StatusOK, emptyVal); err != nil {
				return nil, err
			}
		}
	} else if propfind.AllProp != nil {
		// TODO: add support for propfind.Include
		for xmlName, f := range props {
			emptyVal := carddav.NewRawXMLElement(xmlName, nil, nil)

			val, err := f(emptyVal)

			code := http.StatusOK
			if err != nil {
				// TODO: don't throw away error message here
				code = carddav.HTTPErrorFromError(err).Code
				val = emptyVal
			}

			if err := resp.EncodeProp(code, val); err != nil {
				return nil, err
			}
		}
	} else if prop := propfind.Prop; prop != nil {
		for _, raw := range prop.Raw {
			xmlName, ok := raw.XMLName()
			if !ok {
				continue
			}

			emptyVal := carddav.NewRawXMLElement(xmlName, nil, nil)

			var code int
			var val interface{} = emptyVal
			f, ok := props[xmlName]
			if ok {
				if v, err := f(&raw); err != nil {
					// TODO: don't throw away error message here
					code = carddav.HTTPErrorFromError(err).Code
				} else {
					code = http.StatusOK
					val = v
				}
			} else {
				code = http.StatusNotFound
			}

			if err := resp.EncodeProp(code, val); err != nil {
				return nil, err
			}
		}
	} else {
		return nil, fmt.Errorf("webdav: request missing propname, allprop or prop element")
	}

	return resp, nil
}
