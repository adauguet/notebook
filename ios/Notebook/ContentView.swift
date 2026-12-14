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
    @Published var state: State
    
    init(state: State = .loading) {
        self.state = state
    }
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
                        Label("content_view.contacts", systemImage: .personCropCircle)
                    }
                SearchView()
                    .tabItem {
                        Label("content_view.search", systemImage: .magnifyingglass)
                    }
                RequestsView()
                    .tabItem {
                        Label("content_view.requests", systemImage: .bell)
                    }
                AccountView()
                    .tabItem {
                        Label("content_view.account", systemImage: .person)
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
        ContentView().environmentObject(Model(state: .loggedIn))
    }
}
