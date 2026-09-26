//
//  RunnerApp.swift
//  Treble Companion Extension
//
//  Created by Henrik Reinstädtler on 20.10.20.
//

import SwiftUI

@main
struct RunnerApp: App {
    @State var vm: MainViewModel = MainViewModel(connectivityProvider: ConnectivityProvider())
    var body: some Scene {
        WindowGroup {
            NavigationView {
                ContentView(viewModel:vm)
            }
        }
    }
}
