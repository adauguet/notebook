package parse

import (
	"encoding/xml"
	"testing"

	"github.com/stretchr/testify/assert"
)

func TestParseXMLSelfClosingTag(t *testing.T) {

	data := `
		<?xml version="1.0" encoding="UTF-8"?>
		<A:propfind
			xmlns:A="DAV:">
			<A:prop>
				<A:current-user-principal/>
				<A:resourcetype/>
			</A:prop>
		</A:propfind>`

	var v Propfind
	err := xml.Unmarshal([]byte(data), &v)

	assert.NoError(t, err, "could not unmarshal data")

	res := Propfind{
		XMLName: xml.Name{
			Space: "DAV:",
			Local: "propfind",
		},
		Prop: &Prop{
			XMLName: xml.Name{
				Space: "DAV:",
				Local: "prop",
			},
			CurrentUserPrincipal: &CurrentUserPrincipal{
				XMLName: xml.Name{
					Space: "DAV:",
					Local: "current-user-principal",
				},
			},
			ResourceType: &ResourceType{
				XMLName: xml.Name{
					Space: "DAV:",
					Local: "resourcetype",
				},
			},
		},
		AllProp:  nil,
		PropName: nil,
	}

	assert.Equal(t, v, res, "parsing failed")
}
