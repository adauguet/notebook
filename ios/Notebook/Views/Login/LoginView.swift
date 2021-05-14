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
                                Text("login_view.email")
                                TextField("", text: $email)
                                    .autocapitalization(.none)
                                    .disableAutocorrection(true)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }
                            VStack(alignment: .leading, spacing: 5) {
                                Text("login_view.password")
                                SecureField("", text: $password)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }
                            Button(action: {
                                viewModel.login(emailStr: email, password: password, success: { currentUser in
                                    if currentUser.hasCompletedOnboarding {
                                        self.model.state = .loggedIn
                                    } else {
                                        self.model.state = .onboarding(currentUser)
                                    }
                                }, failure: {
                                    self.model.state = .loggedOut
                                })
                            }) {
                                HStack {
                                    Spacer()
                                    Text("login_view.log_in")
                                        .fontWeight(.semibold)
                                        .padding(horizontal: 16, vertical: 10)
                                    Spacer()
                                }
                            }
                            .buttonStyle(FilledButtonStyle())
                            NavigationLink(destination: ForgotPasswordView()) {
                                HStack {
                                    Spacer()
                                    Text("login_view.forgot_password")
                                        .fontWeight(.semibold)
                                        .padding(horizontal: 16, vertical: 10)
                                    Spacer()
                                }
                            }
                        }
                        HStack {
                            VStack { Divider() }
                            Text("login_view.or")
                                .foregroundColor(.gray)
                                .font(.caption)
                            VStack { Divider() }
                        }
                        NavigationLink(destination: CreateAccountView()) {
                            HStack {
                                Spacer()
                                Text("login_view.create_my_account")
                                    .fontWeight(.semibold)
                                    .padding(horizontal: 16, vertical: 10)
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
                        Spinner()
                    }
                default:
                    EmptyView()
                }
            }
            .navigationBarHidden(true)
            .navigationViewStyle(StackNavigationViewStyle())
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

        func login(emailStr: String, password: String, success: @escaping (CurrentUser) -> Void, failure: @escaping () -> Void) {
            state = .loading
            DispatchQueue.global().async {
                do {
                    guard let email = Email(rawValue: emailStr) else { return }
                    let auth = try Auth(email: email, password: password)
                    URLSession.shared.load(Resource<CurrentUser>(post: .login, body: auth)) { [weak self] result in
                        guard let self = self else { return }
                        switch result {
                        case .failure(let error):
                            self.state = .error(error)
                            print(error)
                            failure()
                        case .success(let currentUser):
                            self.state = .idle
                            success(currentUser)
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
