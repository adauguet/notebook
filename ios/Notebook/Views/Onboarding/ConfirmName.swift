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
                    Text("confirm_name.my_name").font(.title)
                    VStack(alignment: .leading, spacing: 8) {
                        TextField("confirm_name.prefix", text: $viewModel.prefix)
                        TextField("confirm_name.given_name", text: $viewModel.givenName)
                        TextField("confirm_name.middle_name", text: $viewModel.middleName)
                        TextField("confirm_name.family_name", text: $viewModel.familyName)
                        TextField("confirm_name.maiden_name", text: $viewModel.previousFamilyName)
                        TextField("confirm_name.suffix", text: $viewModel.suffix)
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
                    Button("confirm_name.skip", action: {
                        viewModel.showNextStep = true
                    })
                    .foregroundColor(.gray)
                    Spacer()
                    Button("confirm_name.next", action: viewModel.onClickNext)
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
                
        init(user: CurrentUser, state: State = .idle, onComplete: @escaping () -> Void) {
            self.prefix = user.prefix ?? ""
            self.givenName = user.givenName
            self.middleName = user.middleName ?? ""
            self.familyName = user.familyName
            self.previousFamilyName = user.previousFamilyName ?? ""
            self.suffix = user.suffix ?? ""
            
            self.state = state
            
            self.user = user
        }
        
        var formErrorMessage: String? {
            switch state {
            case .nameError(.givenNameIsEmpty):
                return "confirm_name.given_name_must_not_be_empty"
            case .nameError(.familyNameIsEmpty):
                return "confirm_name.family_name_must_not_be_empty"
            default:
                return nil
            }
        }
        
        var errorMessage: String? {
            switch state {
            case .error:
                return "confirm_name.a_network_error_occurred"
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
        ConfirmName(viewModel: ConfirmName.ViewModel(user: CurrentUser.antoine, onComplete: {})).environmentObject(Model())
        ConfirmName(viewModel: ConfirmName.ViewModel(user: CurrentUser.antoine, state: .loading, onComplete: {})).environmentObject(Model())
        ConfirmName(viewModel: ConfirmName.ViewModel(user: CurrentUser.antoine, state: .nameError(.familyNameIsEmpty), onComplete: {})).environmentObject(Model())
    }
}
