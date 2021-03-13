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
    @State private var isShowingImagePicker = false
    @State private var inputImage: UIImage?
    @State private var image: UIImage?
    
    var body: some View {
        NavigationView {
            VStack {
                ZStack(alignment: Alignment(horizontal: .trailing, vertical: .top)) {
                    if let image = image {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 100, height: 100, alignment: .center)
                            .clipShape(Circle())
                            .clipped()
                    } else {
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .frame(width: 100, height: 100, alignment: .center)
                            .foregroundColor(Color(UIColor.systemGray4))
                    }
                    Button(action: {
                        isShowingImagePicker = true
                    }, label: {
                        ZStack {
                            Color.white
                                .frame(width: 22, height: 22, alignment: .center)
                                .clipShape(Circle())

                            Image(systemName: "pencil.circle.fill")
                                .resizable()
                                .frame(width: 22, height: 22, alignment: .center)
                    }
                        })
                }
                .padding()
                List {
                    Section {
                        NavigationLink("account_view.my_details", destination: DetailsView())
                    }
                    Section {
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
                .navigationBarTitle("")
                .navigationBarHidden(true)
                .sheet(isPresented: $isShowingImagePicker, onDismiss: loadImage) {
                    ImagePicker(image: self.$inputImage)
                }
             }
        }
    }
    
    func loadImage() {
        guard let inputImage = inputImage else { return }
        image = inputImage
    }
}

extension Bundle {
    var shortVersionString: String? {
        return infoDictionary?["CFBundleShortVersionString"] as? String
    }
    var buildVersion: String? {
        return infoDictionary?["CFBundleVersion"] as? String
    }
}

extension AccountView {
    class ViewModel: ObservableObject {
        func logout(success: @escaping () -> Void, failure: @escaping () -> Void) {
            DispatchQueue.global().async {
                URLSession.shared.load(Resource<()>(method: .delete, endpoint: .login)) { result in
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
