package carddav

import (
	"fmt"

	carddav "github.com/adauguet/notebook-carddav/carddav/domain"
)

type Server struct {
	Backend carddav.Backend
}

func decodeAddressDataReq(addressData *addressDataReq) (*carddav.AddressDataRequest, error) {
	if addressData.Allprop != nil && len(addressData.Props) > 0 {
		return nil, fmt.Errorf("carddav: only one of allprop or prop can be specified in address-data")
	}

	req := &carddav.AddressDataRequest{AllProp: addressData.Allprop != nil}
	for _, p := range addressData.Props {
		req.Props = append(req.Props, p.Name)
	}
	return req, nil
}

func (s *Server) HandleMultiget(userId int64, multiget *addressbookMultiget) (*carddav.Multistatus, error) {
	var dataReq carddav.AddressDataRequest
	if multiget.Prop != nil {
		var addressData addressDataReq
		if err := multiget.Prop.Decode(&addressData); err != nil && !carddav.IsNotFound(err) {
			return nil, err
		}
		decoded, err := decodeAddressDataReq(&addressData)
		if err != nil {
			return nil, err
		}
		dataReq = *decoded
	}

	var resps []carddav.Response
	for _, href := range multiget.Hrefs {
		ao, err := s.Backend.GetAddressObject(userId, href.Path, &dataReq)
		if err != nil {
			return nil, err // TODO: create Response with error
		}

		propfind := carddav.Propfind{
			Prop:     multiget.Prop,
			AllProp:  multiget.AllProp,
			PropName: multiget.PropName,
		}
		resp, err := s.propfindAddressObject(&propfind, ao)
		if err != nil {
			return nil, err
		}
		resps = append(resps, *resp)
	}

	return carddav.NewMultistatus(resps...), nil
}
