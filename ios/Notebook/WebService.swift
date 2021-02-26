//
//  WebService.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 20/01/2021.
//

import Foundation
import Logging

struct WebService {
    
    let host: String
    let logger: Logger
    let decoder: JSONDecoder
    let encoder: JSONEncoder
        
    init(logger: Logger = Logger(label: "com.adauguet.notebook"), host: String = Environment.rootURL) {
        self.host = host
        
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .secondsSince1970
        self.decoder = decoder
        
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        encoder.dateEncodingStrategy = .secondsSince1970
        self.encoder = encoder
        
        self.logger = logger
    }
    
    func createAccount(account: Account, completion: @escaping (Result<(), Error>) -> Void) {
        post(url: URL(string: host + "/account")!, value: account, completion: completion)
    }

    func login(auth: Auth, completion: @escaping (Result<(), Error>) -> Void) {
        post(url: URL(string: host + "/login")!, value: auth, completion: completion)
    }
    
    func logout(completion: @escaping (Result<(), Error>) -> Void) {
        var request = URLRequest(url: URL(string: host + "/login")!)
        request.httpMethod = .delete
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(error))
                } else {
                    completion(.success(()))
                }
            }
        }.resume()
    }
    
    func forgotPassword(email: Email, completion: @escaping (Result<(), Error>) -> Void) {
        post(url: URL(string: host + "/login/forgot")!, value: email, completion: completion)
    }

    func getContacts(completion: @escaping (Result<[Contact], Error>) -> Void) {
        get(url: URL(string: host + "/contacts")!, completion: completion)
    }
    
    func getSentRequests(completion: @escaping (Result<[RequestedUser], Error>) -> Void) {
        get(url: URL(string: host + "/requests/sent")!, completion: completion)
    }
    
    func getReceivedRequests(completion: @escaping (Result<[RequestingUser], Error>) -> Void) {
        get(url: URL(string: host + "/requests/received")!, completion: completion)
    }
    
    func getUsers(query: String, completion: @escaping (Result<[User], Error>) -> Void) {
        get(url: URL(string: host + "/users/search?query=\(query)")!, completion: completion)
    }
    
    func connect(completion: @escaping (Result<(), ConnectError>) -> Void) {
        let url = URL(string: host + "/login")!
        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(.Error(error: error)))
                    return
                }
                if let response = response as? HTTPURLResponse {
                    if response.statusCode == 200 {
                        completion(.success(()))
                    } else {
                        completion(.failure(ConnectError.StatusCode(statusCode: response.statusCode)))
                    }
                } else {
                    completion(.failure(.Unknown))
                }
            }
        }.resume()
    }
    
    enum ConnectError: LocalizedError {
        case Unknown
        case Error(error: Error?)
        case StatusCode(statusCode: Int)
    }
    
    enum LoginError: LocalizedError {
        case StatusCode(Int)
        case Error(Error?)
    }
    
    func postRequest(id: Int, completion: @escaping (Result<(), Error>) -> Void) {
        post(url: URL(string: host + "/requests")!, value: id, completion: completion)
    }
    
    func deleteRequest(id: Int, completion: @escaping (Result<(), Error>) -> Void) {
        delete(url: URL(string: host + "/requests")!, value: id, completion: completion)
    }
    
    func acceptRequest(id: Int, completion: @escaping (Result<(), Error>) -> Void) {
        put(url: URL(string: host + "/requests/accept")!, value: id, completion: completion)
    }
    
    func ignoreRequest(id: Int, completion: @escaping (Result<(), Error>) -> Void) {
        put(url: URL(string: host + "/requests/ignore")!, value: id, completion: completion)
    }
    
    func get<Value: Decodable>(url: URL, completion: @escaping ((Result<Value, Error>) -> Void)) {
        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data else {
                logger.info("Could not decode data: data is nil.")
                return
            }
            do {
                let results = try decoder.decode(Value.self, from: data)
                DispatchQueue.main.async {
                    return completion(.success(results))
                }
            } catch {
                logger.error("Could not decode data: \(error)")
                logger.info("\(String(decoding: data, as: UTF8.self))")
            }
        }.resume()
    }

    func post<Value: Encodable>(url: URL, value: Value, completion: @escaping (Result<(), Error>) -> Void) {
        do {
            var request = URLRequest(url: url)
            request.httpMethod = .post
            request.httpBody = try encoder.encode(value)
            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async {
                    if let response = response as? HTTPURLResponse {
                        if response.statusCode == 200 {
                            completion(.success(()))
                        } else {
                            completion(.failure(LoginError.StatusCode(response.statusCode)))
                        }
                    } else {
                        completion(.failure(LoginError.Error(error)))
                    }
                }
            }.resume()
        } catch {
            logger.error("Could not encode value: \(error)")
        }
    }
    
    func put<Value: Encodable>(url: URL, value: Value, completion: @escaping (Result<(), Error>) -> Void) {
        do {
            var request = URLRequest(url: url)
            request.httpMethod = .put
            request.httpBody = try encoder.encode(value)
            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async {
                    if let error = error {
                        completion(.failure(error))
                    } else {
                        completion(.success(()))
                    }
                }
            }.resume()
        } catch {
            logger.error("Could not encode value: \(error)")
        }
    }
    
    func delete<Value: Encodable>(url: URL, value: Value, completion: @escaping (Result<(), Error>) -> Void) {
        do {
            var request = URLRequest(url: url)
            request.httpMethod = .delete
            request.httpBody = try encoder.encode(value)
            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async {
                    if let error = error {
                        completion(.failure(error))
                    } else {
                        completion(.success(()))
                    }
                }
            }.resume()
        } catch {
            logger.error("Could not encode value: \(error)")
        }
    }
}

struct Request<Value: Encodable> {
    let method: String
    let path: String
    let body: Value
    let completion: (Result<(), Error>) -> Void
}

extension String {
    static let post = "POST"
    static let delete = "DELETE"
    static let put = "PUT"
}
