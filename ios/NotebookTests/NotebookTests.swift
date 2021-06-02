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

class DecodingContactTests: XCTestCase {
    
    lazy var decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        return decoder
    }()
    
    func testContactCard() throws {
        let json = """
            {
                "card": {
                    "id": 1,
                    "prefix": null,
                    "given_name": "Antoine",
                    "middle_name": null,
                    "family_name": "DAUGUET",
                    "suffix": null
                }
            }
        """
        let contact = try decoder.decode(Contact.self, from: json.data(using: .utf8)!)
        XCTAssertEqual(contact, Contact.card(Contact.Card(id: 1, prefix: nil, givenName: "Antoine", middleName: nil, familyName: "DAUGUET", suffix: nil)))
    }
    
    func testContactUser() throws {
        let json = """
            {
                "user": {
                    "id": 1,
                    "prefix": null,
                    "given_name": "Antoine",
                    "middle_name": null,
                    "family_name": "DAUGUET",
                    "suffix": null,
                    "avatar_url": null
                }
            }
        """
        let contact = try decoder.decode(Contact.self, from: json.data(using: .utf8)!)
        XCTAssertEqual(contact, Contact.user(Contact.User(id: 1, prefix: nil, givenName: "Antoine", middleName: nil, familyName: "DAUGUET", suffix: nil, avatarURL: nil)))
    }

}
