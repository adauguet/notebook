//
//  GroupListModifier.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 05/03/2021.
//

import SwiftUI

struct GroupedListModifier: ViewModifier {
    func body(content: Content) -> some View {
        Group {
            if #available(iOS 14, *) {
                content
                    .listStyle(InsetGroupedListStyle())
            } else {
                content
                    .listStyle(GroupedListStyle())
            }
        }
    }
}
