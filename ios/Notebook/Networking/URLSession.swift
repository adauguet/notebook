//
//  URLSession.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 10/03/2021.
//

import Foundation
import UIKit
import Alamofire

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

func uploadImage(image: UIImage, failure: @escaping (Error) -> Void, success: @escaping () -> Void) {
    AF.upload(multipartFormData: { multipartFormData in
        if let data = image.pngData() {
            multipartFormData.append(data, withName: "avatar", fileName: "avatar.png", mimeType: "image/png")
        }
    }, to: Environment.avatarURL).response { response in
        switch response.result {
        case .failure(let error):
            failure(error)
        case .success:
            success()
        }
    }
}

func uploadCardImage(cardId id: Int, image: UIImage, failure: @escaping (Error) -> Void, success: @escaping (URL) -> Void) {
    enum UploadCardImageError: Error {
        case parseError(String)
    }
    
    AF.upload(multipartFormData: { multipartFormData in
        if let data = image.pngData() {
            multipartFormData.append(data, withName: "image", fileName: "image.png", mimeType: "image/png")
        } else {
            print(#function)
        }
    }, to: URL(string: Environment.avatarURL + "/cards/\(id)")!).response { response in
        switch response.result {
        case .failure(let error):
            failure(error)
        case .success:
            if let data = response.data,
               let string = String(bytes: data, encoding: .utf8),
               let url = URL(string: string) {
                success(url)
            } else {
                failure(UploadCardImageError.parseError("could not parse url"))
            }
        }
    }
}
