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
                    
                    // Tipo de recibo detectado
                    HStack(spacing: 12) {
                        Image(systemName: receipt.type.icon)
                            .font(.system(size: 32, weight: .semibold))
                            .foregroundColor(getTypeColor(receipt.type))
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Tipo de Recibo")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Text(receipt.type.rawValue)
                                .font(.title3)
                                .fontWeight(.bold)
                            
                            // Indicador de confianza
                            HStack(spacing: 6) {
                                Text("Precisión:")
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                                ForEach(0..<5) { index in
                                    Image(systemName: Double(index) < receipt.confidence * 5 ? "star.fill" : "star")
                                        .font(.system(size: 10))
                                        .foregroundColor(.yellow)
                                }
                                Text("\(Int(receipt.confidence * 100))%")
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                        }
                        
                        Spacer()
                    }
                    .padding()
                    .background(Color(UIColor.secondarySystemGroupedBackground))
                    .cornerRadius(12)
                    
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
                        .font(.brandButton())
                        .foregroundColor(Brand.Primary.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Brand.Primary.gray)
                        .cornerRadius(12)
                        .shadow(color: Brand.Primary.gray.opacity(0.3), radius: 5, x: 0, y: 2)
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
                        .font(.brandButton())
                        .foregroundColor(Brand.Primary.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Brand.Accent.warning)
                        .cornerRadius(12)
                        .shadow(color: Brand.Accent.warning.opacity(0.3), radius: 5, x: 0, y: 2)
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
                        .font(.brandButton())
                        .foregroundColor(Brand.Primary.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Brand.Primary.red)
                        .cornerRadius(12)
                        .shadow(color: Brand.Primary.red.opacity(0.3), radius: 5, x: 0, y: 2)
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
    
    // Helper para obtener el color según el tipo de recibo
    private func getTypeColor(_ type: ReceiptType) -> Color {
        switch type {
        case .electricity:
            return .yellow
        case .water:
            return .blue
        case .gas:
            return .orange
        case .internet, .phone:
            return .purple
        case .unknown:
            return .gray
        }
    }
}

struct SectionHeader: View {
    let title: String
    
    var body: some View {
        Text(title)
            .font(.brandHeader())
            .foregroundColor(Brand.Primary.red)
            .padding(.top, 8)
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.brandBody())
                .foregroundColor(Brand.Primary.gray)
            Spacer()
            Text(value)
                .font(.brandBody())
                .bold()
        }
    }
}

#Preview {
    @Previewable @State var receipt = Receipt(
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

