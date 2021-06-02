//
//  ContentView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

import SwiftUI
import CryptoSwift
import Logging

class Model: ObservableObject {
    enum State {
        case loading, loggedIn, loggedOut
        case onboarding(CurrentUser)
    }
    @Published var state: State = .loading
}

struct ContentView: View {
    @EnvironmentObject var model: Model
    
    var body: some View {
        switch model.state {
        case .loading:
            Logo(size: 32).onAppear {
                URLSession.shared.load(Resource<CurrentUser>(get: .login)) { result in
                    switch result {
                    case .failure:
                        model.state = .loggedOut
                    case .success(let currentUser):
                        if currentUser.hasCompletedOnboarding {
                            model.state = .loggedIn
                        } else {
                            model.state = .onboarding(currentUser)
                        }
                    }
                }
            }
        case .loggedIn:
            TabView {
                ContactsView(viewModel: ContactsView.ViewModel())
                    .tabItem {
//                        Label("content_view.contacts", systemImage: "person.crop.circle")
                        // .font(.system(size: 24)) can be removed when iOS 13 support is dropped
                        // Use Label() instead when iOS 13 is dropped
                        Image(systemName: "person.crop.circle").font(Font.system(size: 24).weight(.light))
                        Text("content_view.contacts")
                    }
//                SearchView(isPresented: .constant(true), viewModel: SearchViewModel())
//                    .tabItem {
//                        Image(systemName: "magnifyingglass").font(Font.system(size: 24).weight(.light))
//                        Text("content_view.search")
//                    }
//                NavigationView {
//                    InviteView()
//                }
//                .tabItem {
//                    Image(systemName: "envelope").font(Font.system(size: 24).weight(.light))
//                    Text("content_view.invites")
//                }
                RequestsView()
                    .tabItem {
                        Image(systemName: "bell").font(Font.system(size: 24).weight(.light))
                        Text("content_view.requests")
                    }
                AccountView()
                    .tabItem {
                        Image(systemName: "person").font(Font.system(size: 24).weight(.light))
                        Text("content_view.account")
                    }
            }
        case .loggedOut:
            LoginView().environmentObject(model)
        case .onboarding(let currentUser):
            NavigationView(content: {
                Welcome(user: currentUser).environmentObject(model)
            }).navigationViewStyle(StackNavigationViewStyle())
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView().environmentObject(Model())
    }
}
