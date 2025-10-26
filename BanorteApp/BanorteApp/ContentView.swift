//
//  ContentView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 24/10/25.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var session: SessionManager

    var body: some View {
        if let user = session.currentUser, user.isAdmin {
            AdminDashboardView()
                .environmentObject(session)
        } else {
            TabView{
                PagarView()
                    .tabItem {
                        Label("Pagar", systemImage: "creditcard")
                    }
                ScannerView()
                    .tabItem {
                        Label("Escáner", systemImage: "qrcode")
                    }
                GeminiView()
                    .tabItem {
                        Label("Gemini", systemImage: "star")
                    }
                PerfilView()
                    .tabItem {
                        Label("Perfil", systemImage: "person.crop.circle")
                    }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Logout") {
                        session.logout()
                    }
                    .foregroundColor(Brand.Primary.red)
                }
            }
            .toolbarBackground(.black, for: .tabBar)
            .toolbarBackground(.visible, for: .tabBar)
            .accentColor(Brand.Primary.red)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(SessionManager())
}
