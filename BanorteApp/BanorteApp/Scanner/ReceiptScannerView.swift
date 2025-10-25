//
//  ReceiptScannerView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import SwiftUI

struct ReceiptScannerView: View {
    @StateObject private var receiptStore = ReceiptStore()
    @State private var isScanning = false
    @State private var scannedText = ""
    @State private var showResult = false
    @State private var currentReceipt: Receipt?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if isScanning {
                    CameraView(
                        onTextRecognized: { text in
                            scannedText = text
                            extractReceiptInfo(from: text)
                        }
                    )
                } else {
                    // Lista de recibos escaneados
                    List(receiptStore.receipts) { receipt in
                        NavigationLink(destination: SavedReceiptDetailView(receipt: receipt, receiptStore: receiptStore)) {
                            VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                    if let company = receipt.company {
                                        Text(company)
                                            .font(.brandCaption())
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Brand.Primary.gray.opacity(0.2))
                                            .cornerRadius(8)
                                    }
                                    Spacer()
                                    Text("$\(receipt.totalAmount)")
                                        .font(.brandHeader())
                                        .foregroundColor(Brand.Accent.positive)
                                }
                                
                                if let dueDate = receipt.dueDate {
                                    Text("Vencimiento: \(dueDate)")
                                        .font(.brandCaption())
                                        .foregroundColor(Brand.Accent.warning)
                                }
                                
                                if let amount = receipt.consumptionAmount, let unit = receipt.consumptionUnit {
                                    Text("Consumo: \(amount) \(unit)")
                                        .font(.brandCaption())
                                        .foregroundColor(Brand.Primary.gray)
                                }
                                
                                Text("Escaneado: \(receipt.scannedDate, style: .date)")
                                    .font(.brandCaption())
                                    .foregroundColor(Brand.Primary.gray)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                
                // Botones de control
                HStack(spacing: 20) {
                    Button(action: {
                        isScanning.toggle()
                    }) {
                        HStack {
                            Image(systemName: isScanning ? "xmark.circle.fill" : "camera.fill")
                            Text(isScanning ? "Cancelar" : "Escanear Recibo")
                        }
                        .font(.brandButton())
                        .foregroundColor(Brand.Primary.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(isScanning ? Brand.Accent.alert : Brand.Primary.red)
                        .cornerRadius(12)
                        .shadow(color: (isScanning ? Brand.Accent.alert : Brand.Primary.red).opacity(0.3), radius: 5, x: 0, y: 2)
                    }
                }
                .padding()
            }
        }
        .sheet(isPresented: $showResult) {
            if currentReceipt != nil {
                ReceiptDetailView(
                    receipt: Binding(
                        get: { currentReceipt! },
                        set: { currentReceipt = $0 }
                    ),
                    onSave: {
                        // Guardar el recibo actualizado
                        if let receipt = currentReceipt {
                            receiptStore.addReceipt(receipt)
                        }
                    },
                    onRescan: {
                        // Volver a escanear
                        isScanning = true
                        showResult = false
                    }
                )
            }
        }
    }
    
    private func extractReceiptInfo(from text: String) {
        // 1. TOTAL A PAGAR
        let totalPatterns = [
            "TOTAL A PAGAR[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)",
            "Total a Pagar[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)",
            "TOTAL DEL MES[\\s:]+([0-9,]+(?:\\.[0-9]{2})?)",
            "\\$([0-9,]+(?:\\.[0-9]{2})?)[\\s]*\\((?:TRECIENTOS|PESOS|CUATROCIENTOS|QUINIENTOS|SEISCIENTOS)"
        ]
        
        // 2. FECHA LÍMITE DE PAGO
        let dueDatePatterns = [
            "LIMITE DE PAGO[\\s:]+([0-9]{1,2}\\s+[A-Z]{3}\\s+[0-9]{2,4})",
            "VENCIMIENTO[\\s:]+([0-9]{2}/[A-Z]{3}/[0-9]{4})",
            "Fecha Limite[\\s:]+([0-9]{1,2}[A-Za-z]{3}[0-9]{2})",
            "FECHA LIMITE[\\s:]+([0-9]{1,2}/[0-9]{2}/[0-9]{4})"
        ]
        
        // 3. FECHA DE CORTE
        let cutoffDatePatterns = [
            "CORTE A PARTIR[\\s:]+([0-9]{1,2}\\s+[A-Z]{3}\\s+[0-9]{2,4})",
            "MES FACTURADO[\\s:]+([A-Z]{3}/[0-9]{4})",
            "PERIODO DE CONSUMO[\\s:]+([0-9]{2}/[A-Z]{3}/[0-9]{4}\\s+a\\s+[0-9]{2}/[A-Z]{3}/[0-9]{4})",
            "Factura[\\s:]+([0-9]{1,2}[A-Za-z]{3}[0-9]{2})"
        ]
        
        // 4. CONSUMO (cantidad)
        let consumptionPatterns = [
            "CONSUMO[\\s:]+([0-9,]+)",
            "Suma[\\s:]+([0-9,]+)",
            "TOTAL CONSUMIDO[\\s:]+([0-9,]+)",
            "Total periodo[\\s:]+([0-9,]+)"
        ]
        
        // 5. UNIDAD DE CONSUMO
        let unitPatterns = [
            "Energía[\\s]*\\(([^)]+)\\)",
            "consumo[\\s]*\\(([^)]+)\\)",
            "(kWh|m³|m3|KWH|M3)"
        ]
        
        // 6. COMPAÑÍA
        var company: String?
        if text.contains("CFE") || text.contains("Comisión Federal de Electricidad") {
            company = "CFE"
        } else if text.contains("NATURGY") || text.contains("Naturgy") {
            company = "Naturgy"
        } else if text.contains("SADM") || text.contains("Servicios de Agua") || text.contains("INMOB. PLANALVA") {
            company = "SADM"
        } else if text.contains("TELMEX") {
            company = "Telmex"
        } else if text.contains("TELCEL") {
            company = "Telcel"
        }
        
        // 7. NÚMERO DE SERVICIO
        let servicePatterns = [
            "NO\\. DE SERVICIO[\\s:]+([0-9]+)",
            "N\\.I\\.S\\.:[\\s]+([0-9-]+)",
            "No Certificado[\\s:]+([A-Z0-9]+)",
            "NUMERO DE SERVICIO[\\s:]+([0-9]+)"
        ]
        
        // Extracción con los patrones
        let total = extractFirst(from: text, patterns: totalPatterns)
        let dueDate = extractFirst(from: text, patterns: dueDatePatterns)
        let cutoffDate = extractFirst(from: text, patterns: cutoffDatePatterns)
        let consumption = extractFirst(from: text, patterns: consumptionPatterns)
        let unit = extractFirst(from: text, patterns: unitPatterns)
        let serviceNumber = extractFirst(from: text, patterns: servicePatterns)
        
        // Determinar unidad basada en compañía si no se encuentra
        let finalUnit = unit ?? (company == "CFE" ? "kWh" : company == "SADM" ? "m³" : company == "Naturgy" ? "m³" : nil)
        
        if let total = total {
            let receipt = Receipt(
                totalAmount: total,
                dueDate: dueDate,
                cutoffDate: cutoffDate,
                billingPeriod: nil,
                consumptionAmount: consumption,
                consumptionUnit: finalUnit,
                serviceNumber: serviceNumber,
                company: company,
                rawText: text
            )
            
            DispatchQueue.main.async {
                self.currentReceipt = receipt
                // NO guardar aquí, solo mostrar el resumen
                self.showResult = true
                self.isScanning = false
            }
        }
    }
    
    // Función auxiliar para extraer primer match
    private func extractFirst(from text: String, patterns: [String]) -> String? {
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
               let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
               let range = Range(match.range(at: 1), in: text) {
                return String(text[range])
            }
        }
        return nil
    }
}

#Preview {
    ReceiptScannerView()
}
