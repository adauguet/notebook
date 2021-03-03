//
//  LoginView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

import Logging
import SwiftUI

struct LoginView: View {
    @EnvironmentObject var model: Model
    @ObservedObject var viewModel = ViewModel()
    @State var email: String = Environment.defaultUsername
    @State var password: String = Environment.defaultPassword

    var body: some View {
        NavigationView {
            ZStack {
                VStack {
                    VStack(alignment: .center, spacing: 32) {
                        Logo(size: 32)
                        VStack(alignment: .center, spacing: 15) {
                            VStack(alignment: .leading, spacing: 5) {
                                Text("Email")
                                TextField("", text: $email)
                                    .autocapitalization(/*@START_MENU_TOKEN@*/ .none/*@END_MENU_TOKEN@*/)
                                    .disableAutocorrection(true)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }
                            VStack(alignment: .leading, spacing: 5) {
                                Text("Mot de passe")
                                SecureField("", text: $password)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }
                            Button(action: {
                                viewModel.login(email: email, password: password, success: {
                                    self.model.state = .loggedIn
                                }, failure: {
                                    self.model.state = .loggedOut
                                })
                            }) {
                                HStack {
                                    Spacer()
                                    Text("Se connecter")
                                        .fontWeight(.semibold)
                                        .padding(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
                                    Spacer()
                                }
                            }
                            .buttonStyle(FilledButton())
                            NavigationLink(destination: ForgotPasswordView()) {
                                HStack {
                                    Spacer()
                                    Text("Mot de passe oublié ?")
                                        .fontWeight(.semibold)
                                        .padding(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
                                    Spacer()
                                }
                            }
                        }
                        HStack {
                            VStack {
                                Divider()
                            }
                            Text("OU")
                                .foregroundColor(.gray)
                                .font(.caption)
                            VStack {
                                Divider()
                            }
                        }
                        NavigationLink(destination: CreateAccountView()) {
                            HStack {
                                Spacer()
                                Text("Créer mon compte")
                                    .fontWeight(.semibold)
                                    .padding(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
                                Spacer()
                            }
                            .background(Color.accent.opacity(0.2))
                            .cornerRadius(5)
                        }
                    }
                }
                .padding()
                .frame(maxWidth: 350)
                switch viewModel.state {
                case .loading:
                    ZStack {
                        if #available(iOS 14.0, *) {
                            Color(.sRGB, white: 1, opacity: 0.5)
                                .ignoresSafeArea()
                        } else {
                            Color(.sRGB, white: 1, opacity: 0.5)
                                .edgesIgnoringSafeArea(.all)
                        }
                        LoadingView()
                    }
                default:
                    EmptyView()
                }
            }
            .navigationBarHidden(true)
        }
    }
}

extension LoginView {
    class ViewModel: ObservableObject {
        enum State {
            case idle
            case loading
            case error(Error)
        }

        @Published private(set) var state = State.idle
        private let logger = Logger(label: "com.adauguet.notebook")

        init(state: State = .idle) {
            self.state = state
        }

        func login(email: String, password: String, success: @escaping () -> Void, failure: @escaping () -> Void) {
            state = .loading
            DispatchQueue.global().async {
                do {
                    let auth = try Auth(email: email, password: password)
                    WebService().login(auth: auth) { [weak self] result in
                        guard let self = self else { return }
                        print(result)
                        switch result {
                        case .failure(let error):
                            self.state = .error(error)
                            failure()
                        case .success:
                            self.state = .idle
                            success()
                        }
                    }
                } catch {
                    self.logger.error("Could not create auth: \(error)")
                }
            }
        }
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView(email: "", password: "")
        LoginView(viewModel: LoginView.ViewModel(state: .loading))
    }
}
