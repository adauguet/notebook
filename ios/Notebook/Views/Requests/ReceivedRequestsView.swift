//
//  ReceivedRequestsView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 22/01/2021.
//

import SwiftUI

struct ReceivedRequestsView: View {
    @ObservedObject var viewModel: RequestsView.ReceivedRequestsViewModel

    var body: some View {
        switch viewModel.state {
        case .loading:
            Spinner()
                .frame(maxHeight: .infinity)
        case .loaded(let receivedRequests):
            switch receivedRequests.count {
            case 0:
                VStack {
                    Text("received_requests_view.no_received_requests")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            default:
                List {
                    ForEach(receivedRequests.indices, id: \.self) { i in
                        HStack(spacing: 0) {
                            HStack(spacing: 12) {
                                ProfilePicture(avatarURL: receivedRequests[i].avatarURL)
                                VStack(alignment: .leading) {
                                    Text(receivedRequests[i].fullName)
                                        .lineLimit(1)
                                        .truncationMode(.tail)
                                    Text(RelativeDateTimeFormatter().localizedString(for: receivedRequests[i].receivedAt, relativeTo: Date()))
                                        .font(.caption)
                                        .foregroundColor(.gray)

                                }
                            }
                            Spacer()
                            Button {
                                viewModel.acceptRequest(id: receivedRequests[i].id)
                                switch viewModel.state {
                                case .loaded(var receivedRequests):
                                    receivedRequests.remove(at: i)
                                    viewModel.state = .loaded(receivedRequests: receivedRequests)
                                default:
                                    break
                                }
                            } label: {
                                Text("received_requests_view.accept")
                                    .padding(horizontal: 8, vertical: 4)
                            }
                            .buttonStyle(TextButtonStyle())
                        }
                    }
                    .onDelete(perform: deleteReceivedRequest)
                }
                .listStyle(PlainListStyle())
            }
        case .error:
            VStack(spacing: 20) {
                Text("received_requests_view.an_error_occured")
                    .foregroundColor(.gray)
                Button("received_requests_view.try_again") {
                    viewModel.state = .loading
                    viewModel.loadReceivedRequests()
                }
            }
        }
    }

    func deleteReceivedRequest(at offsets: IndexSet) {
        switch viewModel.state {
        case .loaded(var receivedRequests):
            let ids = offsets.map { receivedRequests[$0].id }
            for id in ids {
                viewModel.ignoreRequest(id: id)
            }
            receivedRequests.remove(atOffsets: offsets)
            viewModel.state = .loaded(receivedRequests: receivedRequests)
        default:
            break
        }
    }
}

struct ReceivedRequestsView_Previews: PreviewProvider {
    static let antoine = RequestingUser(id: 1, firstName: "Antoine", lastName: "DAUGUET", avatarURL: nil, receivedAt: Date(timeIntervalSince1970: 0), deniedAt: Date(timeIntervalSince1970: 1))

    static var previews: some View {
        ReceivedRequestsView(viewModel: RequestsView.ReceivedRequestsViewModel(state: .loaded(receivedRequests: [antoine])))
        ReceivedRequestsView(viewModel: RequestsView.ReceivedRequestsViewModel(state: .loaded(receivedRequests: [])))
    }
}
