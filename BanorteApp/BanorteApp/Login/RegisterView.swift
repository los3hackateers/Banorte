//
//  RegisterView.swift
//  BanorteApp
//
//  Created by Angel Orlando Anguiano Peña on 25/10/25.
//

import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var session: SessionManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var name = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    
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
                HStack {
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.brandMenu())
                    .foregroundColor(Brand.Primary.white)
                    .padding(.leading, 20)
                    
                    Spacer()
                }
                .padding(.top, 10)
                
                Spacer()
                
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 180, height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                
                Spacer()
                
                Text("Create your\naccount")
                    .font(.brandSubtitle())
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.bottom, 10)
                    .foregroundColor(Brand.Primary.white)
                
                TextField("Full Name", text: $name)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal, 40)
                    .frame(maxWidth: 400)
                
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
                
                SecureField("Confirm Password", text: $confirmPassword)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal, 40)
                    .frame(maxWidth: 400)
                
                Button(action: {
                    register()
                }) {
                    Text("Create Account")
                        .font(.brandButton())
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            (email.isEmpty || password.isEmpty || name.isEmpty || confirmPassword.isEmpty)
                            ? Brand.Primary.gray
                            : Brand.Primary.white
                        )
                        .cornerRadius(12)
                        .shadow(radius: 3)
                        .padding(.horizontal, 40)
                        .padding(.top, 10)
                }
                .disabled(email.isEmpty || password.isEmpty || name.isEmpty || confirmPassword.isEmpty)
                
                Spacer()
            }
            .padding()
        }
        .alert("Registration", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func register() {
        // Validate passwords match
        guard password == confirmPassword else {
            alertMessage = "Passwords do not match"
            showAlert = true
            return
        }
        
        // Validate email format
        guard email.contains("@") && email.contains(".") else {
            alertMessage = "Please enter a valid email address"
            showAlert = true
            return
        }
        
        // Validate password length
        guard password.count >= 6 else {
            alertMessage = "Password must be at least 6 characters long"
            showAlert = true
            return
        }
        
        // For testing purposes, simulate successful registration
        print("Registration attempt:")
        print("Name: \(name)")
        print("Email: \(email)")
        
        // Simulate successful registration
        alertMessage = "Account created successfully! You can now log in."
        showAlert = true
        
        // Clear form after successful registration
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            dismiss()
        }
    }
}

#Preview {
    RegisterView()
        .environmentObject(SessionManager())
}
