//
//  ForgotPasswordView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 26/02/2021.
//

import SwiftUI

struct ForgotPasswordView: View {
    @State var email: String = ""
    @ObservedObject var viewModel = ViewModel()

    var body: some View {
        switch viewModel.state {
        case .resetEmailSent:
            VStack(spacing: 32) {
                Image(systemName: "checkmark.circle.fill")
                    .resizable()
                    .frame(width: 32, height: 32)
                    .foregroundColor(.green)
                Text("Un email vous a été envoyé pour réinitialiser votre mot de passe. Merci de consulter votre boîte mail.")
                    .fixedSize(horizontal: false, vertical: /*@START_MENU_TOKEN@*/true/*@END_MENU_TOKEN@*/)
            }
            .padding()
            .frame(maxWidth: 350)
        default:
            ZStack {
                VStack(spacing: 32) {
                    Logo(size: 24)
                    Text("Réinitialisation de votre mot de passe")
                        .fixedSize(horizontal: false, vertical: true)
                        .font(.title)
                    Text("Pour réinitialiser votre mot de passe, veuillez entrer l'adresse email associée à votre compte.")
                        .fixedSize(horizontal: false, vertical: true)
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Email")
                        TextField("", text: $email)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                    }
                    switch viewModel.state {
                    case .invalidEmail:
                        Text("Email invalide.")
                            .foregroundColor(.red)
                            .fontWeight(.semibold)
                    default:
                        EmptyView()
                    }
                    Button(action: {
                        viewModel.forgotPassword(email: email)
                    }, label: {
                        HStack {
                            Spacer()
                            Text("Réinitialiser")
                                .fontWeight(.semibold)
                                .padding(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))

                            Spacer()
                        }
                    })
                    .buttonStyle(FilledButton())
                    Spacer()
                }
                .padding()
                .frame(maxWidth: 350)
                .textFieldStyle(RoundedBorderTextFieldStyle())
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
        }
    }
}

extension ForgotPasswordView {
    class ViewModel: ObservableObject {
        enum State {
            case idle
            case invalidEmail
            case loading
            case resetEmailSent
            case error(Error)
        }

        @Published private(set) var state = State.idle
        
        init(state: State = .idle) {
            self.state = state
        }

        func forgotPassword(email: String) {
            guard let email = Email(rawValue: email) else {
                self.state = .invalidEmail
                return
            }
            state = .loading
            WebService().forgotPassword(email: email) { [weak self] result in
                guard let self = self else { return }
                switch result {
                case .success:
                    self.state = .resetEmailSent
                case .failure(let error):
                    self.state = .error(error)
                }
                print(result)
            }
        }
    }
}

struct ForgotPasswordView_Previews: PreviewProvider {
    static var previews: some View {
        ForgotPasswordView()
        ForgotPasswordView(viewModel: ForgotPasswordView.ViewModel(state: .resetEmailSent))
        ForgotPasswordView(viewModel: ForgotPasswordView.ViewModel(state: .loading))
    }
}
