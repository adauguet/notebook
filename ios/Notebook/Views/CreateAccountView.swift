//
//  CreateAccountView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 24/02/2021.
//

import SwiftUI

struct CreateAccountView: View {
    @State var firstName: String = ""
    @State var lastName: String = ""
    @State var email: String = ""
    @State var password: String = ""
    @State var confirmPassword: String = ""

    @ObservedObject var viewModel = ViewModel()

    var body: some View {
        switch viewModel.state {
        case .accountCreated:
            VStack(spacing: 32) {
                Image(systemName: "checkmark.circle.fill")
                    .resizable()
                    .frame(width: 32, height: 32)
                    .foregroundColor(.green)
                Text("create_account_view.your_account_has_been_created_successfully")
                Text("create_account_view.we_sent_you_a_confirmation_email")
                Text("create_account_view.please_check_your_inbox")
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding()
            .frame(maxWidth: 350)

        default:
            ZStack {
                ScrollView {
                    VStack(spacing: 32) {
                        Logo(size: 24)
                        Text("create_account_view.create_my_account").font(.title)
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text("create_account_view.first_name")
                                    TextField("", text: $firstName)
                                }
                                VStack(alignment: .leading, spacing: 5) {
                                    Text("create_account_view.last_name")
                                    TextField("", text: $lastName)
                                }
                            }
                            VStack(alignment: .leading, spacing: 5) {
                                Text("create_account_view.email")
                                TextField("", text: $email)
                                    .autocapitalization( .none)
                            }
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text("create_account_view.password")
                                        SecureField("", text: $password)
                                    }.autocapitalization( .none)
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text("create_account_view.confirm")
                                        SecureField("", text: $confirmPassword)
                                    }
                                }
                                Text("create_account_view.this_password_protects_your_personnal_data")
                                    .font(Font.caption)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            switch viewModel.state {
                            case .accountCreationError(let error):
                                Text(error.description)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.red)
                                    .fixedSize(horizontal: false, vertical: true)
                            default:
                                EmptyView()
                            }
                        }
                        .disableAutocorrection(true)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        Button(action: {
                            viewModel.createAccount(firstName: firstName, lastName: lastName, email: email, password: password, confirmPassword: confirmPassword)
                        }) {
                            HStack {
                                Spacer()
                                Text("create_account_view.create_my_account")
                                    .fontWeight(.semibold)
                                    .padding(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
                                Spacer()
                            }
                        }.buttonStyle(FilledButtonStyle())
                    }
                    .padding()
                    .frame(maxWidth: 350)
                    .navigationBarTitle("", displayMode: .inline)
                }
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

extension AccountError {
    var description: LocalizedStringKey {
        switch self {
        case .FirstNameIsEmpty:
            return "account.first_name_is_empty"
        case .LastNameIsEmpty:
            return "account.last_name_is_empty"
        case .EmailIsInvalid:
            return "account.email_is_invalid"
        case .PasswordHashingFailed:
            return "account.password_hashing_failed"
        case .PasswordIsLessThan(let length):
            return "account.password_is_less_than \(length)"
        case .PasswordsDoNotMatch:
            return "account.passwords_do_not_match"
        }
    }
}

extension CreateAccountView {
    class ViewModel: ObservableObject {
        enum State {
            case idle
            case loading
            case accountCreationError(AccountError)
            case accountCreated
            case error(Error)
        }

        @Published private(set) var state = State.idle

        init(state: State = .idle) {
            self.state = state
        }

        func createAccount(firstName: String, lastName: String, email: String, password: String, confirmPassword: String) {
            state = .loading
            DispatchQueue.global().async {
                do {
                    let account = try Account(firstName: firstName, lastName: lastName, email: email, password: password, confirmPassword: confirmPassword)
                    URLSession.shared.load(API.createAccount(account: account)) { [weak self] result in
                        guard let self = self else { return }
                        switch result {
                        case .failure(let error):
                            self.state = .error(error)
                        case .success:
                            self.state = .accountCreated
                        }
                    }
                } catch let accountCreationError as AccountError {
                    DispatchQueue.main.async {
                        self.state = .accountCreationError(accountCreationError)
                    }
                } catch {
                    DispatchQueue.main.async {
                        self.state = .error(error)
                    }
                }
            }
        }
    }
}

struct CreateAccountView_Previews: PreviewProvider {
    static var previews: some View {
        CreateAccountView()
        CreateAccountView(viewModel: CreateAccountView.ViewModel(state: .loading))
        CreateAccountView(viewModel: CreateAccountView.ViewModel(state: .accountCreated))
    }
}
