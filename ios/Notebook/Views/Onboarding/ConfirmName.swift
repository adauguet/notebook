//
//  Welcome.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 12/05/2021.
//

import SwiftUI

struct ConfirmName: View {
    @ObservedObject var viewModel: ViewModel
    @EnvironmentObject var model: Model

    var isLoading: Bool {
        switch viewModel.state {
        case .loading:
            return true
        default:
            return false
        }
    }
    
    var body: some View {
        let contentView = ContentView(viewModel: viewModel).environmentObject(model)
        switch viewModel.state {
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
                NavigationLink(
                    destination: ConfirmEmails(viewModel: ConfirmEmails.ViewModel(user: viewModel.user)).environmentObject(model),
                    isActive: $viewModel.showNextStep,
                    label: {
                        EmptyView()
                    })
                Spacer()
                Logo()
                VStack(alignment: .leading, spacing: 24) {
                    Text("Name").font(.title)
                    VStack(alignment: .leading, spacing: 8) {
                        TextField("Prefix", text: $viewModel.prefix)
                        TextField("First name", text: $viewModel.givenName)
                        TextField("Middle name", text: $viewModel.middleName)
                        TextField("Last name", text: $viewModel.familyName)
                        TextField("Maiden name", text: $viewModel.previousFamilyName)
                        TextField("Suffix", text: $viewModel.suffix)
                        if let errorMessage = viewModel.formErrorMessage {
                            Text(errorMessage).foregroundColor(.red)
                        }
                    }
                    .disableAutocorrection(true)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                Spacer()
                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage).foregroundColor(.red)
                }
                HStack {
                    Button("Skip", action: {
                        viewModel.showNextStep = true
                    })
                    .foregroundColor(.gray)
                    Spacer()
                    Button("Next", action: viewModel.onClickNext)
                        .buttonStyle(FilledButtonStyle2())
                }
            }
            .padding()
            .navigationBarTitle("")
            .navigationBarHidden(true)
        }
    }
}

extension ConfirmName {
    class ViewModel: ObservableObject {
        
        struct Name: Encodable {
            var prefix: String?
            var givenName: String
            var middleName: String?
            var familyName: String?
            var previousFamilyName: String?
            var suffix: String?
            
            enum Error: Swift.Error {
                case givenNameIsEmpty
                case familyNameIsEmpty
            }
            
            init(prefix: String, givenName: String, middleName: String, familyName: String, previousFamilyName: String, suffix: String) throws {
                
                if givenName.isEmpty { throw Error.givenNameIsEmpty }
                if familyName.isEmpty { throw Error.familyNameIsEmpty }
                
                self.prefix = prefix.isEmpty ? nil : prefix
                self.givenName = givenName
                self.middleName = middleName.isEmpty ? nil : middleName
                self.familyName = familyName
                self.previousFamilyName = previousFamilyName.isEmpty ? nil : previousFamilyName
                self.suffix = suffix.isEmpty ? nil : suffix
            }
                        
            private enum CodingKeys: String, CodingKey {
                case prefix
                case givenName = "first_name"
                case middleName = "middle_name"
                case familyName = "last_name"
                case previousFamilyName = "previous_family_name"
                case suffix
            }
            
            func encode(to encoder: Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                try container.encode(prefix, forKey: .prefix)
                try container.encode(givenName, forKey: .givenName)
                try container.encode(middleName, forKey: .middleName)
                try container.encode(familyName, forKey: .familyName)
                try container.encode(previousFamilyName, forKey: .previousFamilyName)
                try container.encode(suffix, forKey: .suffix)
            }
        }
        
        enum State {
            case idle
            case loading
            case nameError(Name.Error)
            case error(Error)
        }
        
        @Published var prefix: String
        @Published var givenName: String
        @Published var middleName: String
        @Published var familyName: String
        @Published var previousFamilyName: String
        @Published var suffix: String

        @Published var state: State
        @Published var showNextStep = false
        
        let user: CurrentUser
        
//        let onComplete: () -> Void
        
        init(user: CurrentUser, state: State = .idle, onComplete: @escaping () -> Void) {
            self.prefix = user.prefix ?? ""
            self.givenName = user.givenName
            self.middleName = user.middleName ?? ""
            self.familyName = user.familyName
            self.previousFamilyName = user.previousFamilyName ?? ""
            self.suffix = user.suffix ?? ""
            
            self.state = state
//            self.onComplete = onComplete
            
            self.user = user
        }
        
        var formErrorMessage: String? {
            switch state {
            case .nameError(.givenNameIsEmpty):
                return "First name must not be empty."
            case .nameError(.familyNameIsEmpty):
                return "Last empty must not be empty."
            default:
                return nil
            }
        }
        
        var errorMessage: String? {
            switch state {
            case .error:
                return "A network error happened."
            default:
                return nil
            }
        }

        func onClickNext() {
            do {
                let name = try Name(prefix: prefix, givenName: givenName, middleName: middleName, familyName: familyName, previousFamilyName: previousFamilyName, suffix: suffix)
                state = .loading
                URLSession.shared.load(Resource(method: .put, endpoint: .userName, body: name)) { [weak self] result in
                    switch result {
                    case .failure(let error):
                        print(error)
                        self?.state = .error(error)
                    case .success:
                        self?.state = .idle
                        self?.showNextStep = true
                    }
                }
            } catch let error as Name.Error {
                state = .nameError(error)
            } catch {
                state = .error(error)
            }
        }
    }
}

struct ConfirmName_Previews: PreviewProvider {
    static var previews: some View {
        ConfirmName(viewModel: ConfirmName.ViewModel(user: CurrentUser.antoine, onComplete: {}))
        ConfirmName(viewModel: ConfirmName.ViewModel(user: CurrentUser.antoine, state: .loading, onComplete: {}))
        ConfirmName(viewModel: ConfirmName.ViewModel(user: CurrentUser.antoine, state: .nameError(.familyNameIsEmpty), onComplete: {}))
    }
}
