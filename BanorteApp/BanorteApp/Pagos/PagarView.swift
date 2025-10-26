//
//  PagarView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 24/10/25.
//

import SwiftUI

struct PagarView: View {
    @State private var searchText = ""
    @State private var selectedCategory: ServiceCategory = .todos
    @State private var selectedService: Service?
    @State private var services: [Service] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    private var filteredServices: [Service] {
        var filteredList = services
        
        // Filter by category
        if selectedCategory != .todos {
            filteredList = filteredList.filter { $0.category == selectedCategory }
        }
        
        // Filter by search
        if !searchText.isEmpty {
            filteredList = filteredList.filter { 
                $0.name.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return filteredList.sorted { $0.name < $1.name }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(Brand.Primary.gray)
                        
                        TextField("Busca por nombre o tipo de servicio", text: $searchText)
                            .font(.brandTextField())
                        
                        if !searchText.isEmpty {
                            Button(action: { searchText = "" }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(Brand.Primary.gray)
                            }
                        }
                    }
                    .padding(12)
                    .background(Color(UIColor.systemGray6))
                    .cornerRadius(10)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                
                // Error message
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .font(.brandBody())
                        .foregroundColor(.red)
                        .padding()
                }
                
                // Categories ScrollView
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(ServiceCategory.allCases, id: \.self) { category in
                            CategoryButton(
                                title: category.rawValue,
                                isSelected: selectedCategory == category
                            ) {
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }
                .background(Color(UIColor.systemBackground))
                
                // Services List
                if isLoading {
                    Spacer()
                    ProgressView("Cargando servicios...")
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(filteredServices) { service in
                                ServiceRow(service: service) {
                                    selectedService = service
                                }
                                
                                if service != filteredServices.last {
                                    Divider()
                                        .padding(.leading, 60)
                                }
                            }
                        }
                        .background(Color(UIColor.systemBackground))
                    }
                }
            }
            .background(Color(UIColor.systemBackground))
            .navigationTitle("Pagar servicio")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                await loadServices()
            }
        }
        .sheet(item: $selectedService) { service in
            PaymentSheet(service: service)
        }
    }
    
    private func loadServices() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let serviceResponses = try await APIService.shared.getServices()
            services = serviceResponses.map { Service.fromAPIResponse($0) }
        } catch {
            errorMessage = "Error al cargar servicios"
            // Fallback to sample services
            services = Service.sampleServices
        }
        
        isLoading = false
    }
}

struct CategoryButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.brandBody())
                .foregroundColor(isSelected ? .white : Brand.Primary.gray)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Brand.Primary.red : Color(UIColor.systemGray6))
                .cornerRadius(20)
        }
    }
}

struct ServiceRow: View {
    let service: Service
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Service Icon
                ZStack {
                    Circle()
                        .fill(Color(hex: service.iconColor).opacity(0.15))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: service.icon)
                        .font(.system(size: 20))
                        .foregroundColor(Color(hex: service.iconColor))
                }
                
                // Service Name
                Text(service.name)
                    .font(.brandBody())
                    .foregroundColor(Color(UIColor.label))
                
                Spacer()
                
                // Chevron
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Brand.Primary.gray)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(Color(UIColor.systemBackground))
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct PaymentSheet: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var session: SessionManager
    @State private var serviceNumber = ""
    @State private var amount = ""
    @State private var showSuccessAlert = false
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    let service: Service
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Service Header
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color(hex: service.iconColor).opacity(0.15))
                            .frame(width: 60, height: 60)
                        
                        Image(systemName: service.icon)
                            .font(.system(size: 30))
                            .foregroundColor(Color(hex: service.iconColor))
                    }
                    
                    Text(service.name)
                        .font(.brandSubtitle())
                        .foregroundColor(Color(UIColor.label))
                }
                .padding(.top, 20)
                
                // Balance Card (similar to PerfilView)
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
                
                // Form Fields
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Número de Servicio")
                            .font(.brandHeader())
                            .foregroundColor(Color(UIColor.label))
                        
                        TextField("Ingresa el número de servicio", text: $serviceNumber)
                            .font(.brandTextField())
                            .padding(12)
                            .background(Color(UIColor.systemGray6))
                            .cornerRadius(10)
                            .keyboardType(.numberPad)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Cantidad a Pagar")
                            .font(.brandHeader())
                            .foregroundColor(Color(UIColor.label))
                        
                        TextField("$0.00", text: $amount)
                            .font(.brandTextField())
                            .padding(12)
                            .background(Color(UIColor.systemGray6))
                            .cornerRadius(10)
                            .keyboardType(.decimalPad)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // Error message
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .font(.brandCaption())
                        .foregroundColor(.red)
                        .padding(.horizontal, 20)
                }
                
                // Finalizar Button
                Button(action: {
                    processPayment()
                }) {
                    HStack {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        }
                        Text(isLoading ? "Procesando..." : "Finalizar")
                            .font(.brandButton())
                            .foregroundColor(Brand.Primary.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(Brand.Primary.red)
                    .cornerRadius(12)
                    .shadow(color: Brand.Primary.red.opacity(0.3), radius: 5, x: 0, y: 2)
                }
                .disabled(serviceNumber.isEmpty || amount.isEmpty || isLoading)
                .opacity(serviceNumber.isEmpty || amount.isEmpty || isLoading ? 0.5 : 1.0)
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 30)
            }
        }
        .background(Color(UIColor.systemGroupedBackground))
        .navigationTitle("Pagar")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancelar") {
                    dismiss()
                }
                .foregroundColor(Brand.Primary.red)
            }
        }
        .alert("¡Pago Realizado!", isPresented: $showSuccessAlert) {
            Button("OK") {
                dismiss()
            }
        } message: {
            Text("Tu pago ha sido procesado exitosamente.")
        }
    }
    
    private func processPayment() {
        // Limpiar comas del amount
        let cleanedAmount = amount.replacingOccurrences(of: ",", with: "")
        
        guard let amountInt = Int(cleanedAmount) else {
            errorMessage = "Cantidad inválida"
            return
        }
        
        guard let userId = session.currentUser?.userId else {
            errorMessage = "No se encontró el usuario"
            return
        }
        
        guard amountInt > 0 else {
            errorMessage = "La cantidad debe ser mayor a 0"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let response = try await APIService.shared.cobrarUsuario(usuarioId: userId, amount: amountInt)
                
                // Actualizar el saldo en SessionManager
                await MainActor.run {
                    if var user = session.currentUser {
                        user.saldoCuenta = response.nuevo_saldo
                        session.currentUser = user
                    }
                    showSuccessAlert = true
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Error al procesar el pago: fondos insuficientes o error del servidor"
                }
            }
            
            await MainActor.run {
                isLoading = false
            }
        }
    }
}

#Preview {
    PagarView()
}
