//
//  AccountView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 26/02/2021.
//

import Alamofire
import Logging
import SwiftUI

struct AccountView: View {
    @EnvironmentObject var model: Model
    @ObservedObject var viewModel = ViewModel()
    
    @State private var isShowingImagePicker = false
    @State private var inputImage: UIImage?
    @State var isNavigationBarHidden: Bool = true
    
    var addEditButtonTitle: LocalizedStringKey {
        switch viewModel.imageStatus {
        case .url(let url):
            if url == nil {
                return "contact_card_edit_view.add_picture"
            } else {
                return "contact_card_edit_view.edit_picture"
            }
        case .image:
            return "contact_card_edit_view.edit_picture"
        }
    }

    var body: some View {
        NavigationView {
            VStack {
                VStack {
                    EditableProfilePicture(status: $viewModel.imageStatus, size: 150)
                    Button(addEditButtonTitle) {
                        isShowingImagePicker = true
                    }
                }
                .padding()
                List {
                    Section {
                        NavigationLink("account_view.my_details", destination: CurrentUserView(isNavigationBarHidden: $isNavigationBarHidden))
                    }
                    Section {
                        NavigationLink("account_view.sync_ios", destination: TutorielView())
                    }
                    Section {
                        VersionView()
                        HStack {
                            LogoutButton(viewModel: viewModel)
                                .environmentObject(model)
                        }
                    }
                }
                .listStyle(InsetGroupedListStyle())
                .navigationBarTitle("account_view.account")
                .navigationBarHidden(isNavigationBarHidden)
                .onAppear {
                    isNavigationBarHidden = true
                }
            }
        }
        .onAppear(perform: viewModel.loadUserDetails)
        .sheet(isPresented: $isShowingImagePicker, onDismiss: {
            guard let image = inputImage?.reduce() else { return }
            viewModel.uploadImage(image: image)
        }) {
            ImagePicker(image: self.$inputImage)
        }
    }
        
    struct VersionView: View {
        var body: some View {
            if let version = Bundle.main.shortVersionString {
                HStack {
                    Text("account_view.version")
                    Spacer()
                    if let build = Bundle.main.buildVersion {
                        Text("\(version) (\(build))")
                            .foregroundColor(.gray)
                    } else {
                        Text(version)
                            .foregroundColor(.gray)
                    }
                }
            }
        }
    }
    
    struct LogoutButton: View {
        @EnvironmentObject var model: Model
        var viewModel: ViewModel
        
        var body: some View {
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
    
    struct ProfileView: View {
        @Binding var image: UIImage?
        
        var body: some View {
            if let image = image {
                return Image(uiImage: image)
                    .resizable()
            } else {
                return Image(systemName: "person.crop.circle.fill")
                    .resizable()
            }
        }
    }
}

extension AccountView {
    class ViewModel: ObservableObject {
        @Published var imageStatus: EditableProfilePicture.Status = .url(nil)
        
        func logout(success: @escaping () -> Void, failure: @escaping () -> Void) {
            DispatchQueue.global().async {
                URLSession.shared.load(Resource<Void>(method: .delete, endpoint: .login)) { result in
                    switch result {
                    case .failure:
                        failure()
                    case .success:
                        success()
                    }
                }
            }
        }

        func loadUserDetails() {
            URLSession.shared.load(Resource<CurrentUserData>(get: .user)) { result in
                switch result {
                case .success(let currentUserData):
                    guard let url = currentUserData.avatarURL else { return }
                    URLSession.shared.dataTask(with: url) { data, _, error in
                        if let error = error {
                            return print(#function, error)
                        }
                        guard let data = data else { return }
                        if let image = UIImage(data: data) {
                            DispatchQueue.main.async {
                                self.imageStatus = .image(image)
                            }
                        }
                    }.resume()
                case .failure:
                    break
                }
            }
        }
        
        func uploadImage(image: UIImage) {
            self.imageStatus = .image(image)
            Notebook.uploadImage(image: image) { error in
                print(#function, error)
            } success: {
                print(#function)
            }
        }
    }
}

struct AccountView_Previews: PreviewProvider {
    static var previews: some View {
        AccountView().environmentObject(Model())
    }
}
