//
//  URLSession.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 10/03/2021.
//

import Foundation

extension URLSession {
    func load<A>(_ resource: Resource<A>, completion: @escaping (Result<A, Error>) -> Void) {
        dataTask(with: resource.request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(error))
                    return
                }
                guard let urlResponse = response as? HTTPURLResponse else {
                    completion(.failure(UnknownError()))
                    return
                }
                guard urlResponse.statusCode >= 200, urlResponse.statusCode < 300 else {
                    completion(.failure(WrongStatusCodeError(statusCode: urlResponse.statusCode, response: urlResponse, responseBody: data)))
                    return
                }
                guard let data = data else {
                    completion(.failure(EmptyDataError()))
                    return
                }
                completion(resource.parse(data))
            }
        }.resume()
    }
}

struct UnknownError: Error {
    init() {}
}

struct WrongStatusCodeError: Error {
    let statusCode: Int
    let response: HTTPURLResponse?
    let responseBody: Data?
    init(statusCode: Int, response: HTTPURLResponse?, responseBody: Data?) {
        self.statusCode = statusCode
        self.response = response
        self.responseBody = responseBody
    }
}

struct EmptyDataError: Error {
    init() {}
}
