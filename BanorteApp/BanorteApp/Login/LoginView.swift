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
    @State private var showRegister = false
    
    var body: some View {
        ZStack {
            
            LinearGradient(
                colors: [
                    Brand.Primary.gray.opacity(0.2),
                    Brand.Primary.red.opacity(1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Spacer()
                
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 220, height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                
                Spacer()
                
                Text("Log into\nyour account")
                    .font(.brandTitle())
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.bottom, 10)
                    .foregroundColor(Brand.Primary.white)
                
                TextField("Email", text: $email)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .padding(.horizontal, 40)
                    .frame(maxWidth: 400)
                
                SecureField("Password", text: $password)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal, 40)
                    .frame(maxWidth: 400)
                
                Button(action: {
                    login()
                }) {
                    HStack {
                        if session.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .black))
                        }
                        Text(session.isLoading ? "Iniciando sesión..." : "Continue")
                            .font(.brandButton())
                            .foregroundColor(.black)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        (email.isEmpty || password.isEmpty || session.isLoading)
                        ? Brand.Primary.gray
                        : Brand.Primary.white
                    )
                    .cornerRadius(12)
                    .shadow(radius: 3)
                    .padding(.horizontal, 40)
                    .padding(.top, 10)
                }
                .disabled(email.isEmpty || password.isEmpty || session.isLoading)
                
                // Error message
                if let errorMessage = session.errorMessage {
                    Text(errorMessage)
                        .font(.brandCaption())
                        .foregroundColor(.white)
                        .padding(.horizontal, 40)
                        .multilineTextAlignment(.center)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Text("Don't have an account?")
                        .font(.brandCaption())
                        .foregroundColor(Brand.Primary.white.opacity(0.9))
                    Button("Register here") {
                        showRegister = true
                    }
                    .font(.brandCaption())
                    .bold()
                    .foregroundColor(Brand.Primary.white)
                }
                .padding(.bottom, 20)
            }
            .padding()
        }
        .alert("Invalid credentials", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        }
        .fullScreenCover(isPresented: $showRegister) {
            RegisterView()
                .environmentObject(session)
        }
    }
    
    private func login() {
        print("-> Attempt login with email: \(email)")
        session.login(email: email, password: password)
    }
}

#Preview {
    LoginView()
}

