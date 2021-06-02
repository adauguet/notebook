//
//  ConfirmAvatar.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 18/05/2021.
//

import SwiftUI
import SDWebImageSwiftUI

struct ConfirmAvatar: View {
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
        @State private var isShowingImagePicker = false
        @State private var inputImage: UIImage?

        var body: some View {
            VStack(spacing: 32) {
                Spacer()
                Logo()
                VStack {
                    Text("My profile picture").font(.title)
                    ProfilePictureView(image: $viewModel.image)
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 150, height: 150, alignment: .center)
                        .foregroundColor(Color(UIColor.systemGray4))
                        .clipShape(Circle())
                        .clipped()
                }
                Button("add profile picture") {
                    isShowingImagePicker = true
                }
                Spacer()
                NavigationLink(
                    destination: ImportContacts(viewModel: ImportContacts.ViewModel()).environmentObject(model),
                    isActive: $viewModel.showNextStep,
                    label: {
                        EmptyView()
                    })
                HStack {
                    Button("Skip", action: {
                        viewModel.onComplete()
                    })
                    .foregroundColor(.gray)
                    Spacer()
                    Button("Next") {
                        viewModel.onClickNext {
                            viewModel.onComplete()
                        }
                    }
                    .buttonStyle(FilledButtonStyle2())
                }
            }
            .padding()
            .navigationBarTitle("")
            .sheet(isPresented: $isShowingImagePicker, onDismiss: {
                guard let image = inputImage?.reduce() else { return }
                viewModel.image = image
            }) {
                ImagePicker(image: self.$inputImage)
            }
        }
    }
    
    struct ProfilePictureView: View {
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

extension ConfirmAvatar {
    class ViewModel: ObservableObject {
        enum Status {
            case idle
            case loading
            case error(Error)
        }
                
        @Published var status: Status
        @Published var showNextStep = false
        @Published var image: UIImage?

        init(avatarURL: URL?, status: Status = .idle) {
            self.status = status
            
            if let url = avatarURL {
                URLSession.shared.dataTask(with: url) { data, _, error in
                    if let error = error {
                        return print(error)
                    }
                    guard let data = data else { return }
                    let image = UIImage(data: data)
                    DispatchQueue.main.async { [weak self] in
                        self?.image = image
                    }
                }.resume()
            }
        }
        
        func onClickNext(completion: @escaping () -> Void) {
            if let image = image {
                Notebook.uploadImage(image: image) { error in
                    print(#function, error)
                } success: {
                    completion()
                }
            } else {
                completion()
            }
        }
        
        func onComplete() {
            status = .idle
            showNextStep = true
        }
    }
}

struct ConfirmAvatar_Previews: PreviewProvider {
    static var previews: some View {
        ConfirmAvatar(viewModel: ConfirmAvatar.ViewModel(avatarURL: CurrentUser.antoine.avatarURL)).environmentObject(Model())
    }
}
