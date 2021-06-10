//
//  ProfilePicture.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 05/05/2021.
//

import SwiftUI
import SDWebImageSwiftUI

struct ProfilePicture: View {
    let avatarURL: URL?
    let size: CGFloat
    
    init(avatarURL: URL?, size: CGFloat = 48) {
        self.avatarURL = avatarURL
        self.size = size
    }
    
    var body: some View {
        WebImage(url: avatarURL)
            .resizable()
            .placeholder {
                ZStack {
                    LinearGradient(gradient: Gradient(colors: [Color(UIColor.systemGray2), Color(UIColor.systemGray)]), startPoint: .top, endPoint: .bottom)
                        .mask(
                            Image.personCropCircleFill
                                .resizable()
                                .frame(width: size, height: size, alignment: .center)
                                .padding()
                                .aspectRatio(contentMode: .fit)
                        )
                }
            }
            .background(Color.white)
            .transition(.fade(duration: 0.5))
            .aspectRatio(contentMode: .fill)
            .frame(width: size, height: size, alignment: .center)
            .clipShape(Circle())
            .clipped()
    }
}

struct ProfilePicture_Preview: PreviewProvider {
    static var previews: some View {
        ProfilePicture(avatarURL: nil)
    }
}
