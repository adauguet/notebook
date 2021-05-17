//
//  Emails.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 12/05/2021.
//

import SwiftUI

struct ConfirmEmails: View {
    @ObservedObject var viewModel: ViewModel
    @EnvironmentObject var model: Model

    var isLoading: Bool {
        switch viewModel.status {
        case .loading:
            return true
        default:
            return false
        }
    }
    
    var body: some View {
        let contentView = ContentView(viewModel: viewModel).environmentObject(model)
        switch viewModel.status {
        case .loading:
            LoadingOverlay() {
                contentView
            }
        default:
            contentView
        }
    }
    
    struct ContentView: View {
        @ObservedObject var viewModel: ViewModel
        @EnvironmentObject var model: Model

        var body: some View {
            VStack(spacing: 32) {
                Spacer()
                Logo()
                VStack(alignment: .leading, spacing: 24) {
                    Text(String(format: NSLocalizedString("My email address(es)", comment: ""), viewModel.strings.count)).font(.title)
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(viewModel.strings.indices, id: \.self) { index in
                            EmailFieldView(value: Binding<String>(get: {
                                if viewModel.strings.indices.contains(index) {
                                    return viewModel.strings[index]
                                } else {
                                    return ""
                                }
                            }, set: { newValue in
                                viewModel.strings[index] = newValue
                            })) {
                                viewModel.strings.remove(at: index)
                            }
                        }
                        if viewModel.strings.count < 3 {
                            Button("confirm_email_address.add_email_address") {
                                viewModel.strings.append("")
                            }
                        }
                    }
                    Text("confirm_email_address.only_your_contacts")
                        .font(.callout)
                }
                Spacer()
                NavigationLink(
                    destination: ConfirmPhoneNumbers(viewModel: ConfirmPhoneNumbers.ViewModel(user: viewModel.user)).environmentObject(model),
                    isActive: $viewModel.showNextStep,
                    label: {
                        EmptyView()
                    })
                HStack {
                    Button("confirm_email_address.skip", action: {
                        viewModel.showNextStep = true
                    })
                    .foregroundColor(.gray)
                    Spacer()
                    Button("confirm_email_address.next", action: viewModel.onClickNext)
                        .buttonStyle(FilledButtonStyle2())
                }
            }
            .padding()
            .navigationBarTitle("")
        }
    }
}

struct EmailFieldView: View {
    @Binding var value: String
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            TextField("confirm_email_address.email", text: $value)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            Button(action: {
                onDelete()
            }, label: {
                Image(systemName: "multiply")
            })
        }
    }
}

extension ConfirmEmails {
    class ViewModel: ObservableObject {
        enum Status {
            case idle
            case loading
            case error(Error)
        }
                
        @Published var status: Status
        @Published var strings: [String]
        @Published var showNextStep = false
        
        let user: CurrentUser
        
        init(user: CurrentUser, state: Status = .idle) {
            self.status = state
            if user.emails.isEmpty {
                self.strings = [""]
            } else {
                self.strings = user.emails.map { $0.rawValue }
            }
            
            self.user = user
        }
        
        func onClickNext() {
            let emails = strings.filter { $0.isNotEmpty }.map(Email.init)
            let res = emails.compactMap { $0 }
            if emails.count == res.count {
                status = .loading
                URLSession.shared.load(Resource(put: .userEmails, body: res)) { [weak self] result in
                    switch result {
                    case .failure(let error):
                        self?.status = .error(error)
                    case .success:
                        self?.status = .idle
                        self?.showNextStep = true
                    }
                }
            }
        }
    }
}

extension String {
    var isNotEmpty: Bool {
        return !isEmpty
    }
}

struct ConfirmEmails_Previews: PreviewProvider {
    static var previews: some View {
        ConfirmEmails(viewModel: ConfirmEmails.ViewModel(user: CurrentUser.antoine)).environmentObject(Model())
    }
}
