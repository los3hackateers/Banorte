//
//  ReceiptModel.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import Foundation
import Combine

// MARK: - Receipt Type Enum
enum ReceiptType: String, Codable, CaseIterable {
    case electricity = "Luz"
    case water = "Agua"
    case gas = "Gas"
    case internet = "Internet"
    case phone = "Teléfono"
    case unknown = "Desconocido"
    
    var icon: String {
        switch self {
        case .electricity:
            return "bolt.fill"
        case .water:
            return "drop.fill"
        case .gas:
            return "flame.fill"
        case .internet:
            return "wifi"
        case .phone:
            return "antenna.radiowaves.left.and.right"
        case .unknown:
            return "doc.text.fill"
        }
    }
    
    var color: String {
        switch self {
        case .electricity:
            return "yellow"
        case .water:
            return "blue"
        case .gas:
            return "orange"
        case .internet, .phone:
            return "purple"
        case .unknown:
            return "gray"
        }
    }
}

struct Receipt: Identifiable, Codable {
    let id = UUID()
    
    // Clasificación
    let type: ReceiptType         // Tipo de recibo detectado
    let confidence: Double        // Confianza en la clasificación (0.0 - 1.0)
    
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
        type: ReceiptType,
        confidence: Double,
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
        self.type = type
        self.confidence = confidence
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

