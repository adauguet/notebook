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
    @State private(set) var receivedRequests: [RequestingUser] = []
    @State private(set) var sentRequests: [RequestedUser] = []
        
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
                contentView
            }
        }
    }
    
    @ViewBuilder
    var contentView: some View {
        switch kind {
        case .received:
            receivedRequestsView
                .onAppear {
                    WebService().getReceivedRequests { receivedRequests in
                        self.receivedRequests = receivedRequests
                    }
                }
        case .sent:
            sentRequestsView
                .onAppear {
                    WebService().getSentRequests { sentRequests in
                        self.sentRequests = sentRequests
                    }
                }
        }
    }
    
    @ViewBuilder
    var receivedRequestsView: some View {
        switch receivedRequests.count {
        case 0:
            VStack {
                Text("Aucune demande reçue")
            }.frame(maxWidth: /*@START_MENU_TOKEN@*/.infinity/*@END_MENU_TOKEN@*/, maxHeight: /*@START_MENU_TOKEN@*/.infinity/*@END_MENU_TOKEN@*/)
        default:
            List(receivedRequests) { receivedRequest in
                HStack {
                    Text(receivedRequest.firstName)
                    Text(receivedRequest.lastName)
                }
            }
            .listStyle(PlainListStyle())
        }
    }
    
    @ViewBuilder
    var sentRequestsView: some View {
        switch sentRequests.count {
        case 0:
            VStack {
                Text("Aucune demande envoyée")
            }.frame(maxWidth: /*@START_MENU_TOKEN@*/.infinity/*@END_MENU_TOKEN@*/, maxHeight: /*@START_MENU_TOKEN@*/.infinity/*@END_MENU_TOKEN@*/)
        default:
            List(sentRequests) { sentRequest in
                HStack {
                    Text(sentRequest.firstName)
                    Text(sentRequest.lastName)
                }
            }
            .listStyle(PlainListStyle())
        }
    }
}

struct RequestsView_Previews: PreviewProvider {
    static var previews: some View {
        RequestsView(receivedRequests: [antoine, antoine], sentRequests: [alice, alice])
        RequestsView()
    }
}

let antoine = RequestingUser(id: 1, firstName: "Antoine", lastName: "DAUGUET", receivedAt: Date(timeIntervalSince1970: 0), ignoredAt: Date(timeIntervalSince1970: 1))
let alice = RequestedUser(id: 1, firstName: "Alice", lastName: "DAUGUET", sentAt: Date(timeIntervalSince1970: 2))
