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
                                        Brand.Primary.gray.opacity(0.3),
                                        Brand.Primary.red.opacity(0.8)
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
                                .font(.brandMenu())
                                .foregroundColor(Brand.Primary.red)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(Brand.Primary.red, lineWidth: 1)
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
                                .font(.brandButton())
                        }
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

#Preview {
    PerfilView()
        .environmentObject(SessionManager())
}
