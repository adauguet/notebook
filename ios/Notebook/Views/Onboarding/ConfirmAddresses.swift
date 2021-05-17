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
                VStack(alignment: .leading) {
                    Text("My addresses").font(.title)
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
                            Button("Add address") {
                                viewModel.addresses.append(Address.empty)
                            }
                            Text("Only your contacts can access your addresses.")
                                .font(.callout)
                        }
                    }
                }
                HStack {
                    Button("Skip", action: {
                        viewModel.completeOnboarding {
                            self.model.state = .loggedIn
                        }
                    })
                    .foregroundColor(.gray)
                    Spacer()
                    Button("Finish") {
                        viewModel.onClickNext {
                            viewModel.completeOnboarding {
                                self.model.state = .loggedIn
                            }
                        }
                    }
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
                Image(systemName: "multiply")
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
        
        init(addresses: [Address], status: Status = .idle) {
            self.status = status
            if addresses.isEmpty {
                self.addresses = [.empty]
            } else {
                self.addresses = addresses
            }
        }
        
        func onClickNext(completion: @escaping () -> Void) {
            status = .loading
            let addresses = addresses.filter { $0.isNotEmpty }
            URLSession.shared.load(Resource(put: .userAddresses, body: addresses)) { [weak self] result in
                switch result {
                case .failure(let error):
                    self?.status = .error(error)
                case .success:
                    self?.status = .idle
                    completion()
                }
            }
        }
        
        func completeOnboarding(completion: @escaping () -> Void) {
            status = .loading
            URLSession.shared.load(Resource(put: .userOnboarding)) { [weak self] result in
                switch result {
                case .failure(let error):
                    print(error)
                    self?.status = .idle
                    completion()
                case .success:
                    self?.status = .idle
                    completion()
                }
            }
        }
    }
}

struct ConfirmAddresses_Previews: PreviewProvider {
    static var previews: some View {
        let model = Model()
        ConfirmAddresses(viewModel: ConfirmAddresses.ViewModel(addresses: CurrentUser.antoine.addresses)).environmentObject(model)
    }
}
