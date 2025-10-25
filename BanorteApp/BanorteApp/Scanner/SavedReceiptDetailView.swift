//
//  SavedReceiptDetailView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import SwiftUI

struct SavedReceiptDetailView: View {
    @State var receipt: Receipt
    @ObservedObject var receiptStore: ReceiptStore
    @State private var showEditView = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Detalle del Recibo")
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
                VStack(alignment: .leading, spacing: 8) {
                    Text("Pago")
                        .font(.brandHeader())
                        .foregroundColor(Brand.Primary.red)
                        .padding(.top, 8)
                    
                    HStack {
                        Text("Total a Pagar")
                            .font(.brandBody())
                            .foregroundColor(Brand.Primary.gray)
                        Spacer()
                        Text("$\(receipt.totalAmount)")
                            .font(.brandBody())
                            .bold()
                    }
                }
                
                // Fechas
                if receipt.dueDate != nil || receipt.cutoffDate != nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Fechas")
                            .font(.brandHeader())
                            .foregroundColor(Brand.Primary.red)
                            .padding(.top, 8)
                        
                        if let dueDate = receipt.dueDate {
                            HStack {
                                Text("Límite de Pago")
                                    .font(.brandBody())
                                    .foregroundColor(Brand.Primary.gray)
                                Spacer()
                                Text(dueDate)
                                    .font(.brandBody())
                                    .bold()
                            }
                        }
                        if let cutoffDate = receipt.cutoffDate {
                            HStack {
                                Text("Fecha de Corte")
                                    .font(.brandBody())
                                    .foregroundColor(Brand.Primary.gray)
                                Spacer()
                                Text(cutoffDate)
                                    .font(.brandBody())
                                    .bold()
                            }
                        }
                    }
                }
                
                // Consumo
                if receipt.consumptionAmount != nil || receipt.consumptionUnit != nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Consumo")
                            .font(.brandHeader())
                            .foregroundColor(Brand.Primary.red)
                            .padding(.top, 8)
                        
                        if let amount = receipt.consumptionAmount, let unit = receipt.consumptionUnit {
                            HStack {
                                Text("Cantidad Consumida")
                                    .font(.brandBody())
                                    .foregroundColor(Brand.Primary.gray)
                                Spacer()
                                Text("\(amount) \(unit)")
                                    .font(.brandBody())
                                    .bold()
                            }
                        } else if let amount = receipt.consumptionAmount {
                            HStack {
                                Text("Cantidad Consumida")
                                    .font(.brandBody())
                                    .foregroundColor(Brand.Primary.gray)
                                Spacer()
                                Text(amount)
                                    .font(.brandBody())
                                    .bold()
                            }
                        }
                    }
                }
                
                // Servicio
                if receipt.company != nil || receipt.serviceNumber != nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Servicio")
                            .font(.brandHeader())
                            .foregroundColor(Brand.Primary.red)
                            .padding(.top, 8)
                        
                        if let company = receipt.company {
                            HStack {
                                Text("Compañía")
                                    .font(.brandBody())
                                    .foregroundColor(Brand.Primary.gray)
                                Spacer()
                                Text(company)
                                    .font(.brandBody())
                                    .bold()
                            }
                        }
                        if let serviceNumber = receipt.serviceNumber {
                            HStack {
                                Text("Número de Servicio")
                                    .font(.brandBody())
                                    .foregroundColor(Brand.Primary.gray)
                                Spacer()
                                Text(serviceNumber)
                                    .font(.brandBody())
                                    .bold()
                            }
                        }
                    }
                }
                
                // Metadata
                VStack(alignment: .leading, spacing: 8) {
                    Text("Información")
                        .font(.brandHeader())
                        .foregroundColor(Brand.Primary.red)
                        .padding(.top, 8)
                    
                    HStack {
                        Text("Fecha de Escaneo")
                            .font(.brandBody())
                            .foregroundColor(Brand.Primary.gray)
                        Spacer()
                        Text(receipt.scannedDate, style: .date)
                            .font(.brandBody())
                            .bold()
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
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showEditView) {
            ReceiptEditView(receipt: receipt) { updatedReceipt in
                receipt = updatedReceipt
                receiptStore.updateReceipt(updatedReceipt)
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

#Preview {
    NavigationView {
        SavedReceiptDetailView(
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
            receiptStore: ReceiptStore()
        )
    }
}

