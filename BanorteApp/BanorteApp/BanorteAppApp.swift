//
//  BanorteAppApp.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 24/10/25.
//

import SwiftUI

@main
struct BanorteAppApp: App {
    @StateObject private var sessionManager = SessionManager()
    
    var body: some Scene {
        WindowGroup {
            if sessionManager.isLoggedIn {
                ContentView()
                    .environmentObject(sessionManager)
            } else {
                LoginView()
                    .environmentObject(sessionManager)
            }
        }
    }
}
