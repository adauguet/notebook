//
//  NotebookTests.swift
//  NotebookTests
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

import XCTest
@testable import Notebook

class NotebookTests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    func testExample() throws {
        // This is an example of a functional test case.
        // Use XCTAssert and related functions to verify your tests produce the correct results.
    }

    func testPerformanceExample() throws {
        // This is an example of a performance test case.
        self.measure {
            // Put the code you want to measure the time of here.
        }
    }
}

class DecodingUserTests: XCTestCase {
    
    lazy var decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .secondsSince1970
        return decoder
    }()
    
    func testStatusUser() throws {
        let data = """
            {
                "id":1,
                "first_name":"Antoine",
                "last_name":"DAUGUET"
            }
        """.data(using: .utf8)!
        let user = try decoder.decode(User.self, from: data)
        XCTAssertEqual(user, User(id: 1, firstName: "Antoine", lastName: "DAUGUET", status: .user))
    }
    
    func testStatusRequested() throws {
        let data = """
            {
                "id":1,
                "first_name":"Antoine",
                "last_name":"DAUGUET",
                "sent_request":{
                    "id": 1,
                    "first_name": "Antoine",
                    "last_name": "DAUGUET",
                    "sent_at": 1
                }
            }
        """.data(using: .utf8)!
        let user = try decoder.decode(User.self, from: data)
        XCTAssertEqual(user, User(id: 1,
                                  firstName: "Antoine",
                                  lastName: "DAUGUET",
                                  status: .requested(sentRequest: SentRequest(id: 1,
                                                                              sentAt: Date(timeIntervalSince1970: 1)))))
    }
    
    func testStatusRequesting() throws {
        let data = """
            {
                "id":1,
                "first_name":"Antoine",
                "last_name":"DAUGUET",
                "received_request":{
                    "id": 1,
                    "first_name": "Antoine",
                    "last_name": "DAUGUET",
                    "received_at": 1,
                    "ignored_at": 2
                }
            }
        """.data(using: .utf8)!
        let user = try decoder.decode(User.self, from: data)
        XCTAssertEqual(user, User(id: 1,
                                  firstName: "Antoine",
                                  lastName: "DAUGUET",
                                  status: .requesting(receivedRequest: ReceivedRequest(id: 1,
                                                                                       receivedAt: Date(timeIntervalSince1970: 1),
                                                                                       ignoredAt: Date(timeIntervalSince1970: 2)))))
    }
    
    func testStatusContact() throws {
        let data = """
            {
                "id":1,
                "first_name":"Antoine",
                "last_name":"DAUGUET",
                "since":1
            }
        """.data(using: .utf8)!
        let user = try decoder.decode(User.self, from: data)
        XCTAssertEqual(user, User(id: 1, firstName: "Antoine", lastName: "DAUGUET", status: .contact(since: Date(timeIntervalSince1970: 1))))
    }
}
