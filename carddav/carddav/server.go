package carddav

import (
	"bytes"
	"encoding/xml"
	"mime"
	"net/http"
	"strings"

	"github.com/emersion/go-vcard"
	"github.com/gin-gonic/gin"
)

// Backend is a CardDAV server backend.
type Backend interface {
	AddressBook() (*AddressBook, error)
	GetAddressObject(path string, req *AddressDataRequest) (*AddressObject, error)
	ListAddressObjects(req *AddressDataRequest) ([]AddressObject, error)
}

// Handler handles CardDAV HTTP requests. It can be used to create a CardDAV
// server.
type Handler struct {
	Backend Backend
}

const PROPFIND = "PROPFIND"
const REPORT = "REPORT"

func (h *Handler) Run() {
	r := gin.Default()

	r.Use(gin.BasicAuth(gin.Accounts{
		"antoine": "coucou",
	}))

	r.Handle(PROPFIND, "/.well-known/carddav", func(c *gin.Context) {
		c.Redirect(http.StatusMovedPermanently, "/carddav")
	})

	dav := r.Group("/carddav")
	{
		dav.Handle(PROPFIND, "/", h.HandlePropfindAddressBook)
		dav.Handle(REPORT, "/", h.HandleReport)
	}

	adauguet := r.Group("/adauguet")
	{
		adauguet.OPTIONS("/", h.HandleOptions)
		adauguet.GET("/", h.HandleGet)
		adauguet.Handle(PROPFIND, "/", h.HandlePropfindAddressBook)
		adauguet.Handle(REPORT, "/", h.HandleReport)

		id := adauguet.Group("/:id")
		{
			id.PUT("/", methodNotAllowed)
			id.DELETE("/", methodNotAllowed)
		}
	}

	r.Run()
}

func methodNotAllowed(c *gin.Context) {
	c.Status(http.StatusMethodNotAllowed)
}

func ServeError(w http.ResponseWriter, err error) {
	code := http.StatusInternalServerError
	if httpErr, ok := err.(*HTTPError); ok {
		code = httpErr.Code
	}
	http.Error(w, err.Error(), code)
}

func DecodeXMLRequest(r *http.Request, v interface{}) error {
	t, _, _ := mime.ParseMediaType(r.Header.Get("Content-Type"))
	if t != "application/xml" && t != "text/xml" {
		return HTTPErrorf(http.StatusBadRequest, "webdav: expected application/xml request")
	}

	if err := xml.NewDecoder(r.Body).Decode(v); err != nil {
		return &HTTPError{http.StatusBadRequest, err}
	}
	return nil
}

func ServeXML(w http.ResponseWriter) *xml.Encoder {
	w.Header().Add("Content-Type", "text/xml; charset=\"utf-8\"")
	w.Write([]byte(xml.Header))
	return xml.NewEncoder(w)
}

func ServeMultistatus(w http.ResponseWriter, ms *Multistatus) error {
	// TODO: streaming
	w.WriteHeader(http.StatusMultiStatus)
	return ServeXML(w).Encode(ms)
}

func (h *Handler) HandleOptions(c *gin.Context) {
	caps, allow, err := h.Options(c.Request)
	if err != nil {
		ServeError(c.Writer, err)
		return
	}

	const Class1 = "1"
	const Class3 = "3"

	caps = append([]string{Class1, Class3}, caps...)

	c.Header("DAV", strings.Join(caps, ", "))
	c.Header("Allow", strings.Join(allow, ", "))
	c.Status(http.StatusNoContent)
}

func (h *Handler) HandlePropfindAddressBook(c *gin.Context) {
	var propfind Propfind
	if err := DecodeXMLRequest(c.Request, &propfind); err != nil {
		ServeError(c.Writer, err)
		return
	}

	depth := DepthInfinity
	if s := c.Request.Header.Get("Depth"); s != "" {
		var err error
		depth, err = ParseDepth(s)
		if err != nil {
			ServeError(c.Writer, &HTTPError{http.StatusBadRequest, err})
			return
		}
	}

	ms, err := h.PropfindAddressBook(c.Request, &propfind, depth)
	if err != nil {
		ServeError(c.Writer, err)
		return
	}

	ServeMultistatus(c.Writer, ms)
}

