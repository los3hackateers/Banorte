//
//  LoginView.swift
//  BanorteApp
//
//  Created by Angel Orlando Anguiano Peña on 25/10/25.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var session: SessionManager
    
    @State private var email = ""
    @State private var password = ""
    @State private var showAlert = false
    
    var body: some View {
        ZStack {
            // Background
            Brand.Primary.red
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    Spacer()
                        .frame(height: 40)
                    
                    // Logo Card
                    VStack(spacing: 10) {
                        Image("Logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 220, height: 120)
                    }
                    .padding(30)
                    .frame(maxWidth: .infinity)
                    .background(Brand.Primary.white)
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                    .padding(.horizontal, 40)
                    
                    // Login Card
                    VStack(spacing: 25) {
                        Text("Bienvenido")
                            .font(.brandTitle())
                            .foregroundColor(Brand.Primary.red)
                            .padding(.top, 30)
                        
                        Text("Inicia sesión en tu cuenta")
                            .font(.brandBody())
                            .foregroundColor(Brand.Primary.gray)
                            .padding(.bottom, 10)
                        
                        
                        VStack(spacing: 15) {
                            TextField("Correo", text: $email)
                                .textFieldStyle(.roundedBorder)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                                .font(.brandTextField())
                            
                            SecureField("Contraseña", text: $password)
                                .textFieldStyle(.roundedBorder)
                                .font(.brandTextField())
                        }
                        .padding(.horizontal, 30)
                        
                        Button(action: {
                            login()
                        }) {
                            Text("Continuar")
                                .font(.brandButton())
                                .foregroundColor(Brand.Primary.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(
                                    (email.isEmpty || password.isEmpty)
                                    ? Color(hex: "#CFD2D3")
                                    : Brand.Primary.red
                                )
                                .cornerRadius(12)
                        }
                        .disabled(email.isEmpty || password.isEmpty)
                        .padding(.horizontal, 30)
                        .padding(.bottom, 20)
                    }
                    .frame(maxWidth: .infinity)
                    .background(Brand.Primary.white)
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                    .padding(.horizontal, 40)
                    
                    // Additional spacing at bottom
                    Spacer()
                        .frame(height: 20)
                }
                .padding(.bottom, 40)
            }
        }
        .alert("Credenciales Inválidas", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Por favor verifica tus credenciales e intenta nuevamente.")
        }
    }
    
    private func login() {
        // TODO: Connect to backend/database to authenticate users
        // This is a placeholder for frontend-only development
        
        print("-> Attempt login with email: \(email)")
        
        // Simple test login - accept any non-empty email and password
        // Replace this with actual API call when backend is ready
        if !email.isEmpty && !password.isEmpty {
            session.login(email: email, password: password)
        } else {
            showAlert = true
        }
    }
}

#Preview {
    LoginView()
}

