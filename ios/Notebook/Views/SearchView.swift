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
                                userRow(user: user)
                            case .requested(let sentRequest):
                                sentRequestRow(user: user, sentRequest: sentRequest)
                            case .requesting(let receivedRequest):
                                receivedRequestRow(user: user, receivedRequest: receivedRequest)
                            case .contact(let since):
                                contactRow(user: user, since: since)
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
    
    @ViewBuilder
    func userRow(user: User) -> some View {
        HStack {
            Text(user.fullName)
                .lineLimit(1)
                .truncationMode(.tail)
            Spacer()
            Button("search_view.add") {
                viewModel.createRequest(id: user.id)
            }
            .buttonStyle(TextButtonStyle())
        }
    }
    
    @ViewBuilder
    func sentRequestRow(user: User, sentRequest: SentRequest) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Text(user.fullName)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Text("search_view.request_sent")
                    .foregroundColor(.gray)
                    .font(.caption)
            }
            Spacer()
            Button("search_view.cancel") {
                viewModel.cancelRequest(id: user.id)
            }
            .buttonStyle(TextButtonStyle())
        }
    }

    @ViewBuilder
    func receivedRequestRow(user: User, receivedRequest: ReceivedRequest) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Text(user.fullName)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Text("search_view.request_received")
                    .lineLimit(1)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
            Button("search_view.ignore") {
                viewModel.ignoreRequest(id: user.id)
            }
            .foregroundColor(.gray)
            .font(.caption)
            Button("search_view.accept") {
                viewModel.acceptRequest(id: user.id)
            }
            .buttonStyle(TextButtonStyle())
        }
    }
    
    @ViewBuilder
    func contactRow(user: User, since: Date) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Text(user.fullName)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Text("search_view.contact_added")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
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

    func ignoreRequest(id: Int) {
        URLSession.shared.load(Resource<()>(put: .requestsIgnore, body: id)) { [weak self] _ in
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
            case .failure:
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
        User(id: 1, firstName: "Antoine", lastName: "DAUGUET", status: .user),
        User(id: 2, firstName: "Alice", lastName: "DAUGUET", status: .requested(sentRequest: SentRequest(id: 1, sentAt: Date(timeIntervalSince1970: 1)))),
        User(id: 3, firstName: "Paul-Victor", lastName: "DAUGUET", status: .requesting(receivedRequest: ReceivedRequest(id: 1, receivedAt: Date(timeIntervalSince1970: 1), ignoredAt: nil))),
        User(id: 4, firstName: "Rose", lastName: "DAUGUET", status: .requesting(receivedRequest: ReceivedRequest(id: 2, receivedAt: Date(timeIntervalSince1970: 2), ignoredAt: Date(timeIntervalSince1970: 3)))),
        User(id: 5, firstName: "Emma", lastName: "DAUGUET", status: .contact(since: Date(timeIntervalSince1970: 4)))
    ]
    
    static var previews: some View {
        SearchView(isPresented: .constant(true), viewModel: SearchViewModel(searchText: "dauguet", state: .loaded(users)))
        SearchView(isPresented: .constant(true), viewModel: SearchViewModel(searchText: "dauguet", state: .loaded([])))
    }
}