func (h *Handler) HandleReport(c *gin.Context) {
	var report reportReq
	if err := DecodeXMLRequest(c.Request, &report); err != nil {
		ServeError(c.Writer, err)
		return
	}
	if report.Multiget != nil {
		err := h.handleMultiget(c.Writer, report.Multiget)
		if err != nil {
			ServeError(c.Writer, err)
			return
		} else {
			return
		}
	}
	err := HTTPErrorf(http.StatusBadRequest, "carddav: expected addressbook-query or addressbook-multiget element in REPORT request")
	ServeError(c.Writer, err)
}

func decodeAddressDataReq(addressData *addressDataReq) (*AddressDataRequest, error) {
	if addressData.Allprop != nil && len(addressData.Props) > 0 {
		return nil, HTTPErrorf(http.StatusBadRequest, "carddav: only one of allprop or prop can be specified in address-data")
	}

	req := &AddressDataRequest{AllProp: addressData.Allprop != nil}
	for _, p := range addressData.Props {
		req.Props = append(req.Props, p.Name)
	}
	return req, nil
}

func (h *Handler) handleMultiget(w http.ResponseWriter, multiget *addressbookMultiget) error {
	var dataReq AddressDataRequest
	if multiget.Prop != nil {
		var addressData addressDataReq
		if err := multiget.Prop.Decode(&addressData); err != nil && !IsNotFound(err) {
			return err
		}
		decoded, err := decodeAddressDataReq(&addressData)
		if err != nil {
			return err
		}
		dataReq = *decoded
	}

	var resps []Response
	for _, href := range multiget.Hrefs {
		ao, err := h.Backend.GetAddressObject(href.Path, &dataReq)
		if err != nil {
			return err // TODO: create Response with error
		}

		propfind := Propfind{
			Prop:     multiget.Prop,
			AllProp:  multiget.AllProp,
			PropName: multiget.PropName,
		}
		resp, err := h.propfindAddressObject(&propfind, ao)
		if err != nil {
			return err
		}
		resps = append(resps, *resp)
	}

	ms := NewMultistatus(resps...)
	return ServeMultistatus(w, ms)
}

func (h *Handler) Options(r *http.Request) (caps []string, allow []string, err error) {
	caps = []string{"addressbook"}

	if r.URL.Path == "/" {
		return caps, []string{http.MethodOptions, PROPFIND, REPORT}, nil
	}

	return caps, []string{
		http.MethodOptions,
		http.MethodHead,
		http.MethodGet,
		PROPFIND,
	}, nil
}

func (h *Handler) HandleGet(c *gin.Context) {
	if c.Request.URL.Path == "/" {
		ServeError(c.Writer, &HTTPError{Code: http.StatusMethodNotAllowed})
		return
	}

	var dataReq AddressDataRequest
	if c.Request.Method != http.MethodHead {
		dataReq.AllProp = true
	}
	ao, err := h.Backend.GetAddressObject(c.Request.URL.Path, &dataReq)
	if err != nil {
		ServeError(c.Writer, err)
		return
	}

	c.Writer.Header().Set("Content-Type", vcard.MIMEType)
	// TODO: set ETag, Last-Modified

	if c.Request.Method != http.MethodHead {
		err := vcard.NewEncoder(c.Writer).Encode(ao.Card)
		if err != nil {
			ServeError(c.Writer, err)
		}
	}
}

func (h *Handler) PropfindAddressBook(r *http.Request, propfind *Propfind, depth Depth) (*Multistatus, error) {
	var dataReq AddressDataRequest

	var resps []Response

	ab, err := h.Backend.AddressBook()
	if err != nil {
		return nil, err
	}

	resp, err := h.propfindAddressBook(propfind, ab)
	if err != nil {
		return nil, err
	}
	resps = append(resps, *resp)

	if depth != DepthZero {
		aos, err := h.Backend.ListAddressObjects(&dataReq)
		if err != nil {
			return nil, err
		}

		for _, ao := range aos {
			resp, err := h.propfindAddressObject(propfind, &ao)
			if err != nil {
				return nil, err
			}
			resps = append(resps, *resp)
		}
	}

	return NewMultistatus(resps...), nil
}

