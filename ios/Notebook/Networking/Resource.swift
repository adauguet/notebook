//
//  Resource.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 10/03/2021.
//

import Foundation

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

struct Resource<A> {
    var request: URLRequest
    let parse: (Data) -> Result<A, Error>
    
    // Basic initializer, allow for empty body
    init(method: HTTPMethod, url: URL, data: Data?, parse: @escaping (Data) -> Result<A, Error>) {
        self.request = URLRequest(url: url)
        self.request.httpMethod = method.rawValue
        self.request.httpBody = data
        self.parse = parse
    }
    
    init(method: HTTPMethod, url: URL, parse: @escaping (Data) -> Result<A, Error>) {
        self.request = URLRequest(url: url)
        self.request.httpMethod = method.rawValue
        self.parse = parse
    }
    
    // If Body conforms to Encodable
    init<Body: Encodable>(method: HTTPMethod, url: URL, body: Body, parse: @escaping (Data) -> Result<A, Error>) {
        let data = try? JSONEncoder(dateEncodingStrategy: .secondsSince1970).encode(body)
        self.init(method: method, url: url, data: data, parse: parse)
    }
}

extension Resource where A: Decodable {
    
    init(method: HTTPMethod, url: URL, data: Data? = nil) {
        self.init(method: method, url: url, data: data, parse: { data in
            do {
                let result = try JSONDecoder(dateDecodingStrategy: .secondsSince1970).decode(A.self, from: data)
                return .success(result)
            } catch {
                if let string = String(bytes: data, encoding: .utf8) {
                    print(#function, string)
                }
                return .failure(error)
            }
        })
    }
    
    init<Body: Encodable>(method: HTTPMethod, url: URL, body: Body) {
        let data = try? JSONEncoder(dateEncodingStrategy: .secondsSince1970).encode(body)
        self.init(method: method, url: url, data: data) { data in
            do {
                let result = try JSONDecoder(dateDecodingStrategy: .secondsSince1970).decode(A.self, from: data)
                return .success(result)
            } catch {
//                if let string = String(bytes: data, encoding: .utf8) {
//                    print(string)
//                }
                return .failure(error)
            }
        }
    }
}

extension Resource where A == () {
    
    // Discard result
    init(method: HTTPMethod, url: URL, data: Data? = nil) {
        self.init(method: method, url: url, data: data, parse: { _ in .success(()) })
    }
    
    // Discard result, with Body Encodable
    init<Body: Encodable>(method: HTTPMethod, url: URL, body: Body) {
        let data = try? JSONEncoder(dateEncodingStrategy: .secondsSince1970).encode(body)
        self.init(method: method, url: url, data: data, parse: { _ in .success(()) })
    }
}
