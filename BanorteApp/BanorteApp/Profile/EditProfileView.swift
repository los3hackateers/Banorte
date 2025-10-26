//
//  EditProfileView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import SwiftUI

struct EditProfileView: View {
    @EnvironmentObject var session: SessionManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var email = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Profile Image Section
                VStack(spacing: 15) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Brand.Primary.gray.opacity(0.3),
                                        Brand.Primary.red.opacity(0.8)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: "person.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                    }
                    
                    Button("Cambiar Foto") {
                        // Handle photo change
                    }
                    .font(.brandCaption())
                    .foregroundColor(Brand.Primary.red)
                }
                .padding(.top, 20)
                
                // Form Fields
                VStack(spacing: 15) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Nombre Completo")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                        
                        TextField("Ingresa tu nombre", text: $name)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Correo Electrónico")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                        
                        TextField("Ingresa tu email", text: $email)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                    }
                }
                .padding(.horizontal, 20)
                
                Spacer()
                
                // Save Button
                Button(action: {
                    saveProfile()
                }) {
                    Text("Guardar Cambios")
                        .font(.brandButton())
                        .foregroundColor(Brand.Primary.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(Brand.Primary.red)
                        .cornerRadius(12)
                        .shadow(color: Brand.Primary.red.opacity(0.3), radius: 5, x: 0, y: 2)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            .navigationTitle("Editar Perfil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            name = session.currentUser?.name ?? ""
            email = session.currentUser?.email ?? ""
        }
        .alert("Perfil", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func saveProfile() {
        guard !name.isEmpty && !email.isEmpty else {
            alertMessage = "Por favor completa todos los campos"
            showAlert = true
            return
        }
        
        guard email.contains("@") && email.contains(".") else {
            alertMessage = "Por favor ingresa un email válido"
            showAlert = true
            return
        }
        
        // Update user info (in a real app, this would make an API call)
        let updatedUser = User(
            userId: session.currentUser?.userId ?? 0,
            email: email,
            name: name,
            ciudadResidencia: session.currentUser?.ciudadResidencia ?? "",
            saldoCuenta: session.currentUser?.saldoCuenta ?? 0.0,
            numCuenta: session.currentUser?.numCuenta ?? 0
        )
        session.currentUser = updatedUser
        
        alertMessage = "Perfil actualizado exitosamente"
        showAlert = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            dismiss()
        }
    }
}

