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
                VStack(spacing: 24) {
                    // Header Section con foto, nombre, correo a la izquierda y botón editar a la derecha
                    HStack(alignment: .top, spacing: 16) {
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
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: "person.fill")
                                .font(.system(size: 35))
                                .foregroundColor(.white)
                        }
                        
                        // User Info (izquierda)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(session.currentUser?.name ?? "Usuario")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(Color(UIColor.label))
                            
                            Text(session.currentUser?.email ?? "usuario@banorte.com")
                                .font(.brandBody())
                                .foregroundColor(Brand.Primary.gray)
                        }
                        .padding(.top, 12)
                        
                        Spacer()
                        
                        // Edit Button (derecha)
                        Button(action: {
                            showEditProfile = true
                        }) {
                            Image(systemName: "pencil.circle.fill")
                                .font(.system(size: 32))
                                .foregroundColor(Brand.Primary.red)
                        }
                        .padding(.top,10
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // Tarjeta roja con saldo
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tu Saldo")
                            .font(.brandBody())
                            .foregroundColor(Brand.Primary.white.opacity(0.9))
                        
                        Text(session.currentUser?.formattedBalance ?? "$0.00")
                            .font(.system(size: 38, weight: .bold, design: .rounded))
                            .foregroundColor(Brand.Primary.white)
                        
                        HStack {
                            Image(systemName: "creditcard.fill")
                                .font(.system(size: 12))
                            Text(session.currentUser?.maskedAccountNumber ?? "**** **** **** 0000")
                                .font(.system(size: 13, weight: .medium))
                        }
                        .foregroundColor(Brand.Primary.white.opacity(0.8))
                        .padding(.top, 4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(24)
                    .background(
                        LinearGradient(
                            colors: [
                                Brand.Primary.red,
                                Brand.Primary.red.opacity(0.85)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: Brand.Primary.red.opacity(0.3), radius: 10, x: 0, y: 5)
                    .padding(.horizontal, 20)
                    .onTapGesture {
                        session.refreshUserAccount()
                    }
                    
                    // Sección de Dashboards
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Resumen de Actividad")
                            .font(.brandHeader())
                            .foregroundColor(Color(UIColor.label))
                            .padding(.horizontal, 20)
                        
                        // Dashboard 1: Gastos del mes
                        DashboardCard(
                            title: "Gastos del Mes",
                            value: "$8,320.00",
                            icon: "chart.line.uptrend.xyaxis",
                            color: Brand.Accent.alert,
                            subtitle: "+12% vs mes anterior"
                        ) {
                            ExpensesDashboardView()
                                .environmentObject(session)
                        }
                        
                        // Dashboard 2: Recibos escaneados
                        DashboardCard(
                            title: "Recibos Escaneados",
                            value: "15",
                            icon: "doc.text.fill",
                            color: Brand.Accent.positive,
                            subtitle: "3 pendientes de pago"
                        ) {
                            ReceiptsDashboardView()
                                .environmentObject(session)
                        }
                        
                        // Dashboard 3: Ahorro estimado
                        DashboardCard(
                            title: "Ahorro este Mes",
                            value: "$4,130.50",
                            icon: "dollarsign.circle.fill",
                            color: .blue,
                            subtitle: "33% de tus ingresos"
                        ) {
                            SavingsDashboardView()
                                .environmentObject(session)
                        }
                        
                        // Dashboard 4: Consumo promedio
                        HStack(spacing: 12) {
                            ConsumptionMiniCard(
                                title: "Electricidad",
                                value: "280 kWh",
                                icon: "bolt.fill",
                                color: Brand.Accent.warning
                            ) {
                                ConsumptionDashboardView(consumptionType: .electricity)
                                    .environmentObject(session)
                            }
                            
                            ConsumptionMiniCard(
                                title: "Agua",
                                value: "18 m³",
                                icon: "drop.fill",
                                color: .blue
                            ) {
                                ConsumptionDashboardView(consumptionType: .water)
                                    .environmentObject(session)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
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
                    .padding(.top, 20)
                    .padding(.bottom, 30)
                }
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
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
