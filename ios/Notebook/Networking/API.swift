//
//  API.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 10/03/2021.
//

import Foundation

struct API {
    static func createAccount(account: Account) -> Resource<()> {
        return Resource<()>(post: .account, body: account)
    }

    static func login(auth: Auth) -> Resource<()> {
        return Resource<()>(post: .login, body: auth)
    }

    static var logout = Resource<()>(method: .delete, endpoint: .login)

    static func forgotPassword(email: Email) -> Resource<()> {
        return Resource<()>(post: .loginForgot, body: email)
    }

    static var contacts = Resource<[Contact]>(get: .contacts)

    static var sentRequests = Resource<[RequestedUser]>(get: .requestsSent)

    static var receivedRequests = Resource<[RequestingUser]>(get: .requestsReceived)

    static func users(query: String) -> Resource<[User]> {
        return Resource<[User]>(get: .users(query: query))
    }

    static var connect = Resource<()>(get: .login)

    static func createRequests(id: Int) -> Resource<()> {
        Resource<()>(post: .requests, body: id)
    }

    static func deleteRequest(id: Int) -> Resource<()> {
        Resource<()>(delete: .requests, body: id)
    }

    static func acceptRequest(id: Int) -> Resource<()> {
        Resource<()>(put: .requestsAccept, body: id)
    }

    static func ignoreRequest(id: Int) -> Resource<()> {
        Resource<()>(put: .requestsIgnore, body: id)
    }

    static var currentUserDetails = Resource<Details>(get: .user)

    static func updateCurrentUserDetails(details: Details) -> Resource<()> {
        Resource<()>(put: .user, body: details)
    }
}
