package carddav

// Backend is a CardDAV server backend.
type Backend interface {
	AddressBook() (*AddressBook, error)
	GetAddressObject(userId int64, path string, req *AddressDataRequest) (*AddressObject, error)
	ListAddressObjects(userId int64, req *AddressDataRequest) ([]AddressObject, error)
}
