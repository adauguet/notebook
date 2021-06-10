import Foundation
import UIKit

let string = "https://storage.googleapis.com/notebook-avatars/d236def4-9716-4f94-8592-3a020285ad91"

if let data = string.data(using: .utf8) {
    do {
        try JSONDecoder().decode(URL.self, from: data)
    } catch {
        print(#function, error)
    }
}
