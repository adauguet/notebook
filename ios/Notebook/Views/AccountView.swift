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

    var body: some View {
        NavigationView {
            VStack {
                ZStack(alignment: Alignment(horizontal: .trailing, vertical: .top)) {
                    ProfileView(image: viewModel.image)
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 150, height: 150, alignment: .center)
                        .foregroundColor(Color(UIColor.systemGray4))
                        .clipShape(Circle())
                        .clipped()
                    EditButton(isShowingImagePicker: $isShowingImagePicker)
                }
                .padding()
                List {
                    Section {
                        NavigationLink("account_view.my_details", destination: DetailsView(isNavigationBarHidden: $isNavigationBarHidden))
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
                .modifier(GroupedListModifier())
                .navigationBarTitle("account_view.account")
                .navigationBarHidden(isNavigationBarHidden)
                .sheet(isPresented: $isShowingImagePicker, onDismiss: {
                    guard let image = inputImage?.resizeToFit(200) else { return }
                    viewModel.loadImage(image: image)
                }) {
                    ImagePicker(image: self.$inputImage)
                }
                .onAppear {
                    isNavigationBarHidden = true
                }
            }
        }.onAppear(perform: viewModel.loadUserDetails)
    }
    
    struct EditButton: View {
        @Binding var isShowingImagePicker: Bool
        
        var body: some View {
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
        var image: UIImage?
        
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

extension UIImage {
    func resizeToFit(_ value: CGFloat) -> UIImage {
        let ratio = value / min(size.height, size.width)
        let target = size.applying(CGAffineTransform(scaleX: ratio, y: ratio))
        return UIGraphicsImageRenderer(size: target).image { _ in
            self.draw(in: CGRect(origin: .zero, size: target))
        }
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
        @Published var image: UIImage?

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
            URLSession.shared.load(Resource<Details>(get: .user)) { result in
                switch result {
                case .success(let details):
                    guard let url = details.avatarURL else { return }
                    URLSession.shared.dataTask(with: url) { data, _, error in
                        if let error = error {
                            return print(error)
                        }
                        guard let data = data else { return }
                        let image = UIImage(data: data)
                        DispatchQueue.main.async {
                            self.image = image
                        }
                    }.resume()
                case .failure:
                    break
                }
            }
        }

        func loadImage(image: UIImage) {
            self.image = image
            AF.upload(multipartFormData: { multipartFormData in
                if let data = image.pngData() {
                    multipartFormData.append(data, withName: "avatar", fileName: "avatar.png", mimeType: "image/png")
                }
            }, to: Environment.avatarURL)
            .response { response in
                switch response.result {
                case .failure(let error):
                    print(#function, error)
                case .success:
                    print(#function)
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
