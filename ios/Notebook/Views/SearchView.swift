//
//  Search.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 21/01/2021.
//

import SwiftUI
import Combine

struct SearchView: View {
    @Binding var isPresented: Bool
    @ObservedObject var viewModel = SearchViewModel()
    
    var body: some View {
        NavigationView {
            VStack {
                SearchBar(text: $viewModel.searchText, placeholder: NSLocalizedString("search_view.search", comment: ""))
                List(viewModel.users) { user in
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
                .listStyle(PlainListStyle())
                .navigationBarTitle("search_view.add_title")
                .navigationBarItems(trailing: Button("search_view.close") {
                    self.isPresented.toggle()
                })
            }
        }.navigationViewStyle(StackNavigationViewStyle())
    }
    
    @ViewBuilder
    func userRow(user: User) -> some View {
        Text(user.lastName)
        Text(user.firstName)
        Spacer()
        Button("search_view.add") {
            viewModel.createRequest(id: user.id)
        }
    }
    
    @ViewBuilder
    func sentRequestRow(user: User, sentRequest: SentRequest) -> some View {
        Text(user.lastName)
        Text(user.firstName)
        Spacer()
        Button("search_view.cancel") {
            viewModel.cancelRequest(id: user.id)
        }
    }

    @ViewBuilder
    func receivedRequestRow(user: User, receivedRequest: ReceivedRequest) -> some View {
        Text(user.lastName)
        Text(user.firstName)
        Spacer()
        Button("search_view.ignore") {
            viewModel.ignoreRequest(id: user.id)
        }
        Button("search_view.accept") {
            viewModel.acceptRequest(id: user.id)
        }
    }
    
    @ViewBuilder
    func contactRow(user: User, since: Date) -> some View {
        Text(user.lastName)
        Text(user.firstName)
    }
}

class SearchViewModel: ObservableObject {
    var subscription: Set<AnyCancellable> = []
    @Published var searchText: String = ""
    @Published private(set) var users: [User] = []
    
    init(searchText: String = "", users: [User] = []) {
        self.searchText = searchText
        self.users = users
    }
    
    func createRequest(id: Int) {
        WebService().postRequest(id: id) { [weak self] _ in
            self?.loadSearchResults()
        }
    }
    
    func cancelRequest(id: Int) {
        WebService().deleteRequest(id: id) { [weak self] _ in
            self?.loadSearchResults()
        }
    }
    
    func acceptRequest(id: Int) {
        WebService().acceptRequest(id: id) { [weak self] _ in
            self?.loadSearchResults()
        }
    }

    func ignoreRequest(id: Int) {
        WebService().ignoreRequest(id: id) { [weak self] _ in
            self?.loadSearchResults()
        }
    }
    
    private func loadSearchResults() {
        WebService().getUsers(query: searchText) { results in
            switch results {
            case .success(let users):
                self.users = users
            case .failure:
                break
            }
        }
    }
    
    init() {
        $searchText
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] string in
                self?.loadSearchResults()
            }
            .store(in: &subscription)
    }
}

struct Search_Preview: PreviewProvider {
    static let users = [
        User(id: 1, firstName: "Antoine", lastName: "DAUGUET", status: .user),
        User(id: 2, firstName: "Alice", lastName: "DAUGUET", status: .requested(sentRequest: SentRequest(id: 1, sentAt: Date(timeIntervalSince1970: 1)))),
        User(id: 3, firstName: "Victor", lastName: "DAUGUET", status: .requesting(receivedRequest: ReceivedRequest(id: 1, receivedAt: Date(timeIntervalSince1970: 1), ignoredAt: nil))),
        User(id: 4, firstName: "Rose", lastName: "DAUGUET", status: .requesting(receivedRequest: ReceivedRequest(id: 2, receivedAt: Date(timeIntervalSince1970: 2), ignoredAt: Date(timeIntervalSince1970: 3)))),
        User(id: 5, firstName: "Emma", lastName: "DAUGUET", status: .contact(since: Date(timeIntervalSince1970: 4)))
      ]
    
    static var previews: some View {
        SearchView(isPresented: .constant(true))
        SearchView(isPresented: .constant(true), viewModel: SearchViewModel(searchText: "dauguet", users: users))
    }
}