func (h *Handler) propfindAddressBook(propfind *Propfind, ab *AddressBook) (*Response, error) {
	props := map[xml.Name]PropfindFunc{
		ResourceTypeName: func(*RawXMLValue) (interface{}, error) {
			return NewResourceType(CollectionName, addressBookName), nil
		},
		DisplayNameName: func(*RawXMLValue) (interface{}, error) {
			return &DisplayName{Name: ab.Name}, nil
		},
		addressBookDescriptionName: func(*RawXMLValue) (interface{}, error) {
			return &addressbookDescription{Description: ab.Description}, nil
		},
		supportedAddressDataName: func(*RawXMLValue) (interface{}, error) {
			return &supportedAddressData{
				Types: []addressDataType{
					{ContentType: vcard.MIMEType, Version: "3.0"},
					{ContentType: vcard.MIMEType, Version: "4.0"},
				},
			}, nil
		},
		// TODO: this is a principal property
		addressBookHomeSetName: func(*RawXMLValue) (interface{}, error) {
			return &addressbookHomeSet{Href: Href{Path: ab.HomeSet}}, nil
		},
		PrincipalURLName: func(*RawXMLValue) (interface{}, error) {
			return &PrincipalURL{Href: Href{Path: ab.PrincipalURL}}, nil
		},
		// TODO: this should be set on all resources
		CurrentUserPrincipalName: func(*RawXMLValue) (interface{}, error) {
			return &CurrentUserPrincipal{Href: Href{Path: ab.CurrentUserPrincipal}}, nil
		},
	}

	if ab.MaxResourceSize > 0 {
		props[maxResourceSizeName] = func(*RawXMLValue) (interface{}, error) {
			return &maxResourceSize{Size: ab.MaxResourceSize}, nil
		}
	}

	return NewPropfindResponse("/adauguet/", propfind, props)
}

func (h *Handler) propfindAddressObject(propfind *Propfind, ao *AddressObject) (*Response, error) {
	props := map[xml.Name]PropfindFunc{
		GetContentTypeName: func(*RawXMLValue) (interface{}, error) {
			return &GetContentType{Type: vcard.MIMEType}, nil
		},
		// TODO: address-data can only be used in REPORT requests
		addressDataName: func(*RawXMLValue) (interface{}, error) {
			var buf bytes.Buffer
			if err := vcard.NewEncoder(&buf).Encode(ao.Card); err != nil {
				return nil, err
			}
			return &addressDataResp{Data: buf.Bytes()}, nil
		},
	}

	if !ao.ModTime.IsZero() {
		props[GetLastModifiedName] = func(*RawXMLValue) (interface{}, error) {
			return &GetLastModified{LastModified: Time(ao.ModTime)}, nil
		}
	}

	if ao.ETag != "" {
		props[GetETagName] = func(*RawXMLValue) (interface{}, error) {
			return &GetETag{ETag: ETag(ao.ETag)}, nil
		}
	}

	return NewPropfindResponse(ao.Path, propfind, props)
}

type PropfindFunc func(raw *RawXMLValue) (interface{}, error)

func NewPropfindResponse(path string, propfind *Propfind, props map[xml.Name]PropfindFunc) (*Response, error) {
	resp := NewOKResponse(path)

	if _, ok := props[ResourceTypeName]; !ok {
		props[ResourceTypeName] = func(*RawXMLValue) (interface{}, error) {
			return NewResourceType(), nil
		}
	}

	if propfind.PropName != nil {
		for xmlName := range props {
			emptyVal := NewRawXMLElement(xmlName, nil, nil)
			if err := resp.EncodeProp(http.StatusOK, emptyVal); err != nil {
				return nil, err
			}
		}
	} else if propfind.AllProp != nil {
		// TODO: add support for propfind.Include
		for xmlName, f := range props {
			emptyVal := NewRawXMLElement(xmlName, nil, nil)

			val, err := f(emptyVal)

			code := http.StatusOK
			if err != nil {
				// TODO: don't throw away error message here
				code = HTTPErrorFromError(err).Code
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

			emptyVal := NewRawXMLElement(xmlName, nil, nil)

			var code int
			var val interface{} = emptyVal
			f, ok := props[xmlName]
			if ok {
				if v, err := f(&raw); err != nil {
					// TODO: don't throw away error message here
					code = HTTPErrorFromError(err).Code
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
		return nil, HTTPErrorf(http.StatusBadRequest, "webdav: request missing propname, allprop or prop element")
	}

	return resp, nil
}
