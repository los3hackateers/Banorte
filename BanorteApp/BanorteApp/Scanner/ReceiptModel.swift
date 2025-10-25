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
    let totalAmount: String
    let dueDate: String?
    let serviceNumber: String?
    let company: String?
    let scannedDate: Date
    let rawText: String
    
    init(totalAmount: String, dueDate: String? = nil, serviceNumber: String? = nil, company: String? = nil, rawText: String = "") {
        self.totalAmount = totalAmount
        self.dueDate = dueDate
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
}

