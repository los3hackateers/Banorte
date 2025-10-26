//
//  ReceiptEditView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import SwiftUI
import SwiftData

struct ReceiptEditView: View {
    @Bindable var receipt: Receipt
    let onSave: () -> Void
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var session: SessionManager
    
    // Estados temporales para los campos de fecha
    @State private var dueDate: Date
    @State private var cutoffDate: Date
    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    init(receipt: Receipt, onSave: @escaping () -> Void) {
        self.receipt = receipt
        self.onSave = onSave
        
        // Inicializar fechas desde strings
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yy"
        formatter.locale = Locale(identifier: "es_MX")
        
        if let dueDateStr = receipt.dueDate,
           let parsedDate = formatter.date(from: dueDateStr) {
            _dueDate = State(initialValue: parsedDate)
        } else {
            _dueDate = State(initialValue: Date())
        }
        
        if let cutoffDateStr = receipt.cutoffDate,
           let parsedDate = formatter.date(from: cutoffDateStr) {
            _cutoffDate = State(initialValue: parsedDate)
        } else {
            _cutoffDate = State(initialValue: Date())
        }
    }
    
    var body: some View {
        NavigationView {
            Form {
                // Tipo de recibo
                Section(header: Text("Tipo de Recibo")) {
                    Picker("Tipo", selection: $receipt.type) {
                        ForEach(ReceiptType.allCases, id: \.self) { type in
                            HStack {
                                Image(systemName: type.icon)
                                Text(type.rawValue)
                            }
                            .tag(type)
                        }
                    }
                }
                
                // Pago
                Section(header: Text("Pago")) {
                    HStack {
                        Text("Total a Pagar")
                        Spacer()
                        Text("$")
                        TextField("0.00", text: $receipt.totalAmount)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                }
                
                // Fechas
                Section(header: Text("Fechas")) {
                    DatePicker("Límite de Pago", selection: $dueDate, displayedComponents: .date)
                        .onChange(of: dueDate) { _, newValue in
                            let formatter = DateFormatter()
                            formatter.dateFormat = "dd MMM yy"
                            formatter.locale = Locale(identifier: "es_MX")
                            receipt.dueDate = formatter.string(from: newValue)
                        }
                    
                    DatePicker("Fecha de Corte", selection: $cutoffDate, displayedComponents: .date)
                        .onChange(of: cutoffDate) { _, newValue in
                            let formatter = DateFormatter()
                            formatter.dateFormat = "dd MMM yy"
                            formatter.locale = Locale(identifier: "es_MX")
                            receipt.cutoffDate = formatter.string(from: newValue)
                        }
                }
                
                // Consumo
                Section(header: Text("Consumo")) {
                    HStack {
                        Text("Cantidad de Consumo")
                        Spacer()
                        TextField("0", text: Binding(
                            get: { receipt.consumptionAmount ?? "" },
                            set: { receipt.consumptionAmount = $0.isEmpty ? nil : $0 }
                        ))
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                    
                    HStack {
                        Text("Unidad de Consumo")
                        Spacer()
                        TextField("kWh", text: Binding(
                            get: { receipt.consumptionUnit ?? "" },
                            set: { receipt.consumptionUnit = $0.isEmpty ? nil : $0 }
                        ))
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                }
                
                // Servicio
                Section(header: Text("Servicio")) {
                    HStack {
                        Text("Compañía")
                        Spacer()
                        TextField("CFE", text: Binding(
                            get: { receipt.company ?? "" },
                            set: { receipt.company = $0.isEmpty ? nil : $0 }
                        ))
                            .multilineTextAlignment(.trailing)
                            .frame(width: 150)
                    }
                    
                    HStack {
                        Text("Número de Servicio")
                        Spacer()
                        TextField("123456789", text: Binding(
                            get: { receipt.serviceNumber ?? "" },
                            set: { receipt.serviceNumber = $0.isEmpty ? nil : $0 }
                        ))
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 150)
                    }
                }
            }
            .navigationTitle("Editar Recibo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                    .foregroundColor(Brand.Primary.gray)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        saveReceipt()
                    }
                    .foregroundColor(Brand.Primary.red)
                    .bold()
                    .disabled(isLoading || !isFormValid)
                }
            }
            .overlay {
                if isLoading {
                    ZStack {
                        Color.black.opacity(0.3)
                            .ignoresSafeArea()
                        ProgressView("Guardando...")
                            .padding()
                            .background(Color(UIColor.systemBackground))
                            .cornerRadius(10)
                    }
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private var isFormValid: Bool {
        // Validar que todos los campos estén llenos
        guard !receipt.totalAmount.isEmpty,
              let dueDate = receipt.dueDate, !dueDate.isEmpty,
              let cutoffDate = receipt.cutoffDate, !cutoffDate.isEmpty,
              let consumptionAmount = receipt.consumptionAmount, !consumptionAmount.isEmpty,
              let consumptionUnit = receipt.consumptionUnit, !consumptionUnit.isEmpty,
              let company = receipt.company, !company.isEmpty,
              let serviceNumber = receipt.serviceNumber, !serviceNumber.isEmpty else {
            return false
        }
        return true
    }
    
    private func saveReceipt() {
        guard isFormValid else {
            errorMessage = "Por favor completa todos los campos"
            showError = true
            return
        }
        
        guard let userId = session.currentUser?.userId else {
            errorMessage = "No se encontró el usuario"
            showError = true
            return
        }
        
        // Si ya existe en la BD (tiene consumoId), hacer UPDATE
        if let consumoId = receipt.consumoId {
            Task {
                await updateReceipt(consumoId: consumoId, userId: userId)
            }
        } else {
            // Si es nuevo, hacer INSERT
            Task {
                await createReceipt(userId: userId)
            }
        }
    }
    
    @MainActor
    private func createReceipt(userId: Int) async {
        isLoading = true
        
        // Convertir formato de fecha de "dd MMM yy" a "YYYY-MM-DD"
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yy"
        formatter.locale = Locale(identifier: "es_MX")
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "yyyy-MM-dd"
        
        guard let dueDateObj = formatter.date(from: receipt.dueDate ?? ""),
              let cutoffDateObj = formatter.date(from: receipt.cutoffDate ?? "") else {
            errorMessage = "Error en el formato de fechas"
            showError = true
            isLoading = false
            return
        }
        
        // Mapeo correcto: fecha_inicio = limite de pago, fecha_fin = fecha de corte
        let fechaInicio = outputFormatter.string(from: dueDateObj)    // Límite de pago
        let fechaFin = outputFormatter.string(from: cutoffDateObj)     // Fecha de corte
        
        // 🔍 DEBUG
        print("🔍 DEBUG - Fecha Corte original: \(receipt.cutoffDate ?? "nil") -> \(outputFormatter.string(from: cutoffDateObj))")
        print("🔍 DEBUG - Fecha Límite original: \(receipt.dueDate ?? "nil") -> \(outputFormatter.string(from: dueDateObj))")
        print("🔍 DEBUG - fecha_inicio (limite de pago): \(fechaInicio)")
        print("🔍 DEBUG - fecha_fin (fecha de corte): \(fechaFin)")
        print("🔍 DEBUG - Status: \(receipt.status)")
        print("🔍 DEBUG - Total Amount: \(receipt.totalAmount)")
        print("🔍 DEBUG - Consumption Amount: \(receipt.consumptionAmount ?? "nil")")
        print("🔍 DEBUG - Unit: \(receipt.consumptionUnit ?? "nil")")
        print("🔍 DEBUG - Company: \(receipt.company ?? "nil")")
        print("🔍 DEBUG - Service Number: \(receipt.serviceNumber ?? "nil")")
        print("🔍 DEBUG - Usuario ID: \(userId)")
        
        // Función helper para limpiar números con comas
        func cleanNumberString(_ str: String) -> String {
            return str.replacingOccurrences(of: ",", with: "")
        }
        
        let requestBody = ReceiptCreateRequest(
            fecha_inicio: fechaInicio,
            fecha_fin: fechaFin,
            monto_recibo: Double(cleanNumberString(receipt.totalAmount)) ?? 0.0,
            cantidad_consumo: Double(cleanNumberString(receipt.consumptionAmount ?? "0")) ?? 0.0,
            unidad_consumo: receipt.consumptionUnit ?? "",
            proveedor: receipt.company ?? "",
            usuario_id: userId,
            numero_servicio: receipt.serviceNumber ?? "",
            status: receipt.status
        )
        
        do {
            let response = try await APIService.shared.createReceipt(receipt: requestBody)
            receipt.consumoId = response.consumo_id
            onSave()
            dismiss()
        } catch {
            errorMessage = "Error al guardar el recibo: \(error.localizedDescription)"
            showError = true
        }
        
        isLoading = false
    }
    
    @MainActor
    private func updateReceipt(consumoId: Int, userId: Int) async {
        isLoading = true
        
        // Convertir formato de fecha
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yy"
        formatter.locale = Locale(identifier: "es_MX")
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "yyyy-MM-dd"
        
        guard let dueDateObj = formatter.date(from: receipt.dueDate ?? ""),
              let cutoffDateObj = formatter.date(from: receipt.cutoffDate ?? "") else {
            errorMessage = "Error en el formato de fechas"
            showError = true
            isLoading = false
            return
        }
        
        // Mapeo correcto: fecha_inicio = limite de pago, fecha_fin = fecha de corte
        let fechaInicio = outputFormatter.string(from: dueDateObj)    // Límite de pago
        let fechaFin = outputFormatter.string(from: cutoffDateObj)     // Fecha de corte
        
        // Función helper para limpiar números con comas
        func cleanNumberString(_ str: String) -> String {
            return str.replacingOccurrences(of: ",", with: "")
        }
        
        let requestBody = ReceiptUpdateRequest(
            fecha_inicio: fechaInicio,
            fecha_fin: fechaFin,
            monto_recibo: Double(cleanNumberString(receipt.totalAmount)) ?? 0.0,
            cantidad_consumo: Double(cleanNumberString(receipt.consumptionAmount ?? "0")) ?? 0.0,
            unidad_consumo: receipt.consumptionUnit ?? "",
            proveedor: receipt.company ?? "",
            numero_servicio: receipt.serviceNumber ?? "",
            status: receipt.status
        )
        
        do {
            try await APIService.shared.updateReceipt(consumoId: consumoId, usuarioId: userId, receipt: requestBody)
            onSave()
            dismiss()
        } catch {
            errorMessage = "Error al actualizar el recibo: \(error.localizedDescription)"
            showError = true
        }
        
        isLoading = false
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Receipt.self, configurations: config)
    let receipt = Receipt(
        type: .electricity,
        confidence: 0.95,
        totalAmount: "353",
        dueDate: "16 JUN 20",
        cutoffDate: "17 JUN 20",
        consumptionAmount: "293",
        consumptionUnit: "kWh",
        serviceNumber: "123456789100",
        company: "CFE"
    )
    
    return ReceiptEditView(receipt: receipt) {
        print("Recibo actualizado")
    }
    .modelContainer(container)
}

