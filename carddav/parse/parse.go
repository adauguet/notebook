package parse

import "encoding/xml"

type CurrentUserPrincipal struct {
	XMLName xml.Name `xml:"current-user-principal"`
}

type ResourceType struct {
	XMLName xml.Name `xml:"resourcetype"`
}

// Prop ...
type Prop struct {
	XMLName              xml.Name              `xml:"DAV: prop"`
	CurrentUserPrincipal *CurrentUserPrincipal `xml:"current-user-principal,omitempty"`
	ResourceType         *ResourceType         `xml:"resourcetype,omitempty"`
}

// Propfind ...
type Propfind struct {
	XMLName  xml.Name  `xml:"DAV: propfind"`
	Prop     *Prop     `xml:"prop,omitempty"`
	AllProp  *struct{} `xml:"allprop,omitempty"`
	PropName *struct{} `xml:"propname,omitempty"`
}
