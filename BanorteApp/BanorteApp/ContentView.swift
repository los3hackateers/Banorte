//
//  ContentView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 24/10/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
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
    }
}

#Preview {
    ContentView()
}
