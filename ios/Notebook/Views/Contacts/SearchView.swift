//
//  Search.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 21/01/2021.
//

import Combine
import SwiftUI

struct SearchView: View {
    @Binding var isPresented: Bool
    @ObservedObject var viewModel = SearchViewModel()
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading) {
                Text("search_view.description")
                    .padding(horizontal: 16, vertical: 0)
                    .font(.callout)
                SearchBar(text: $viewModel.searchText, placeholder: NSLocalizedString("search_view.search", comment: ""))
                    .navigationBarTitle("search_view.add_title")
                    .navigationBarItems(trailing: Button("search_view.close") {
                        self.isPresented.toggle()
                    })
                switch viewModel.state {
                case .idle:
                    Spacer()
                case .noResults:
                    VStack(spacing: 32) {
                        Text("search_view.no_results")
                        NavigationLink("search_view.invite_to_corepertoire", destination: InviteView())
                    }
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    Spacer()
                case .loaded([]):
                    List {}
                case .loaded(let users):
                    List {
                        ForEach(users) { user in
                            switch user.status {
                            case .user:
                                UserRow(user: user) { userId in
                                    viewModel.createRequest(id: userId)
                                }
                            case .requested:
                                RequestRow(user: user) { userId in
                                    viewModel.cancelRequest(id: userId)
                                }
                            case .requesting:
                                ReceivedRequestRow(user: user) { userId in
                                    viewModel.acceptRequest(id: userId)
                                }
                            case .contact:
                                ContactRow(user: user)
                            }
                        }
                        NavigationLink(
                            destination: InviteView(),
                            label: {
                                HStack {
                                    Image(systemName: "envelope").foregroundColor(.gray)
                                    Text("search_view.invite_to_corepertoire")
                                }
                            })
                    }
                    .listStyle(PlainListStyle())
                }
            }
        }.navigationViewStyle(StackNavigationViewStyle())
    }
        
    struct UserRow: View {
        let user: User
        let onAdd: (Int) -> Void
        
        var body: some View {
            HStack {
                HStack(spacing: 12) {
                    ProfilePicture(avatarURL: user.avatarURL)
                    Text(user.fullName)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                Spacer()
                Button("search_view.add") {
                    onAdd(user.id)
                }
                .buttonStyle(TextButtonStyle())
            }
        }
    }
        
    struct RequestRow: View {
        let user: User
        let onCancel: (Int) -> Void
        
        var body: some View {
            HStack {
                HStack(spacing: 12) {
                    ProfilePicture(avatarURL: user.avatarURL)
                    VStack(alignment: .leading) {
                        Text(user.fullName)
                            .lineLimit(1)
                            .truncationMode(.tail)
                        Text("search_view.request_sent")
                            .foregroundColor(.gray)
                            .font(.caption)
                    }
                }
                Spacer()
                Button("search_view.cancel") {
                    onCancel(user.id)
                }
                    .buttonStyle(TextButtonStyle())
            }
        }
    }
    
    struct ReceivedRequestRow: View {
        let user: User
        let onClick: (Int) -> Void
        
        var body: some View {
            HStack {
                HStack(spacing: 12) {
                    ProfilePicture(avatarURL: user.avatarURL)
                    VStack(alignment: .leading) {
                        Text(user.fullName)
                            .lineLimit(1)
                            .truncationMode(.tail)
                        Text("search_view.request_received")
                            .lineLimit(1)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                Spacer()
                Button("search_view.accept", action: { onClick(user.id) })
                    .buttonStyle(TextButtonStyle())
            }
        }
    }
    
    struct ContactRow: View {
        let user: User
        
        var body: some View {
            HStack(spacing: 12) {
                ProfilePicture(avatarURL: user.avatarURL)
                VStack(alignment: .leading) {
                    Text(user.fullName)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Text("search_view.contact_added")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
        }
    }
}

class SearchViewModel: ObservableObject {
    var subscription: Set<AnyCancellable> = []
    @Published var searchText: String = ""
    @Published private(set) var state: State = .idle
    
    enum State {
        case idle
        case loaded([User])
        case noResults
    }
    
    init(searchText: String = "", state: State = .idle) {
        self.searchText = searchText
        self.state = state
    }
    
    func createRequest(id: Int) {
        URLSession.shared.load(Resource<()>(post: .requests, body: id)) { [weak self] _ in
            self?.loadSearchResults()
        }
    }
    
    func cancelRequest(id: Int) {
        URLSession.shared.load(Resource<()>(delete: .requests, body: id)) { [weak self] _ in
            self?.loadSearchResults()
        }
    }
    
    func acceptRequest(id: Int) {
        URLSession.shared.load(Resource<()>(put: .requestsAccept, body: id)) { [weak self] _ in
            self?.loadSearchResults()
        }
    }
    
    private func loadSearchResults() {
        URLSession.shared.load(Resource<[User]>(get: .users(query: searchText))) { [weak self] results in
            guard let self = self else { return }
            switch results {
            case .success(let users):
                if users.isEmpty && !self.searchText.isEmpty {
                    self.state = .noResults
                } else {
                    self.state = .loaded(users)
                }
            case .failure(let error):
                print(#function, error)
                break
            }
        }
    }
    
    init() {
        $searchText
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] output in
                self?.loadSearchResults()
            }
            .store(in: &subscription)
    }
}

struct Search_Preview: PreviewProvider {
    static let users = [
        User(givenName: "Antoine", familyName: "DAUGUET", status: .user),
        User(givenName: "Alice", familyName: "DAUGUET",
            status: .requested(sentRequest: SentRequest(id: 1, sentAt: Date(timeIntervalSince1970: 1)))
        ),
        User(givenName: "Paul-Victor", familyName: "DAUGUET",
            status: .requesting(receivedRequest: ReceivedRequest(id: 1, receivedAt: Date(timeIntervalSince1970: 1), ignoredAt: nil))
        ),
        User(givenName: "Rose", familyName: "DAUGUET", status: .requesting(
                receivedRequest: ReceivedRequest(
                    id: 2,
                    receivedAt: Date(timeIntervalSince1970: 2),
                    ignoredAt: Date(timeIntervalSince1970: 3)
                )
            )
        ),
        User(givenName: "Emma", familyName: "DAUGUET", status: .contact(since: Date(timeIntervalSince1970: 4)))
    ]
    
    static var previews: some View {
        SearchView(isPresented: .constant(true), viewModel: SearchViewModel(searchText: "dauguet", state: .loaded(users)))
    }
}
