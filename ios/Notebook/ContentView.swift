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
                        print("logged out")
                        model.state = .loggedOut
                    case .success:
                        print("logged in")
                        model.state = .loggedIn
                    }
                }
            }
        case .loggedIn:
            TabView {
                ContactsList(viewModel: ContactsList.ViewModel())
                    .tabItem {
                        Image(systemName: "person.crop.circle.fill")
                        Text("Contacts")
                    }
                RequestsView()
                    .tabItem {
                        Image(systemName: "bell.fill")
                        Text("Demandes")
                    }
                AccountView()
                    .tabItem {
                        Image(systemName: "person.fill")
                        Text("Compte")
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
