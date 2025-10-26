//
//  ReceiptModel.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import Foundation
import SwiftData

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

@Model
class Receipt {
    @Attribute(.unique) var id: UUID
    
    // ID de la base de datos
    var consumoId: Int?
    
    // Clasificación
    var type: ReceiptType
    var confidence: Double
    
    // Datos financieros
    var totalAmount: String
    
    // Fechas
    var dueDate: String?
    var cutoffDate: String?
    var billingPeriod: String?
    
    // Consumo
    var consumptionAmount: String?
    var consumptionUnit: String?
    
    // Información del servicio
    var serviceNumber: String?
    var company: String?
    
    // Status del pago (0 = PENDIENTE, 1 = PAGADO)
    var status: Int
    var isPaid: Bool {
        return status == 1
    }
    
    // Metadata
    var scannedDate: Date
    var rawText: String
    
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
        rawText: String = "",
        consumoId: Int? = nil,
        status: Int = 0
    ) {
        self.id = UUID()
        self.consumoId = consumoId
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
        self.status = status
    }
}

