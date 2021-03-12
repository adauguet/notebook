//
//  InviteView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 10/03/2021.
//

import SwiftUI

struct InviteView: View {
    @State var email: String = ""
    @ObservedObject var viewModel = Model()
        
    var body: some View {
        switch viewModel.state {
        case .idle(let state):
            VStack(alignment: .leading, spacing: 32) {
                Text("invite_view.description")
                VStack(alignment: .leading, spacing: 8) {
                    Text("invite_view.email").font(.callout)
                    TextField("", text: $email)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    switch state {
                    case .none:
                        EmptyView()
                    case .error(let error):
                        Text(error.description)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                }
                Button(action: {
                    viewModel.sendInvite(string: email)
                }) {
                    HStack {
                        Spacer()
                        Text("invite_view.send_invite")
                            .fontWeight(.semibold)
                            .padding(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
                        Spacer()
                    }
                }
                .buttonStyle(FilledButtonStyle())
                Spacer()
            }
            .padding()
            .navigationBarTitle("invite_view.title")
        case .loading:
            ActivityIndicator(isAnimating: .constant(true), style: UIActivityIndicatorView.Style.medium)
                .navigationBarTitle("invite_view.title")

        case .success:
            VStack(spacing: 36) {
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.title)
                    Text("invite_view.invite_sent")
                        .font(.callout)
                }
                Button("invite_view.sent_another_invite", action: {
                    email = ""
                    viewModel.reset()
                }).font(.caption)
            }
            .navigationBarTitle("invite_view.title")
        }
    }
}

extension InviteView {
    class Model: ObservableObject {
        @Published private(set) var state = State.idle(.none)
        
        enum State {
            case idle(IdleState)
            case loading
            case success
        }
        
        enum IdleState {
            case none
            case error(Error)
        }
        
        enum Error {
            case invalidError
            case error
            
            var description: LocalizedStringKey {
                switch self {
                case .invalidError:
                    return "invite_view.email_invalid"
                case .error:
                    return "invite_view.an_error_happened"
                }
            }
        }
        
        init(state: State = .idle(.none)) {
            self.state = state
        }
        
        func reset() {
            self.state = .idle(.none)
        }
        
        func sendInvite(string: String) {
            guard let email = Email(rawValue: string) else {
                state = .idle(.error(.invalidError))
                return
            }
            state = .loading
            URLSession.shared.load(Resource<Void>(method: .post, endpoint: .invites, body: email)) { [weak self] result in
                switch result {
                case .success:
                    self?.state = .success
                case .failure:
                    self?.state = .idle(.error(.error))
                }
            }
        }
    }
}

struct InviteView_Previews: PreviewProvider {
    static var previews: some View {
        InviteView(email: "person19@example.com", viewModel: InviteView.Model(state: .idle(.none)))
        InviteView(email: "person19@example.com", viewModel: InviteView.Model(state: .loading))
        InviteView(email: "person19@example.com", viewModel: InviteView.Model(state: .success))
        InviteView(email: "person19@example.com", viewModel: InviteView.Model(state: .idle(.error(.invalidError))))
        InviteView(email: "person19@example.com", viewModel: InviteView.Model(state: .idle(.error(.error))))
    }
}
