import Contacts

struct Contact {
    let id: String
    
    let prefix: String
    let givenName: String
    let middleName: String
    let familyName: String
    let previousFamilyName: String
    let suffix: String
    let nickname: String
    
    let postalAddresses: [PostalAddress]
    let emailAddresses: [String]
    
    let phoneNumbers: [String]
    
    let birthday: DateComponents
    
    let notes: String
    
    let imageData: Data?
    let thumbnailImageData: Data?
}

struct PostalAddress {
    let street: String
    let postalCode: String
    let city: String
    let state: String
    let country: String
    let isoCountryCode: String
    let subAdministrativeArea: String
    let subLocality: String
}
