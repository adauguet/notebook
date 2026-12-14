package carddav

import (
	"encoding/xml"
	"fmt"

	"github.com/adauguet/notebook-carddav/carddav/domain"
)

const namespace = "urn:ietf:params:xml:ns:carddav"

var (
	addressBookHomeSetName = xml.Name{Space: namespace, Local: "addressbook-home-set"}
	principalAddressName   = xml.Name{Space: namespace, Local: "principal-address"}

	addressBookName            = xml.Name{Space: namespace, Local: "addressbook"}
	addressBookDescriptionName = xml.Name{Space: namespace, Local: "addressbook-description"}
	supportedAddressDataName   = xml.Name{Space: namespace, Local: "supported-address-data"}
	maxResourceSizeName        = xml.Name{Space: namespace, Local: "max-resource-size"}

	addressBookQueryName    = xml.Name{Space: namespace, Local: "addressbook-query"}
	addressBookMultigetName = xml.Name{Space: namespace, Local: "addressbook-multiget"}

	addressDataName = xml.Name{Space: namespace, Local: "address-data"}
)

// https://tools.ietf.org/html/rfc6352#section-7.1.1
type addressbookHomeSet struct {
	XMLName xml.Name    `xml:"urn:ietf:params:xml:ns:carddav addressbook-home-set"`
	Href    domain.Href `xml:"DAV: href"`
}

// https://tools.ietf.org/html/rfc6352#section-6.2.1
type addressbookDescription struct {
	XMLName     xml.Name `xml:"urn:ietf:params:xml:ns:carddav addressbook-description"`
	Description string   `xml:",chardata"`
}

// https://tools.ietf.org/html/rfc6352#section-6.2.2
type supportedAddressData struct {
	XMLName xml.Name          `xml:"urn:ietf:params:xml:ns:carddav supported-address-data"`
	Types   []addressDataType `xml:"address-data-type"`
}

// https://tools.ietf.org/html/rfc6352#section-6.2.2
type addressDataType struct {
	XMLName     xml.Name `xml:"urn:ietf:params:xml:ns:carddav address-data-type"`
	ContentType string   `xml:"content-type,attr"`
	Version     string   `xml:"version,attr"`
}

// https://tools.ietf.org/html/rfc6352#section-6.2.3
type maxResourceSize struct {
	XMLName xml.Name `xml:"urn:ietf:params:xml:ns:carddav max-resource-size"`
	Size    int64    `xml:",chardata"`
}

// https://tools.ietf.org/html/rfc6352#section-8.7
type addressbookMultiget struct {
	XMLName  xml.Name      `xml:"urn:ietf:params:xml:ns:carddav addressbook-multiget"`
	Hrefs    []domain.Href `xml:"DAV: href"`
	Prop     *domain.Prop  `xml:"DAV: prop,omitempty"`
	AllProp  *struct{}     `xml:"DAV: allprop,omitempty"`
	PropName *struct{}     `xml:"DAV: propname,omitempty"`
}

// https://tools.ietf.org/html/rfc6352#section-10.4
type addressDataReq struct {
	XMLName xml.Name  `xml:"urn:ietf:params:xml:ns:carddav address-data"`
	Props   []prop    `xml:"prop"`
	Allprop *struct{} `xml:"allprop"`
}

// https://tools.ietf.org/html/rfc6352#section-10.4.2
type prop struct {
	XMLName xml.Name `xml:"urn:ietf:params:xml:ns:carddav prop"`
	Name    string   `xml:"name,attr"`
	// TODO: novalue
}

// https://tools.ietf.org/html/rfc6352#section-10.4
type addressDataResp struct {
	XMLName xml.Name `xml:"urn:ietf:params:xml:ns:carddav address-data"`
	Data    []byte   `xml:",chardata"`
}

type ReportReq struct {
	// Query    *addressbookQuery
	Multiget *addressbookMultiget
}

func (r *ReportReq) UnmarshalXML(d *xml.Decoder, start xml.StartElement) error {
	if start.Name != addressBookMultigetName {
		return fmt.Errorf("carddav: unsupported REPORT root %q %q", start.Name.Space, start.Name.Local)
	}
	var v interface{}
	r.Multiget = &addressbookMultiget{}
	v = r.Multiget
	return d.DecodeElement(v, &start)
}
