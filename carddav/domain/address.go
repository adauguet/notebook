package domain

// Address holds a simple postal address
type Address struct {
	Street      string `json:"street"`
	StreetLine2 string `json:"street_line_2"`
	PostalCode  string `json:"postal_code"`
	City        string `json:"city"`
	Country     string `json:"country"`
}
