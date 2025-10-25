//
//  ReceiptModel.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import Foundation
import Combine

struct Receipt: Identifiable, Codable {
    let id = UUID()
    
    // Datos financieros
    let totalAmount: String
    
    // Fechas
    let dueDate: String?          // Fecha límite de pago
    let cutoffDate: String?       // Fecha de corte
    let billingPeriod: String?    // Período facturado
    
    // Consumo
    let consumptionAmount: String? // Cantidad consumida (293, 427, etc.)
    let consumptionUnit: String?   // Unidad (kWh, m³)
    
    // Información del servicio
    let serviceNumber: String?
    let company: String?
    
    // Metadata
    let scannedDate: Date
    let rawText: String
    
    init(
        totalAmount: String,
        dueDate: String? = nil,
        cutoffDate: String? = nil,
        billingPeriod: String? = nil,
        consumptionAmount: String? = nil,
        consumptionUnit: String? = nil,
        serviceNumber: String? = nil,
        company: String? = nil,
        rawText: String = ""
    ) {
        self.totalAmount = totalAmount
        self.dueDate = dueDate
        self.cutoffDate = cutoffDate
        self.billingPeriod = billingPeriod
        self.consumptionAmount = consumptionAmount
        self.consumptionUnit = consumptionUnit
        self.serviceNumber = serviceNumber
        self.company = company
        self.scannedDate = Date()
        self.rawText = rawText
    }
}

class ReceiptStore: ObservableObject {
    @Published var receipts: [Receipt] = []
    
    func addReceipt(_ receipt: Receipt) {
        receipts.append(receipt)
    }
    
    func updateReceipt(_ updatedReceipt: Receipt) {
        if let index = receipts.firstIndex(where: { $0.id == updatedReceipt.id }) {
            receipts[index] = updatedReceipt
        }
    }
}

