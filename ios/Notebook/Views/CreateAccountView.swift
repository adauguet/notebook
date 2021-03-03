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
                Text("Votre compte a bien été créé !")
                Text("Un email vous a été envoyé pour confirmer votre adresse email.")
                Text("Merci de vérifier votre boîte mail.")
            }
            .fixedSize(horizontal: false, vertical: /*@START_MENU_TOKEN@*/true/*@END_MENU_TOKEN@*/)
            .padding()
            .frame(maxWidth: 350)

        default:
            ZStack {
                ScrollView {
                    VStack(spacing: 32) {
                        Logo(size: 24)
                        Text("Créer mon compte").font(.title)
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text("Prénom")
                                    TextField("", text: $firstName)
                                }
                                VStack(alignment: .leading, spacing: 5) {
                                    Text("Nom")
                                    TextField("", text: $lastName)
                                }
                            }
                            VStack(alignment: .leading, spacing: 5) {
                                Text("Email")
                                TextField("", text: $email)
                                    .autocapitalization(/*@START_MENU_TOKEN@*/ .none/*@END_MENU_TOKEN@*/)
                            }
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text("Mot de passe")
                                        SecureField("", text: $password)
                                    }.autocapitalization(/*@START_MENU_TOKEN@*/ .none/*@END_MENU_TOKEN@*/)
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text("Confirmer")
                                        SecureField("", text: $confirmPassword)
                                    }
                                }
                                Text("Ce mot de passe protège vos données personnelles. Utilisez au moins 8 caractères, 12 de préférence.")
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
                                Text("Créer mon compte")
                                    .fontWeight(.semibold)
                                    .padding(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
                                Spacer()
                            }
                        }.buttonStyle(FilledButton())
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
                    WebService().createAccount(account: account) { [weak self] result in
                        guard let self = self else { return }
                        print(result)
                        switch result {
                        case .failure(let error):
                            self.state = .error(error)
                        case .success:
                            self.state = .accountCreated
                        }
                    }
                } catch let accountCreationError as AccountError {
                    print(accountCreationError)
                    DispatchQueue.main.async {
                        self.state = .accountCreationError(accountCreationError)
                    }
                } catch {
                    print(error)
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
