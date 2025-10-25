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
                
                // Información Financiera
                VStack(alignment: .leading, spacing: 8) {
                    Text("Pago")
                        .font(.headline)
                        .foregroundColor(.blue)
                        .padding(.top, 8)
                    
                    HStack {
                        Text("Total a Pagar")
                            .foregroundColor(.gray)
                        Spacer()
                        Text("$\(receipt.totalAmount)")
                            .bold()
                    }
                }
                
                // Fechas
                if receipt.dueDate != nil || receipt.cutoffDate != nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Fechas")
                            .font(.headline)
                            .foregroundColor(.blue)
                            .padding(.top, 8)
                        
                        if let dueDate = receipt.dueDate {
                            HStack {
                                Text("Límite de Pago")
                                    .foregroundColor(.gray)
                                Spacer()
                                Text(dueDate)
                                    .bold()
                            }
                        }
                        if let cutoffDate = receipt.cutoffDate {
                            HStack {
                                Text("Fecha de Corte")
                                    .foregroundColor(.gray)
                                Spacer()
                                Text(cutoffDate)
                                    .bold()
                            }
                        }
                    }
                }
                
                // Consumo
                if receipt.consumptionAmount != nil || receipt.consumptionUnit != nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Consumo")
                            .font(.headline)
                            .foregroundColor(.blue)
                            .padding(.top, 8)
                        
                        if let amount = receipt.consumptionAmount, let unit = receipt.consumptionUnit {
                            HStack {
                                Text("Cantidad Consumida")
                                    .foregroundColor(.gray)
                                Spacer()
                                Text("\(amount) \(unit)")
                                    .bold()
                            }
                        } else if let amount = receipt.consumptionAmount {
                            HStack {
                                Text("Cantidad Consumida")
                                    .foregroundColor(.gray)
                                Spacer()
                                Text(amount)
                                    .bold()
                            }
                        }
                    }
                }
                
                // Servicio
                if receipt.company != nil || receipt.serviceNumber != nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Servicio")
                            .font(.headline)
                            .foregroundColor(.blue)
                            .padding(.top, 8)
                        
                        if let company = receipt.company {
                            HStack {
                                Text("Compañía")
                                    .foregroundColor(.gray)
                                Spacer()
                                Text(company)
                                    .bold()
                            }
                        }
                        if let serviceNumber = receipt.serviceNumber {
                            HStack {
                                Text("Número de Servicio")
                                    .foregroundColor(.gray)
                                Spacer()
                                Text(serviceNumber)
                                    .bold()
                            }
                        }
                    }
                }
                
                // Metadata
                VStack(alignment: .leading, spacing: 8) {
                    Text("Información")
                        .font(.headline)
                        .foregroundColor(.blue)
                        .padding(.top, 8)
                    
                    HStack {
                        Text("Fecha de Escaneo")
                            .foregroundColor(.gray)
                        Spacer()
                        Text(receipt.scannedDate, style: .date)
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
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.purple)
                    .cornerRadius(12)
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
}

#Preview {
    NavigationView {
        SavedReceiptDetailView(
            receipt: Receipt(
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

