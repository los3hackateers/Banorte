//
//  BanorteAppApp.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 24/10/25.
//

import SwiftUI
import SwiftData

@main
struct BanorteAppApp: App {
    @StateObject private var sessionManager = SessionManager()
    
    // Configurar SwiftData para recibos
    let modelContainer: ModelContainer
    
    init() {
        do {
            modelContainer = try ModelContainer(for: Receipt.self)
        } catch {
            fatalError("Could not initialize ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            if sessionManager.isLoggedIn {
                ContentView()
                    .environmentObject(sessionManager)
                    .modelContainer(modelContainer)
            } else {
                LoginView()
                    .environmentObject(sessionManager)
            }
        }
    }
}
