//
//  AccountView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 26/02/2021.
//

import SwiftUI
import Logging

struct AccountView: View {
    @EnvironmentObject var model: Model
    @ObservedObject var viewModel = ViewModel()
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    NavigationLink("account_view.my_details", destination: DetailsView())
                }
                Section {
                    HStack {
                        Button(action: {
                            viewModel.logout(success: {
                                self.model.state = .loggedOut
                            }) {
                                Environment.logger.warning("could not log out")
                            }
                        }, label: {
                            Text("account_view.log_out")
                                .foregroundColor(.red)
                        })
                    }
                }
            }
            .modifier(GroupedListModifier())
            .navigationBarTitle("account_view.account")
        }
    }
}

extension AccountView {
    class ViewModel: ObservableObject {
        func logout(success: @escaping () -> Void, failure: @escaping () -> Void) {
            DispatchQueue.global().async {
                URLSession.shared.load(API.logout) { result in
                    switch result {
                    case .failure:
                        failure()
                    case .success:
                        success()
                    }
                }
            }
        }
    }
}

struct AccountView_Previews: PreviewProvider {
    static var previews: some View {
        AccountView()
    }
}
