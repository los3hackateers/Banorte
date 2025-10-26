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
    
    // Estados temporales para los campos de fecha
    @State private var dueDate: Date
    @State private var cutoffDate: Date
    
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
                        onSave()
                        dismiss()
                    }
                    .foregroundColor(Brand.Primary.red)
                    .bold()
                }
            }
        }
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

