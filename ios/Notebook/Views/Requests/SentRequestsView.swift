//
//  SentRequestsList.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 22/01/2021.
//

import SwiftUI

struct SentRequestsView: View {
    @ObservedObject var viewModel: RequestsView.SentRequestsViewModel

    var body: some View {
        switch viewModel.state {
        case .loading:
            Spinner()
        case .loaded(let sentRequests):
            switch sentRequests.count {
            case 0:
                VStack {
                    Text("sent_requests_view.no_sent_requests")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            default:
                List {
                    ForEach(sentRequests, id: \.id) { sentRequest in
                        HStack(spacing: 12) {
                            ProfilePicture(avatarURL: sentRequest.avatarURL)
                            VStack(alignment: .leading) {
                                Text(sentRequest.fullName)
                                Text(RelativeDateTimeFormatter().localizedString(for: sentRequest.sentAt, relativeTo: Date()))
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .onDelete(perform: deleteSentRequests)
                }
                .listStyle(PlainListStyle())
            }
        case .error:
            VStack(spacing: 20) {
                Text("sent_requests_view.an_error_occured")
                    .foregroundColor(.gray)
                Button("sent_requests_view.try_again") {
                    viewModel.state = .loading
                    viewModel.loadSentRequests()
                }
            }
        }
    }

    func deleteSentRequests(at offsets: IndexSet) {
        switch viewModel.state {
        case .loaded(var sentRequests):
            let ids = offsets.map { sentRequests[$0].id }
            for id in ids {
                viewModel.cancelRequest(id: id)
            }
            sentRequests.remove(atOffsets: offsets)
            viewModel.state = .loaded(sentRequests: sentRequests)
        default:
            break
        }
    }
}
