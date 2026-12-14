//
//  ContactCardEditView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 27/05/2021.
//

import SwiftUI

struct ContactCardEditView: View {
    
    class ViewModel: ObservableObject {
        @Published var card: Card
        @Published var status: EditableProfilePicture.Status
        
        init(card: Card) {
            self.card = card
            self.status = .url(card.imageURL)
        }
        
        func onClickDone(failure: @escaping () -> Void, success: @escaping (Card) -> Void) {
            URLSession.shared.load(Resource<Card>(put: .cardId(id: card.id), body: card)) { [weak self] result in
                switch result {
                case .failure(let error):
                    print(#function, error)
                case .success(var card):
                    guard let self = self else { return }
                    if case let .image(image) = self.status {
                        uploadCardImage(cardId: self.card.id, image: image) { error in
                            print(#function, error)
                        } success: { url in
                            card.imageURL = url
                            success(card)
                        }
                    } else {
                        success(card)
                        return
                    }
                }
            }
        }
        
        func onClickDelete(completion: @escaping () -> Void) {
            URLSession.shared.load(Resource(delete: .cardId(id: card.id))) { result in
                switch result {
                case .failure(let error):
                    print(#function, error)
                case .success:
                    completion()
                }
            }
        }
        
        func uploadImage(image: UIImage) {
            self.status = .image(image)
        }
    }
    
    @ObservedObject var viewModel: ViewModel
    @State var showConfirmDelete = false
    @SwiftUI.Environment(\.presentationMode) var presentationMode: Binding<PresentationMode>
    @State private var isShowingImagePicker = false
    @State private var inputImage: UIImage?
    
    var body: some View {
        List {
            Section(header: VStack(alignment: .center) {
                EditableProfilePicture(status: $viewModel.status, size: 150)
                Button(action: { isShowingImagePicker = true }, label: {
                    switch viewModel.status {
                    case .url(let url):
                        if url == nil {
                            Text("contact_card_edit_view.add_picture")
                        } else {
                            Text("contact_card_edit_view.edit_picture")
                        }
                    case .image:
                        Text("contact_card_edit_view.edit_picture")
                    }
                })
            }
            .modifier(SectionHeaderStyle())
            .frame(maxWidth: .infinity)) {}
            Section {
                TextField("contact_card_edit_view.prefix", text: $viewModel.card.prefix)
                TextField("contact_card_edit_view.given_name", text: $viewModel.card.givenName)
                TextField("contact_card_edit_view.middle_name", text: $viewModel.card.middleName)
                TextField("contact_card_edit_view.family_name", text: $viewModel.card.familyName)
                TextField("contact_card_edit_view.previous_family_name", text: $viewModel.card.previousFamilyName)
                TextField("contact_card_edit_view.suffix", text: $viewModel.card.suffix)
                TextField("contact_card_edit_view.nickname", text: $viewModel.card.nickname)
                
            }
            Section(header: Text("contact_card_edit_view.phone_numbers")) {
                ForEach(viewModel.card.phoneNumbers.indices, id: \.self) { index in
                    TextField("contact_card_edit_view.phone_number", text: Binding<String>(get: {
                        if viewModel.card.phoneNumbers.indices.contains(index) {
                            return viewModel.card.phoneNumbers[index]
                        } else {
                            return ""
                        }
                    }, set: { newValue in
                        viewModel.card.phoneNumbers[index] = newValue
                    }))
                }.onDelete(perform: deletePhoneNumbers)
                Button("contact_card_edit_view.add_phone_number") {}.onTapGesture {
                    viewModel.card.phoneNumbers.append("")
                }
            }
            Section(header: Text("contact_card_edit_view.emails")) {
                ForEach(viewModel.card.emails.indices, id: \.self) { index in
                    TextField("contact_card_edit_view.email", text: Binding<String>(get: {
                        if viewModel.card.emails.indices.contains(index) {
                            return viewModel.card.emails[index]
                        } else {
                            return ""
                        }
                    }, set: { newValue in
                        viewModel.card.emails[index] = newValue
                    }))
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                }.onDelete(perform: deleteEmails)
                Button("contact_card_edit_view.add_email") {}.onTapGesture {
                    viewModel.card.emails.append("")
                }
            }
            Section(header: Text("contact_card_edit_view.addresses")) {
                ForEach(viewModel.card.addresses.indices, id: \.self) { index in
                    EditAddressView(address: Binding<Address>(get: {
                        if viewModel.card.addresses.indices.contains(index) {
                            return viewModel.card.addresses[index]
                        } else {
                            return .empty
                        }
                    }, set: { newValue in
                        viewModel.card.addresses[index] = newValue
                    }))
                    .disableAutocorrection(true)
                }.onDelete(perform: deleteAddresses)
                Button("contact_card_edit_view.add_address") {}.onTapGesture {
                    viewModel.card.addresses.append(.empty)
                }
            }
            Section {
                Button("contact_card_edit_view.delete_contact", action: {
                    showConfirmDelete = true
                })
                .foregroundColor(.red)
                .buttonStyle(BorderlessButtonStyle())
            }
        }
        .listStyle(InsetGroupedListStyle())
        .alert(isPresented: $showConfirmDelete) { Alert(
            title: Text("contact_card_edit_view.delete_contact"),
            message: Text("contact_card_edit_view.are_you_sure"),
            primaryButton: .destructive(Text("contact_card_edit_view.delete")) {
                viewModel.onClickDelete {
                    self.presentationMode.wrappedValue.dismiss()
                }
            },
            secondaryButton: .cancel())
        }
        .sheet(isPresented: $isShowingImagePicker, onDismiss: {
            guard let image = inputImage?.reduce() else { return }
            viewModel.uploadImage(image: image)
        }) {
            ImagePicker(image: self.$inputImage)
        }
    }
    
    func deleteEmails(_ offsets: IndexSet) {
        viewModel.card.emails.remove(atOffsets: offsets)
    }
    
    func deletePhoneNumbers(_ offsets: IndexSet) {
        viewModel.card.phoneNumbers.remove(atOffsets: offsets)
    }
    
    func deleteAddresses(_ offsets: IndexSet) {
        viewModel.card.addresses.remove(atOffsets: offsets)
    }
}

struct ContactCardEditView_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = ContactCardEditView.ViewModel(card: .antoine)
        ContactCardEditView(viewModel: viewModel)
        ContactCardEditView(viewModel: viewModel).environment(\.locale, .fr)
    }
}

extension Locale {
    static let fr = Locale(identifier: "fr")
}
