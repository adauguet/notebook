import Foundation
import UIKit

let url = URL(string: "https://storage.googleapis.com/notebook-avatars/931cc3b9-c204-4bce-b0b0-32d8f283268c")!
URLSession.shared.dataTask(with: url) { data, _, _ in
    guard let data = data else { return }
    data
    UIImage(data: data)
}.resume()
