//
//  ReceiptEditView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import SwiftUI

struct ReceiptEditView: View {
    let originalReceipt: Receipt
    let onSave: (Receipt) -> Void
    @Environment(\.dismiss) var dismiss
    
    // Estados para los campos editables
    @State private var selectedType: ReceiptType
    @State private var totalAmount: String
    @State private var dueDate: Date
    @State private var cutoffDate: Date
    @State private var consumptionAmount: String
    @State private var consumptionUnit: String
    @State private var serviceNumber: String
    @State private var company: String
    
    init(receipt: Receipt, onSave: @escaping (Receipt) -> Void) {
        self.originalReceipt = receipt
        self.onSave = onSave
        
        // Inicializar estados con los valores del recibo
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yy"
        formatter.locale = Locale(identifier: "es_MX")
        
        _selectedType = State(initialValue: receipt.type)
        _totalAmount = State(initialValue: receipt.totalAmount)
        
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
        
        _consumptionAmount = State(initialValue: receipt.consumptionAmount ?? "")
        _consumptionUnit = State(initialValue: receipt.consumptionUnit ?? "")
        _serviceNumber = State(initialValue: receipt.serviceNumber ?? "")
        _company = State(initialValue: receipt.company ?? "")
    }
    
    var body: some View {
        NavigationView {
            Form {
                // Tipo de recibo
                Section(header: Text("Tipo de Recibo")) {
                    Picker("Tipo", selection: $selectedType) {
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
                        TextField("0.00", text: $totalAmount)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                }
                
                // Fechas
                Section(header: Text("Fechas")) {
                    DatePicker("Límite de Pago", selection: $dueDate, displayedComponents: .date)
                    DatePicker("Fecha de Corte", selection: $cutoffDate, displayedComponents: .date)
                }
                
                // Consumo
                Section(header: Text("Consumo")) {
                    HStack {
                        Text("Cantidad de Consumo")
                        Spacer()
                        TextField("0", text: $consumptionAmount)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                    
                    HStack {
                        Text("Unidad de Consumo")
                        Spacer()
                        TextField("kWh", text: $consumptionUnit)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                }
                
                // Servicio
                Section(header: Text("Servicio")) {
                    HStack {
                        Text("Compañía")
                        Spacer()
                        TextField("CFE", text: $company)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 150)
                    }
                    
                    HStack {
                        Text("Número de Servicio")
                        Spacer()
                        TextField("123456789", text: $serviceNumber)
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
                        saveChanges()
                    }
                    .foregroundColor(Brand.Primary.red)
                    .bold()
                }
            }
        }
    }
    
    private func saveChanges() {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yy"
        formatter.locale = Locale(identifier: "es_MX")
        
        // Si el tipo cambió, reducir la confianza
        let confidence = selectedType == originalReceipt.type ? originalReceipt.confidence : 0.5
        
        let updatedReceipt = Receipt(
            type: selectedType,
            confidence: confidence,
            totalAmount: totalAmount,
            dueDate: formatter.string(from: dueDate),
            cutoffDate: formatter.string(from: cutoffDate),
            consumptionAmount: consumptionAmount.isEmpty ? nil : consumptionAmount,
            consumptionUnit: consumptionUnit.isEmpty ? nil : consumptionUnit,
            serviceNumber: serviceNumber.isEmpty ? nil : serviceNumber,
            company: company.isEmpty ? nil : company,
            rawText: originalReceipt.rawText
        )
        
        onSave(updatedReceipt)
        dismiss()
    }
}

#Preview {
    ReceiptEditView(
        receipt: Receipt(
            type: .electricity,
            confidence: 0.95,
            totalAmount: "353",
            dueDate: "16 JUN 20",
            cutoffDate: "17 JUN 20",
            consumptionAmount: "293",
            consumptionUnit: "kWh",
            serviceNumber: "123456789100",
            company: "CFE"
        ),
        onSave: { receipt in
            print("Recibo actualizado: \(receipt)")
        }
    )
}

