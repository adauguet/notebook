//
//  NotebookApp.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

import SwiftUI
import Logging

@main
struct NotebookApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView().environmentObject(Model())
        }
    }
}
