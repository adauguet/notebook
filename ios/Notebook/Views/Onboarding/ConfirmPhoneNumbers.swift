//
//  PhoneNumbers.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 12/05/2021.
//

import SwiftUI

struct ConfirmPhoneNumbers: View {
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
                    Text(String(format: NSLocalizedString("My phone number(s)", comment: ""), viewModel.strings.count)).font(.title)
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(viewModel.strings.indices, id: \.self) { index in
                            PhoneNumberFieldView(value: Binding<String>(get: {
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
                            Button("confirm_phone_numbers.add_phone_number") {
                                viewModel.strings.append("")
                            }
                        }
                    }
                    Text("confirm_phone_numbers.only_your_contacts")
                        .font(.callout)
                }
                Spacer()
                NavigationLink(
                    destination: ConfirmAddresses(viewModel: ConfirmAddresses.ViewModel(addresses: viewModel.user.addresses)).environmentObject(model),
                    isActive: $viewModel.showNextStep,
                    label: {
                        EmptyView()
                    })
                HStack {
                    Button("confirm_phone_numbers.skip", action: {
                        viewModel.showNextStep = true
                    })
                    .foregroundColor(.gray)
                    Spacer()
                    Button("confirm_phone_numbers.next", action: viewModel.onClickNext)
                        .buttonStyle(FilledButtonStyle2())
                }
            }
            .padding()
            .navigationBarTitle("")
        }
    }
    
}

struct PhoneNumberFieldView: View {
    @Binding var value: String
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            TextField("confirm_phone_numbers.phone_number", text: $value)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            Button(action: {
                onDelete()
            }, label: {
                Image(systemName: "multiply")
            })
        }
    }
}

extension ConfirmPhoneNumbers {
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
        
        init(user: CurrentUser, status: Status = .idle) {
            self.status = status
            if user.phoneNumbers.isEmpty {
                self.strings = [""]
            } else {
                self.strings = user.phoneNumbers
            }
            self.user = user
        }
        
        func onClickNext() {
            status = .loading
            let phoneNumbers = strings.filter { $0.isNotEmpty }
            URLSession.shared.load(Resource(put: .userPhoneNumbers, body: phoneNumbers)) { [weak self] result in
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

struct ConfirmPhoneNumbers_Previews: PreviewProvider {
    static var previews: some View {
        let model = Model()
        ConfirmPhoneNumbers(viewModel: ConfirmPhoneNumbers.ViewModel(user: CurrentUser.antoine)).environmentObject(model)
        ConfirmPhoneNumbers(viewModel: ConfirmPhoneNumbers.ViewModel(user: .withoutPhones)).environmentObject(model)
    }
}
