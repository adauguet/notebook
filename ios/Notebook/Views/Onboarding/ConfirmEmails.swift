//
//  Emails.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 12/05/2021.
//

import SwiftUI

struct ConfirmEmails: View {
    @ObservedObject var viewModel: ViewModel
        
    var isLoading: Bool {
        switch viewModel.state {
        case .loading:
            return true
        default:
            return false
        }
    }
    
    var body: some View {
        switch viewModel.state {
        case .loading:
            LoadingOverlay() {
                ContentView(viewModel: viewModel)
            }
        default:
            ContentView(viewModel: viewModel)
        }
    }
    
    struct ContentView: View {
        @ObservedObject var viewModel: ViewModel
        
        var body: some View {
            VStack(spacing: 32) {
                HStack {
                    Button(action: viewModel.onClickBack, label: {
                        Image(systemName: "arrow.backward")
                    })
                    Spacer()
                }
                Spacer()
                Logo()
                Text("Please confirm your email").font(.headline)
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(viewModel.items, id: \.id) { item in
                            CustomTextField(item: item, onDelete: {
                                if let index = viewModel.items.firstIndex(where: { $0 == item }) {
                                    viewModel.items.remove(at: index)
                                }
                            })
                        }
                    }
                    Button(action: {
                        viewModel.items.append(Item(text: ""))
                    }, label: {
                        Text("Add email").font(.caption)
                    })
                }
                Spacer()
                HStack {
                    Button("Skip", action: viewModel.onComplete)
                        .foregroundColor(.gray)
                    Spacer()
                    Button("Next", action: viewModel.onClickNext)
                        .buttonStyle(FilledButtonStyle2())
                }
            }
            .padding()
        }
    }
}

struct CustomTextField : View {
    @State var item : Item
    let onDelete: () -> Void
    
    var body : some View {
        HStack {
            TextField("email", text: $item.text)
                .autocapitalization(.none)
                .disableAutocorrection(true)
            Button(action: onDelete, label: {
                Image(systemName: "multiply")
            })
        }
    }
}

extension ConfirmEmails {
    class ViewModel: ObservableObject {
        enum State {
            case idle
            case loading
            case error(Error)
        }

        let onClickBack: () -> Void
        let onComplete: () -> Void
        
        @Published var state: State
        @Published var items : [Item] = [Item(text: "person19@example.com")]

        init(state: State = .idle, onClickBack: @escaping () -> Void, onComplete: @escaping () -> Void) {
            self.onClickBack = onClickBack
            self.onComplete = onComplete
            self.state = state
        }
        
        func onClickNext() {
            let emails = items.map { item in
                Email(rawValue: item.text)
            }
            onComplete()
        }
    }
}

struct EmailView: View {
    private enum Status {
        case idle
        case valid(Email)
        case invalid
    }
    
    @State private var status = Status.idle
    @State var email: String {
        didSet {
            status = .idle
            _ = validate()
        }
    }

    var body: some View {
        VStack {
            TextField("email", text: $email)
                .autocapitalization(.none)
                .disableAutocorrection(true)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            switch status {
            case .invalid:
                Text("Email is invalid.").foregroundColor(.red)
            default:
                Text("")
            }
        }
    }
    
    func validate() -> Email? {
        if let email = Email(rawValue: email) {
            status = .valid(email)
            return email
        } else {
            status = .invalid
            return nil
        }
    }
}

struct Item : Identifiable, Equatable {
    let id = UUID()
    var text: String
}

struct Emails_Previews: PreviewProvider {
    static var previews: some View {
        ConfirmEmails(viewModel: ConfirmEmails.ViewModel(onClickBack: {}, onComplete: {}))
        EmailView(email: "person19@example.com")
    }
}
