//
//  LoginView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

import SwiftUI

struct LoginView: View {
    
    @EnvironmentObject var model: Model
    @ObservedObject var viewModel = LoginViewModel()
    @State private var email: String = "person19@example.com"
    @State private var password: String = "abcdefghijklmnopqrstuvwxyz"
    
    var body: some View {
        VStack() {
            VStack(alignment: .center, spacing: 30) {
                Logo(size: 32)
                VStack(alignment: .leading, spacing: 15) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Email")
                        TextField("", text: $email)
                            .autocapitalization(/*@START_MENU_TOKEN@*/.none/*@END_MENU_TOKEN@*/)
                            .disableAutocorrection(true)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Mot de passe")
                        SecureField("", text: $password)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                }
                HStack {
                    loginButton
                }
            }
        }
        .padding()
        .frame(maxWidth: 350)
    }
        
    @ViewBuilder
    var loginButton: some View {
        switch viewModel.state {
        case .idle, .error:
            Spacer()
            Button(action: {
                viewModel.login(email: email, password: password, success: {
                    self.model.state = .loggedIn
                }, failure: {
                    self.model.state = .loggedOut
                })
            }) {
                Text("Se connecter")
                    .fontWeight(.semibold)
            }
            .buttonStyle(PlainButtonStyle())
            .padding(EdgeInsets(top: 10, leading: 20, bottom: 10, trailing: 20))
            .background(Color("blue"))
            .foregroundColor(.white)
            .cornerRadius(3)
            .shadow(color: .gray, radius: 2, x: /*@START_MENU_TOKEN@*/0.0/*@END_MENU_TOKEN@*/, y: 2)
        case .loading:
            Spacer()
            ProgressView()
            Spacer()
        }
    }
}

class LoginViewModel: ObservableObject {
    enum State {
        case idle
        case loading
        case error(Error)
    }
    
    @Published private(set) var state = State.idle
    
    init(state: State = .idle) {
        self.state = state
    }
    
    func login(email: String, password: String, success: @escaping () -> Void, failure: @escaping () -> Void) -> Void {
        state = .loading
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let auth = try Auth(email: email, password: password)
                WebService().login(auth: auth) {
                    self.state = .idle
                    success()
                } failure: { error in
                    self.state = .error(error)
                    print(error)
                    failure()
                }
            } catch {
                print("Could not create auth: \(error)")
            }
        }
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
        LoginView(viewModel: LoginViewModel(state: .loading))
    }
}
