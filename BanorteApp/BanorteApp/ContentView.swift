//
//  ContentView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 24/10/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            TabView{
                PagarView()
                    .tabItem {
                        Label("Pagar", systemImage: "creditcard")
                    }
                ScannerView()
                    .tabItem {
                        Label("Scanner", systemImage: "qrcode")
                    }
                GeminiView()
                    .tabItem {
                        Label("Gemini", systemImage: "arrow.2.circlepath.circle")
                    }
                PerfilView()
                    .tabItem {
                        Label("Perfil", systemImage: "person.crop.circle")
                    }
            }
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
