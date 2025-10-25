//
//  PerfilView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import SwiftUI

struct PerfilView: View {
    @EnvironmentObject var session: SessionManager
    @State private var showLogoutAlert = false
    @State private var showEditProfile = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header Section
                    VStack(spacing: 20) {
                        // Profile Image
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(hex: "#5B6670").opacity(0.3),
                                            Color(hex: "#EB0029").opacity(0.8)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 120, height: 120)
                            
                            Image(systemName: "person.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.white)
                        }
                        
                        // User Info
                        VStack(spacing: 8) {
                            Text(session.currentUser?.name ?? "Usuario")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                            
                            Text(session.currentUser?.email ?? "usuario@banorte.com")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        // Edit Profile Button
                        Button(action: {
                            showEditProfile = true
                        }) {
                            Text("Editar Perfil")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(Color(hex: "#EB0029"))
                                .padding(.horizontal, 20)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(Color(hex: "#EB0029"), lineWidth: 1)
                                )
                        }
                    }
                    .padding(.vertical, 30)
                    .padding(.horizontal, 20)
                    
                    // Menu Options
                    VStack(spacing: 0) {
                        ProfileMenuRow(
                            icon: "person.circle",
                            title: "Información Personal",
                            subtitle: "Actualiza tus datos personales"
                        ) {
                            showEditProfile = true
                        }
                        
                        Divider()
                            .padding(.leading, 60)
                        
                        ProfileMenuRow(
                            icon: "creditcard",
                            title: "Tarjetas",
                            subtitle: "Gestiona tus tarjetas"
                        ) {
                            // Navigate to cards management
                        }
                        
                        Divider()
                            .padding(.leading, 60)
                        
                        ProfileMenuRow(
                            icon: "bell",
                            title: "Notificaciones",
                            subtitle: "Configura tus notificaciones"
                        ) {
                            // Navigate to notifications settings
                        }
                        
                        Divider()
                            .padding(.leading, 60)
                        
                        ProfileMenuRow(
                            icon: "lock",
                            title: "Seguridad",
                            subtitle: "Cambiar contraseña y PIN"
                        ) {
                            // Navigate to security settings
                        }
                        
                        Divider()
                            .padding(.leading, 60)
                        
                        ProfileMenuRow(
                            icon: "questionmark.circle",
                            title: "Ayuda y Soporte",
                            subtitle: "Centro de ayuda"
                        ) {
                            // Navigate to help center
                        }
                        
                        Divider()
                            .padding(.leading, 60)
                        
                        ProfileMenuRow(
                            icon: "info.circle",
                            title: "Acerca de",
                            subtitle: "Versión 1.0.0"
                        ) {
                            // Show app info
                        }
                    }
                    .background(Color(.systemBackground))
                    .cornerRadius(15)
                    .padding(.horizontal, 20)
                    
                    // Logout Button
                    Button(action: {
                        showLogoutAlert = true
                    }) {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .font(.system(size: 18))
                            Text("Cerrar Sesión")
                                .font(.headline)
                                .fontWeight(.medium)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#EB0029"),
                                    Color(hex: "#C70039")
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                        .shadow(color: Color(hex: "#EB0029").opacity(0.3), radius: 5, x: 0, y: 2)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("Perfil")
            .navigationBarTitleDisplayMode(.large)
        }
        .alert("Cerrar Sesión", isPresented: $showLogoutAlert) {
            Button("Cancelar", role: .cancel) { }
            Button("Cerrar Sesión", role: .destructive) {
                session.logout()
            }
        } message: {
            Text("¿Estás seguro de que quieres cerrar sesión?")
        }
        .sheet(isPresented: $showEditProfile) {
            EditProfileView()
                .environmentObject(session)
        }
    }
}

struct ProfileMenuRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(Color(hex: "#EB0029"))
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 15)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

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
                                        Color(hex: "#5B6670").opacity(0.3),
                                        Color(hex: "#EB0029").opacity(0.8)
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
                    .font(.subheadline)
                    .foregroundColor(Color(hex: "#EB0029"))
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
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#EB0029"),
                                    Color(hex: "#C70039")
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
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
        let updatedUser = User(email: email, name: name)
        session.currentUser = updatedUser
        
        alertMessage = "Perfil actualizado exitosamente"
        showAlert = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            dismiss()
        }
    }
}

#Preview {
    PerfilView()
        .environmentObject(SessionManager())
}
