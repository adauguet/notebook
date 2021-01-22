//
//  WebService.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 20/01/2021.
//

import Foundation
import Logging

struct WebService {
    
    let host = "http://localhost:3000"
    let logger = Logger(label: "com.adauguet.notebook")
    let decoder: JSONDecoder
    
    init() {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .secondsSince1970
        self.decoder = decoder
    }

    func login(auth: Auth, success: @escaping () -> Void, failure: @escaping (Error) -> Void) {
        do {
            let url = URL(string: host + "/login")!
            var request = URLRequest(url: url)
            request.httpMethod = .post
            request.httpBody = try JSONEncoder().encode(auth)
            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async {
                    if let error = error {
                        failure(error)
                    } else {
                        success()
                    }
                }
            }.resume()
        } catch {
            logger.error("Could not encode auth: \(error)")
        }
    }

    func getContacts(success: @escaping ([Contact]) -> Void) {
        let url = URL(string: host + "/contacts")!
        get(url: url, success: success)
    }
    
    func getSentRequests(success: @escaping ([RequestedUser]) -> Void) {
        let url = URL(string: host + "/requests/sent")!
        get(url: url, success: success)
    }
    
    func getReceivedRequests(success: @escaping ([RequestingUser]) -> Void) {
        let url = URL(string: host + "/requests/received")!
        get(url: url, success: success)
    }
    
    func getUsers(query: String, success: @escaping ([User]) -> Void) {
        let url = URL(string: host + "/users/search?query=\(query)")!
        get(url: url, success: success)
    }
    
    func get<Value: Decodable>(url: URL, success: @escaping ((Value) -> Void)) {
        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data else {
                logger.info("Could not decode data: data is nil.")
                return
            }
            do {
                let results = try decoder.decode(Value.self, from: data)
                DispatchQueue.main.async {
                    success(results)
                }
            } catch {
                logger.error("Could not decode data: \(error)")
                logger.info("\(String(decoding: data, as: UTF8.self))")
            }
        }.resume()
    }
    
    func connect(failure: @escaping (Error?) -> Void, success: @escaping () -> Void) {
        let url = URL(string: host + "/login")!
        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let response = response as? HTTPURLResponse else {
                DispatchQueue.main.async {
                    failure(error)
                }
                return
            }
            if response.statusCode == 200 {
                DispatchQueue.main.async {
                    success()
                }
            } else {
                DispatchQueue.main.async {
                    failure(nil)
                }
            }
        }.resume()
    }
    
    func postRequest(id: Int, failure: @escaping (Error) -> Void, success: @escaping () -> Void) {
        let url = URL(string: host + "/requests")!
        post(url: url, value: id, failure: failure, success: success)
    }

    func post<Value: Encodable>(url: URL, value: Value, failure: @escaping (Error) -> Void, success: @escaping () -> Void) {
        do {
            var request = URLRequest(url: url)
            request.httpMethod = .post
            request.httpBody = try JSONEncoder().encode(value)
            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async {
                    if let error = error {
                        failure(error)
                    } else {
                        success()
                    }
                }
            }.resume()
        } catch {
            logger.error("Could not encode auth: \(error)")
        }
    }
}

extension String {
    static let post = "POST"
}
