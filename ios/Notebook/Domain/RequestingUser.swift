//
//  ReceivedRequest.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 20/01/2021.
//

import Foundation

struct RequestingUser: Decodable, Identifiable, Equatable {
    let id: Int
    let firstName: String
    let lastName: String
    let receivedAt: Date
    let deniedAt: Date?
}
