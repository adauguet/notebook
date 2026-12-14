//
//  ImportContacts.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 23/05/2021.
//

import SwiftUI
import Contacts

struct ImportContacts: View {
    @ObservedObject var viewModel: ViewModel
    @EnvironmentObject var model: Model
    
    func logIn() {
        model.state = .loggedIn
    }
    
    var body: some View {
        VStack(spacing: 32) {
            HStack {
                Spacer()
                Logo()
                Spacer()
            }
            HStack {
                Text("import_contacts.my_contacts").font(.title)
                Spacer()
            }
            switch viewModel.state {
            case .initial:
                InitialView(onClickImportContacts: viewModel.importContacts, onClickSkip: { viewModel.onComplete(completion: logIn) })
            case .loaded(cards: let cards):
                LoadedView(cards: cards, onClickSkip: { viewModel.onComplete(completion: logIn) }) { cards in
                    viewModel.upload(cards: cards, completion: { viewModel.onComplete(completion: logIn) })
                }
            case .uploading(let cards):
                Spacer()
                Text(String.localizedStringWithFormat(NSLocalizedString("Importing d contact(s)...", comment: ""), cards.count))
                Spacer()
                HStack {
                    Button("import_contacts.skip", action: { viewModel.onComplete(completion: logIn) }).foregroundColor(.gray)
                    Spacer()
                        .buttonStyle(FilledButtonStyle2())
                }
            case .failure:
                Spacer()
                VStack(spacing: 16) {
                    Text("⚠️").font(.title)
                    Text("import_contacts.failed_to_import_contacts")
                    Button("import_contacts.try_again", action: viewModel.onClickTryAgain)
                }
                Spacer()
                HStack {
                    Button("import_contacts.skip", action: { viewModel.onComplete(completion: logIn) })
                    .foregroundColor(.gray)
                    Spacer()
                        .buttonStyle(FilledButtonStyle2())
                }
            }
        }.padding()
    }
    
    struct InitialView: View {
        let onClickImportContacts: () -> Void
        let onClickSkip: () -> Void
        
        var body: some View {
            VStack(spacing: 32) {
                VStack(alignment: .leading, spacing: 32) {
                    Text("import_contacts.message")
                    HStack {
                        Spacer()
                        Button(action: onClickImportContacts, label: {
                            Text("import_contacts.import_my_contacts")
                                .font(.headline)
                                .padding(horizontal: 32, vertical: 16)
                        })
                        .background(Color.Notebook.blue)
                        .foregroundColor(.white)
                        .cornerRadius(5.0)
                        .shadow(color: .gray, radius: 3, x: 0, y: 3)
                        Spacer()
                    }
                    Spacer()
                }
                Spacer()
                HStack {
                    Button("import_contacts.skip", action: onClickSkip)
                        .foregroundColor(.gray)
                    Spacer()
                        .buttonStyle(FilledButtonStyle2())
                }
            }
        }
    }
    
    struct LoadedView: View {
        let cards: [CardData]
        let onClickSkip: () -> Void
        let onClickUpload: ([CardData]) -> Void
        
        var body: some View {
            VStack(alignment: .leading, spacing: 32) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        Text(key: "d contact(s) found:", arg: cards.count)
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(cards, id: \.self) { card in
                                HStack {
                                    Text(card.givenName)
                                    Text(card.familyName)
                                    Spacer()
                                }
                            }
                        }
                    }
                }
                HStack {
                    Button("import_contacts.skip", action: onClickSkip)
                        .foregroundColor(.gray)
                    Spacer()
                    Button(action: { onClickUpload(cards) }, label: {
                        Text(key: "Import d contact(s)", arg: cards.count)
                    })
                    .buttonStyle(FilledButtonStyle2())
                    .shadow(color: .gray, radius: 3, x: 0, y: 3)
                }
            }
        }
    }
}


extension Text {
    init(key: String, arg: CVarArg) {
        self.init(String.localizedStringWithFormat(NSLocalizedString(key, comment: ""), arg))
    }
}

extension ImportContacts {
    class ViewModel: ObservableObject {
        enum State {
            case initial
            case loaded(cards: [CardData])
            case uploading(cards: [CardData])
            case failure
        }
        
        @Published var state = State.initial
        
        init(state: State = .initial) {
            self.state = state
        }
        
        func onComplete(completion: @escaping () -> Void) {
            URLSession.shared.load(Resource(put: .userOnboarding)) { result in
                switch result {
                case .failure(let error):
                    print(#function, error)
                    completion()
                case .success:
                    completion()
                }
            }
        }
                
        func onClickTryAgain() {
            importContacts()
        }
        
        func importContacts() {
            var contacts = [CNContact]()
            let keysToFetch = [
                CNContactNamePrefixKey,
                CNContactGivenNameKey,
                CNContactMiddleNameKey,
                CNContactFamilyNameKey,
                CNContactPreviousFamilyNameKey,
                CNContactNameSuffixKey,
                CNContactNicknameKey,
                CNContactPhoneNumbersKey,
                CNContactEmailAddressesKey,
                CNContactPostalAddressesKey
//                CNContactNoteKey
            ] as [CNKeyDescriptor]
            do {
                try CNContactStore().enumerateContacts(with: CNContactFetchRequest(keysToFetch: keysToFetch)) {
                    (contact, _) in
                    contacts.append(contact)
                }
                state = .loaded(cards: contacts.map(CardData.init))
            } catch {
                print(#function, "unable to import contacts: \(error)")
                state = .failure
            }
        }
        
        func upload(cards: [CardData], completion: @escaping () -> Void) {
            state = .uploading(cards: cards)
            URLSession.shared.load(Resource(post: .cards, body: cards)) { [weak self] result in
                switch result {
                case .failure(let error):
                    print(#function, error)
                    self?.state = .failure
                case .success:
                    self?.onComplete {
                        completion()
                    }
                }
            }
        }
    }
}

struct ImportContacts_Previews: PreviewProvider {
    static var previews: some View {
        ImportContacts(viewModel: ImportContacts.ViewModel())
        ImportContacts(viewModel: ImportContacts.ViewModel(state: .loaded(cards: [.antoine, .alice])))
        ImportContacts(viewModel: ImportContacts.ViewModel(state: .loaded(cards: CardData.many)))
        ImportContacts(viewModel: ImportContacts.ViewModel(state: .uploading(cards: CardData.many)))
        ImportContacts(viewModel: ImportContacts.ViewModel(state: .failure))
    }
}
