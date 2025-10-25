//
//  ReceiptDetailView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import SwiftUI

struct ReceiptDetailView: View {
    @Binding var receipt: Receipt
    let onSave: () -> Void
    let onRescan: () -> Void
    @Environment(\.dismiss) var dismiss
    @State private var showEditView = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Recibo Escaneado")
                        .font(.title2)
                        .bold()
                    
                    Divider()
                    
                    // Información Financiera
                    SectionHeader(title: "Pago")
                    InfoRow(label: "Total a Pagar", value: "$\(receipt.totalAmount)")
                    
                    // Fechas
                    if receipt.dueDate != nil || receipt.cutoffDate != nil {
                        SectionHeader(title: "Fechas")
                        if let dueDate = receipt.dueDate {
                            InfoRow(label: "Límite de Pago", value: dueDate)
                        }
                        if let cutoffDate = receipt.cutoffDate {
                            InfoRow(label: "Fecha de Corte", value: cutoffDate)
                        }
                    }
                    
                    // Consumo
                    if receipt.consumptionAmount != nil || receipt.consumptionUnit != nil {
                        SectionHeader(title: "Consumo")
                        if let amount = receipt.consumptionAmount, let unit = receipt.consumptionUnit {
                            InfoRow(label: "Cantidad Consumida", value: "\(amount) \(unit)")
                        } else if let amount = receipt.consumptionAmount {
                            InfoRow(label: "Cantidad Consumida", value: amount)
                        }
                    }
                    
                    // Servicio
                    if receipt.company != nil || receipt.serviceNumber != nil {
                        SectionHeader(title: "Servicio")
                        if let company = receipt.company {
                            InfoRow(label: "Compañía", value: company)
                        }
                        if let serviceNumber = receipt.serviceNumber {
                            InfoRow(label: "Número de Servicio", value: serviceNumber)
                        }
                    }
                    
                    Spacer()
                    
                    // Botón "Editar Manualmente"
                    Button(action: {
                        showEditView = true
                    }) {
                        HStack {
                            Image(systemName: "pencil.circle.fill")
                            Text("Editar Manualmente")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.purple)
                        .cornerRadius(12)
                    }
                    
                    // Botón "Volver a Escanear"
                    Button(action: {
                        onRescan()
                        dismiss()
                    }) {
                        HStack {
                            Image(systemName: "arrow.clockwise.circle.fill")
                            Text("Volver a Escanear")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.orange)
                        .cornerRadius(12)
                    }
                    
                    // Botón "Guardar"
                    Button(action: {
                        onSave()
                        dismiss()
                    }) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("Guardar")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .cornerRadius(12)
                    }
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showEditView) {
                ReceiptEditView(receipt: receipt) { updatedReceipt in
                    receipt = updatedReceipt
                }
            }
        }
    }
}

struct SectionHeader: View {
    let title: String
    
    var body: some View {
        Text(title)
            .font(.headline)
            .foregroundColor(.blue)
            .padding(.top, 8)
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .bold()
        }
    }
}

#Preview {
    @Previewable @State var receipt = Receipt(
        totalAmount: "353",
        dueDate: "16 JUN 20",
        cutoffDate: "17 JUN 20",
        consumptionAmount: "293",
        consumptionUnit: "kWh",
        serviceNumber: "123456789100",
        company: "CFE"
    )
    
    return ReceiptDetailView(
        receipt: $receipt,
        onSave: {
            print("Guardando recibo...")
        },
        onRescan: {
            print("Volviendo a escanear...")
        }
    )
}

