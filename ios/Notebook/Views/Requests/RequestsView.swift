//
//  RequestsView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 20/01/2021.
//

import SwiftUI

struct RequestsView: View {
    
    enum Tab {
        case received
        case sent
    }
        
    @State private(set) var kind: Tab = .received
    @ObservedObject var sentRequestsViewModel: SentRequestsViewModel = SentRequestsViewModel()
    @ObservedObject var receivedRequestsViewModel: ReceivedRequestsViewModel = ReceivedRequestsViewModel()

    var body: some View {
        NavigationView {
            VStack {
                Picker("requests_view.requests", selection: $kind) {
                    Text("requests_view.received").tag(Tab.received)
                    Text("requests_view.sent").tag(Tab.sent)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                switch kind {
                case .received:
                    ReceivedRequestsView(viewModel: receivedRequestsViewModel)
                        .frame(maxHeight: .infinity)
                case .sent:
                    SentRequestsView(viewModel: sentRequestsViewModel)
                        .frame(maxHeight: .infinity)
                }
            }
            .navigationBarTitle("requests_view.requests_title")
            .navigationBarItems(trailing: EditButton())
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .onAppear {
            receivedRequestsViewModel.loadReceivedRequests()
            sentRequestsViewModel.loadSentRequests()
        }
    }
}

extension RequestsView {
    
    class ReceivedRequestsViewModel: ObservableObject {
        enum State {
            case loading
            case loaded(receivedRequests: [RequestingUser])
            case error
        }
        
        @Published var state: State
        
        init(state: State = .loading) {
            self.state = state
        }
        
        func loadReceivedRequests() {
            URLSession.shared.load(Resource<[RequestingUser]>(get: .requestsReceived)) { result in
                switch result {
                case .success(let receivedRequests):
                    self.state = .loaded(receivedRequests: receivedRequests)
                case .failure:
                    self.state = .error
                }
            }
        }
        
        func acceptRequest(id: Int) {
            URLSession.shared.load(Resource<()>(put: .requestsAccept, body: id)) { result in
                switch result {
                case .success:
                    break
                case .failure:
                    break
                }
            }
        }
        
        func ignoreRequest(id: Int) {
            URLSession.shared.load(Resource<()>(put: .requestsIgnore, body: id)) { result in
                switch result {
                case .success:
                    break
                case .failure:
                    break
                }
            }
        }
    }
    
    class SentRequestsViewModel: ObservableObject {
        enum State {
            case loading
            case loaded(sentRequests: [RequestedUser])
            case error
        }
        
        @Published var state: State

        init(state: State = .loading) {
            self.state = state
        }
        
        func loadSentRequests() {
            URLSession.shared.load(Resource<[RequestedUser]>(get: .requestsSent)) { result in
                switch result {
                case .success(let sentRequests):
                    self.state = .loaded(sentRequests: sentRequests)
                case .failure:
                    self.state = .error
                }
            }
        }
        
        func cancelRequest(id: Int) {
            URLSession.shared.load(Resource<()>(delete: .requests, body: id)) { result in
                switch result {
                case .success:
                    break
                case .failure:
                    break
                }
            }
        }
    }
}

struct RequestsView_Previews: PreviewProvider {
    static let antoine = RequestingUser(id: 1, givenName: "Antoine", familyName: "DAUGUET", avatarURL: nil, receivedAt: Date(timeIntervalSince1970: 0), deniedAt: Date(timeIntervalSince1970: 1))
    static let alice = RequestedUser(id: 1, givenName: "Alice", familyName: "DAUGUET", avatarURL: nil, sentAt: Date(timeIntervalSince1970: 2))

    static var previews: some View {
        RequestsView()
        RequestsView(receivedRequestsViewModel: RequestsView.ReceivedRequestsViewModel(state: .loaded(receivedRequests: [])))
        RequestsView(receivedRequestsViewModel: RequestsView.ReceivedRequestsViewModel(state: .loaded(receivedRequests: [antoine])))
        RequestsView(receivedRequestsViewModel: RequestsView.ReceivedRequestsViewModel(state: .error))
        RequestsView(kind: .sent)
        RequestsView(kind: .sent, sentRequestsViewModel: RequestsView.SentRequestsViewModel(state: .loaded(sentRequests: [])))
        RequestsView(kind: .sent, sentRequestsViewModel: RequestsView.SentRequestsViewModel(state: .loaded(sentRequests: [alice])))
        RequestsView(kind: .sent, sentRequestsViewModel: RequestsView.SentRequestsViewModel(state: .error))
    }
}
