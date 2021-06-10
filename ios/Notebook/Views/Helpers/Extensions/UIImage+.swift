//
//  UIImage+.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 01/06/2021.
//

import UIKit

extension UIImage {
    private func resizeToFit(_ value: CGFloat) -> UIImage {
        let ratio = value / min(size.height, size.width)
        let target = size.applying(CGAffineTransform(scaleX: ratio, y: ratio))
        return UIGraphicsImageRenderer(size: target).image { _ in
            self.draw(in: CGRect(origin: .zero, size: target))
        }
    }
    
    private func compress(quality: CGFloat) -> UIImage? {
        guard let data = jpegData(compressionQuality: quality) else { return nil }
        print(#function, data.sizeDescription)
        return UIImage(data: data)
    }
    
    func reduce(size: CGFloat = 200, quality: CGFloat = 0) -> UIImage? {
        return resizeToFit(size).compress(quality: quality)
    }
}
