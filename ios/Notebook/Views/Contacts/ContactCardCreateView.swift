//
//  CreateCardView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 28/05/2021.
//

import SwiftUI

struct ContactCardCreateView: View {
    class ViewModel: ObservableObject {
        var card: Card
        @Published var image: UIImage?
        
        init(card: Card) {
            self.card = card
        }
        
        func onClickDone(success: @escaping () -> Void) {
            card.emails = card.emails.filter { $0.isNotEmpty }
            card.phoneNumbers = card.phoneNumbers.filter { $0.isNotEmpty }
            card.addresses = card.addresses.filter { $0.isNotEmpty }
            URLSession.shared.load(Resource<Int>(post: .card, body: card)) { [weak self] result in
                switch result {
                case .failure(let error):
                    print(#function, error)
                case .success(let cardId):
                    guard let image = self?.image else {
                        success()
                        return
                    }
                    uploadCardImage(cardId: cardId, image: image) { error in
                        print(error)
                    } success: { _ in
                        success()
                    }
                }
            }
        }
    }
    
    @Binding var isPresented: Bool
    @ObservedObject var viewModel: ViewModel
    @State private var isShowingImagePicker = false
    @State private var inputImage: UIImage?
    
    var body: some View {
        NavigationView {
            List {
                Section(header: VStack(alignment: .center) {
                    ProfilePictureView(image: $viewModel.image)
                        .padding(horizontal: 0, vertical: 8)
                    Button(action: { isShowingImagePicker = true }, label: {
                        if viewModel.image == nil {
                            Text("contact_card_edit_view.add_picture")
                        } else {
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
                    ForEach(viewModel.card.phoneNumbers.indices, id: \.self) { i in
                        TextField("contact_card_edit_view.phone_number", text: $viewModel.card.phoneNumbers[i])
                    }.onDelete(perform: deletePhoneNumbers)
                    Button("contact_card_edit_view.add_phone_number") {}.onTapGesture {
                        viewModel.card.phoneNumbers.append("")
                    }
                }
                Section(header: Text("contact_card_edit_view.emails")) {
                    ForEach(viewModel.card.emails.indices, id: \.self) { i in
                        TextField("contact_card_edit_view.email", text: $viewModel.card.emails[i])
                    }.onDelete(perform: deleteEmails)
                    Button("contact_card_edit_view.add_email") {}.onTapGesture {
                        viewModel.card.emails.append("")
                    }
                }
                Section(header: Text("contact_card_edit_view.addresses")) {
                    ForEach(viewModel.card.addresses.indices, id: \.self) { i in
                        EditAddressView(address: $viewModel.card.addresses[i])
                    }.onDelete(perform: deleteAddresses)
                    Button("contact_card_edit_view.add_address") {}.onTapGesture {
                        viewModel.card.addresses.append(.empty)
                    }
                }
                Section(header: Text("contact_card_edit_view.note")) {
                    if #available(iOS 14.0, *) {
                        TextEditor(text: $viewModel.card.note)
                    } else {
                        TextView(text: $viewModel.card.note)
                            .frame(height: 100)
                    }
                }
            }
            .modifier(GroupedListModifier())
            .navigationBarTitle("contact_card_create_view.new_contact", displayMode: .inline)
            .navigationBarItems(leading: Button("contact_card_create_view.cancel") {
                self.isPresented = false
            }, trailing: Button("contact_card_create_view.done") {
                viewModel.onClickDone {
                    self.isPresented = false
                }
            })
            .sheet(isPresented: $isShowingImagePicker, onDismiss: {
                guard let image = inputImage?.reduce() else { return }
                viewModel.image = image
            }) {
                ImagePicker(image: self.$inputImage)
            }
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

struct SectionHeaderStyle: ViewModifier {
    func body(content: Content) -> some View {
        Group {
            if #available(iOS 14, *) {
                AnyView(content.textCase(.none))
            } else {
                content
            }
        }
    }
}

struct ProfilePictureView: View {
    @Binding var image: UIImage?
    
    var body: some View {
        if let image = image {
            Image(uiImage: image)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 150, height: 150, alignment: .center)
                .foregroundColor(Color(UIColor.systemGray4))
                .clipShape(Circle())
                .clipped()
            
        } else {
            ZStack {
                LinearGradient(
                    gradient: Gradient(
                        colors: [
                            Color(UIColor.systemGray2),
                            Color(UIColor.systemGray)
                        ]
                    ),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .mask(
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .frame(width: 200, height: 200, alignment: .center)
                        .padding()
                        .aspectRatio(contentMode: .fit)
                )
            }
            .frame(width: 200, height: 200, alignment: .center)
        }
    }
}

struct ContactCardCreateView_Previews: PreviewProvider {
    static var previews: some View {
        ContactCardCreateView(
            isPresented: .constant(true),
            viewModel: ContactCardCreateView.ViewModel(card: .empty)
        )
        ContactCardCreateView(
            isPresented: .constant(true),
            viewModel: ContactCardCreateView.ViewModel(card: .empty)
        )
        .environment(\.locale, Locale(identifier: "fr"))
    }
}

struct TextView: UIViewRepresentable {
    @Binding var text: String
    
    func makeUIView(context: Context) -> UITextView {
        let view = UITextView()
        view.isScrollEnabled = true
        view.isEditable = true
        view.isUserInteractionEnabled = true
        view.frame = CGRect(x: 0, y: 0, width: 200, height: 2000)
        return view
    }
    
    func updateUIView(_ uiView: UITextView, context: Context) {
        uiView.text = text
    }
}
