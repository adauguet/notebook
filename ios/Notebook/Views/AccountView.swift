//
//  AccountView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 26/02/2021.
//

import SwiftUI

struct AccountView: View {
    @EnvironmentObject var model: Model
    @ObservedObject var viewModel = ViewModel()
    
    var body: some View {
        Button {
            viewModel.logout(success: {
                self.model.state = .loggedOut
            }) {
                print("could not log out")
            }
        } label: {
            Text("Se déconnecter")
                .fontWeight(.semibold)
                .padding(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
        }
        .buttonStyle(FilledButton())
    }
}

extension AccountView {
    class ViewModel: ObservableObject {
        func logout(success: @escaping () -> Void, failure: @escaping () -> Void) {
            DispatchQueue.global().async {
                WebService().logout() { result in
                    print(result)
                    switch result {
                    case .failure(let error):
                        print(error)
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
