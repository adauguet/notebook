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
                Text("forgot_password_view.we_sent_you_an_email_to_reset_your_email")
                    .fixedSize(horizontal: false, vertical: /*@START_MENU_TOKEN@*/true/*@END_MENU_TOKEN@*/)
            }
            .padding()
            .frame(maxWidth: 350)
        default:
            ZStack {
                VStack(spacing: 32) {
                    Logo(size: 24)
                    Text("forgot_password_view.reset_your_password")
                        .fixedSize(horizontal: false, vertical: true)
                        .font(.title)
                    Text("forgot_password_view.please_enter_your_email")
                        .fixedSize(horizontal: false, vertical: true)
                    VStack(alignment: .leading, spacing: 5) {
                        Text("forgot_password_view.email")
                        TextField("", text: $email)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                    }
                    switch viewModel.state {
                    case .invalidEmail:
                        Text("forgot_password_view.invalid_email")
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
                            Text("forgot_password_view.reset_password")
                                .fontWeight(.semibold)
                                .padding(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))

                            Spacer()
                        }
                    })
                    .buttonStyle(FilledButtonStyle())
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
            URLSession.shared.load(API.forgotPassword(email: email)) { [weak self] result in
                guard let self = self else { return }
                switch result {
                case .success:
                    self.state = .resetEmailSent
                case .failure(let error):
                    self.state = .error(error)
                }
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
