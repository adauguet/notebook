//
//  EditableProfilePicture.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 01/06/2021.
//

import SwiftUI
import SDWebImageSwiftUI

struct EditableProfilePicture: View {
    enum Status {
        case url(URL?)
        case image(UIImage)
    }
    
    @Binding var status: Status
    let size: CGFloat
    
    var body: some View {
        ContainerView(status: $status, size: size)
            .aspectRatio(contentMode: .fill)
            .frame(width: size, height: size, alignment: .center)
            .clipShape(Circle())
            .clipped()
            .shadow(radius: 5)
    }
    
    struct ContainerView: View {
        @Binding var status: Status
        let size: CGFloat

        var body: some View {
            switch status {
            case .url(let url):
                WebImage(url: url)
                    .resizable()
                    .placeholder {
                        ZStack { LinearGradient(gradient: Gradient(colors: [Color(UIColor.systemGray2), Color(UIColor.systemGray)]),
                                                startPoint: .top,
                                                endPoint: .bottom).mask(Image(systemName: "person.crop.circle.fill")
                                                                            .resizable()
                                                                            .frame(width: size, height: size, alignment: .center)
                                                                            .padding()
                                                                            .aspectRatio(contentMode: .fit)) }
                            .frame(width: size, height: size, alignment: .center)
                    }
                    .indicator(.activity)
                    .transition(.fade(duration: 0.5))
            case .image(let image):
                Image(uiImage: image)
                    .resizable()
            }
        }
    }
}
