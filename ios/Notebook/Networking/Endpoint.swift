//
//  Endpoint.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 10/03/2021.
//

import Foundation

enum Endpoint {
    case login
    case loginForgot
    case account
    case contacts
    case requests
    case requestsSent
    case requestsReceived
    case requestsAccept
    case requestsIgnore
    case users(query: String)
    case user
    case userName
    case userEmails
    case userPhoneNumbers
    case userAddresses
    case userOnboarding
    case invites
    case cards
    case contactsV2
    case cardId(id: Int)
    case card
    
    var path: String {
        switch self {
        case .login:
            return "/login"
        case .loginForgot:
            return "/login/forgot"
        case .account:
            return "/account"
        case .contacts:
            return "/contacts"
        case .requests:
            return "/requests"
        case .requestsSent:
            return "/requests/sent"
        case .requestsReceived:
            return "/requests/received"
        case .requestsAccept:
            return "/requests/accept"
        case .requestsIgnore:
            return "/requests/ignore"
        case .users(let query):
            return "/users/search?query=\(query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
        case .user:
            return "/user"
        case .userName:
            return "/user/name"
        case .userEmails:
            return "/user/emails"
        case .userPhoneNumbers:
            return "/user/phones"
        case .userAddresses:
            return "/user/addresses"
        case .userOnboarding:
            return "/user/onboarding"
        case .invites:
            return "/invites"
        case .cards:
            return "/cards"
        case .contactsV2:
            return "/v2/contacts"
        case .cardId(let id):
            return "/cards/\(id)"
        case .card:
            return "/card"
        }
    }
    
    var url: URL {
        URL(string: Environment.rootURL + path)!
    }
}

extension Resource where A == () {
    init<Body: Encodable>(method: HTTPMethod, endpoint: Endpoint, body: Body) {
        self.init(method: method, url: endpoint.url, body: body)
    }
    
    init(method: HTTPMethod, endpoint: Endpoint, data: Data? = nil) {
        self.init(method: method, url: endpoint.url, data: data)
    }
    
    init(get endpoint: Endpoint) {
        self.init(method: .get, url: endpoint.url)
    }
    
    init<Body: Encodable>(post endpoint: Endpoint, body: Body) {
        self.init(method: .post, url: endpoint.url, body: body)
    }
    
    init(post endpoint: Endpoint, data: Data? = nil) {
        self.init(method: .post, url: endpoint.url, data: data)
    }

    init<Body: Encodable>(delete endpoint: Endpoint, body: Body) {
        self.init(method: .delete, url: endpoint.url, body: body)
    }
    
    init<Body: Encodable>(put endpoint: Endpoint, body: Body) {
        self.init(method: .put, url: endpoint.url, body: body)
    }
    
    init(put endpoint: Endpoint) {
        self.init(method: .put, url: endpoint.url)
    }
    
    init(delete endpoint: Endpoint) {
        self.init(method: .delete, url: endpoint.url)
    }
}

extension Resource where A: Decodable {
    init(method: HTTPMethod, endpoint: Endpoint, data: Data? = nil) {
        self.init(method: method, url: endpoint.url)
    }
    
    init(get endpoint: Endpoint) {
        self.init(method: .get, url: endpoint.url)
    }
    
    init<Body: Encodable>(post endpoint: Endpoint, body: Body) {
        self.init(method: .post, url: endpoint.url, body: body)
    }
    
    init<Body: Encodable>(put endpoint: Endpoint, body: Body) {
        self.init(method: .put, url: endpoint.url, body: body)
    }
}
