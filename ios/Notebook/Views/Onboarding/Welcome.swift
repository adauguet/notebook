//
//  Welcome.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 12/05/2021.
//

import SwiftUI

struct Welcome: View {
    let onClickStart: () -> Void = {}
    let user: CurrentUser
    @State private var isShowingDetailView = false
    @EnvironmentObject var model: Model
    
    var body: some View {
        VStack {
            Spacer()
            VStack(spacing: 32) {
                Logo()
                Text("welcome.welcome").font(.largeTitle)
                Text("welcome.tap_to_start")
                    .font(.callout)
                    .foregroundColor(.gray)
            }
            NavigationLink(
                destination: ConfirmName(viewModel: ConfirmName.ViewModel(user: user, onComplete: {})),
                isActive: $isShowingDetailView,
                label: {
                    EmptyView()
                })
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .contentShape(Rectangle())
        .onTapGesture {
            isShowingDetailView = true
        }
        .navigationBarTitle("")
        .navigationBarHidden(true)
    }
}

struct Welcome_Previews: PreviewProvider {
    static var previews: some View {
        Welcome(user: CurrentUser.antoine)
    }
}
