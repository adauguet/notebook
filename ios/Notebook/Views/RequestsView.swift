//
//  RequestsView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 20/01/2021.
//

import SwiftUI

struct RequestsView: View {
    
    enum Kind {
        case received
        case sent
    }
        
    @State private(set) var kind: Kind = .received
    @ObservedObject var sentRequestsViewModel: SentRequestsViewModel = SentRequestsViewModel()
    @ObservedObject var receivedRequestsViewModel: ReceivedRequestsViewModel = ReceivedRequestsViewModel()

    var body: some View {
        NavigationView {
            VStack {
                Picker("Demandes", selection: $kind) {
                    Text("Reçues").tag(Kind.received)
                    Text("Envoyées").tag(Kind.sent)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                .navigationBarTitle("Demandes")
                switch kind {
                case .received:
                    ReceivedRequestsView(viewModel: receivedRequestsViewModel)
                        .frame(maxHeight: .infinity)
                        .onAppear {
                            receivedRequestsViewModel.loadReceivedRequests()
                        }
                case .sent:
                    SentRequestsView(viewModel: sentRequestsViewModel)
                        .frame(maxHeight: .infinity)
                        .onAppear {
                            sentRequestsViewModel.loadSentRequests()
                        }
                }
            }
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
            WebService().getReceivedRequests { result in
                switch result {
                case .success(let receivedRequests):
                    self.state = .loaded(receivedRequests: receivedRequests)
                case .failure:
                    self.state = .error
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
            WebService().getSentRequests { result in
                switch result {
                case .success(let sentRequests):
                    self.state = .loaded(sentRequests: sentRequests)
                case .failure:
                    self.state = .error
                }
            }
        }
    }
}

struct RequestsView_Previews: PreviewProvider {
    static let antoine = RequestingUser(id: 1, firstName: "Antoine", lastName: "DAUGUET", receivedAt: Date(timeIntervalSince1970: 0), deniedAt: Date(timeIntervalSince1970: 1))
    static let alice = RequestedUser(id: 1, firstName: "Alice", lastName: "DAUGUET", sentAt: Date(timeIntervalSince1970: 2))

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
