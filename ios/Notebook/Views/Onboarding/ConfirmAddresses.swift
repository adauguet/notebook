//
//  ConfirmAddresses.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 17/05/2021.
//

import SwiftUI

struct ConfirmAddresses: View {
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
        let contentView = ContentView(viewModel: viewModel)
            .navigationBarTitle("")
            .environmentObject(model)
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
                Logo()
                VStack(alignment: .leading) {
                    Text(String(format: NSLocalizedString("My address(es)", comment: ""), viewModel.addresses.count)).font(.title)
                    ScrollView {
                        VStack(alignment: .leading, spacing: 24) {
                            ForEach(viewModel.addresses.indices, id: \.self) { index in
                                AddressFieldView(address: Binding<Address>(get: {
                                    if viewModel.addresses.indices.contains(index) {
                                        return viewModel.addresses[index]
                                    } else {
                                        return .empty
                                    }
                                }, set: { newValue in
                                    viewModel.addresses[index] = newValue
                                })) {
                                    viewModel.addresses.remove(at: index)
                                }
                                if index < viewModel.addresses.indices.endIndex - 1 {
                                    Divider()
                                }
                            }
                            if viewModel.addresses.count < 3 {
                                Button("Add address") {
                                    viewModel.addresses.append(Address.empty)
                                }
                            }
                            Text("confirm_addresses.only_your_contacts")
                                .font(.callout)
                        }
                    }
                }
                NavigationLink(
                    destination: ConfirmProfilePicture(viewModel: ConfirmProfilePicture.ViewModel(avatarURL: viewModel.user.avatarURL)).environmentObject(model),
                    isActive: $viewModel.showNextStep,
                    label: {
                        EmptyView()
                    })
                HStack {
                    Button("confirm_addresses.skip", action: {
                        viewModel.showNextStep = true
                    })
                    .foregroundColor(.gray)
                    Spacer()
                    Button("confirm_addresses.next", action: viewModel.onClickNext)
                        .buttonStyle(FilledButtonStyle2())
                }
            }
            .padding()
            .navigationBarTitle("")
        }
    }    
}

struct AddressFieldView: View {
    @Binding var address: Address
    let onDelete: () -> Void
    
    var body: some View {
        HStack(alignment: .top) {
            VStack {
                TextField("Street", text: $address.street)
                TextField("Street line 2", text: $address.streetLine2)
                HStack {
                    TextField("Postal code", text: $address.postalCode).fixedSize()
                    TextField("City", text: $address.city)
                }
                TextField("Country", text: $address.country)
            }
            Button(action: {
                onDelete()
            }, label: {
                Image.multiply
            })
        }
        .textFieldStyle(RoundedBorderTextFieldStyle())
    }
}

extension ConfirmAddresses {
    class ViewModel: ObservableObject {
        enum Status {
            case idle
            case loading
            case error(Error)
        }
                
        @Published var status: Status
        @Published var addresses: [Address]
        @Published var showNextStep = false
        
        let user: CurrentUser
        
        init(user: CurrentUser, status: Status = .idle) {
            self.status = status
            if user.addresses.isEmpty {
                self.addresses = [.empty]
            } else {
                self.addresses = user.addresses
            }
            self.user = user
        }
        
        func onClickNext() {
            status = .loading
            let addresses = addresses.filter { $0.isNotEmpty }
            URLSession.shared.load(Resource(put: .userAddresses, body: addresses)) { [weak self] result in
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

struct ConfirmAddresses_Previews: PreviewProvider {
    static var previews: some View {
        let model = Model()
        ConfirmAddresses(viewModel: ConfirmAddresses.ViewModel(user: CurrentUser.antoine)).environmentObject(model)
        ConfirmAddresses(viewModel: ConfirmAddresses.ViewModel(user: CurrentUser.antoine2addresses)).environmentObject(model)
    }
}
