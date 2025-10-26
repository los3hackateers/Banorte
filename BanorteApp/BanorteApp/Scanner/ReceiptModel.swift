//
//  ReceiptModel.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import Foundation
import SwiftData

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
    var consumoId: Int?
    var type: ReceiptType
    var confidence: Double
    var totalAmount: String
    var dueDate: String?
    var cutoffDate: String?
    var billingPeriod: String?
    var consumptionAmount: String?
    var consumptionUnit: String?
    var serviceNumber: String?
    var company: String?
    var status: Int
    var isPaid: Bool {
        return status == 1
    }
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

