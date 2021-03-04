//
//  ContentView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

import SwiftUI
import CryptoSwift

class Model: ObservableObject {
    enum State {
        case loading, loggedIn, loggedOut
    }
    @Published var state: State = .loading
}

struct ContentView: View {
    @EnvironmentObject var model: Model
    
    var body: some View {
        switch model.state {
        case .loading:
            Logo(size: 32).onAppear {
                WebService().connect { result in
                    switch result {
                    case .failure:
                        model.state = .loggedOut
                    case .success:
                        model.state = .loggedIn
                    }
                }
            }
        case .loggedIn:
            TabView {
                ContactsList(viewModel: ContactsList.ViewModel())
                    .tabItem {
                        Image(systemName: "person.crop.circle.fill")
                        Text("content_view.contacts")
                    }
                RequestsView()
                    .tabItem {
                        Image(systemName: "bell.fill")
                        Text("content_view.requests")
                    }
                AccountView()
                    .tabItem {
                        Image(systemName: "person.fill")
                        Text("content_view.account")
                    }
            }
        case .loggedOut:
            LoginView().environmentObject(model)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView().environmentObject(Model())
    }
}
