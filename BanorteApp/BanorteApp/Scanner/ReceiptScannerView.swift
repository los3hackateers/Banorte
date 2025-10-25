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
                    ZStack {
                        CameraView(
                            onTextRecognized: { text in
                                scannedText = text
                                extractReceiptInfo(from: text)
                            }
                        )
                        
                        // Overlay con las esquinas guía
                        ScannerOverlayView()
                    }
                } else {
                    // Vista principal con lista de recibos
                    ScrollView {
                        VStack(spacing: 16) {
                            // Título y descripción
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Historial de Consumo")
                                    .font(.brandSubtitle())
                                    .fontWeight(.bold)
                                    .foregroundColor(Color(UIColor.label))
                                
                                Text("Aquí puedes ver tus recibos anteriores y escanear nuevos para mantener tu historial actualizado.")
                                    .font(.brandBody())
                                    .foregroundColor(Brand.Primary.gray)
                                    .lineSpacing(2)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                            .padding(.top, 20)
                            
                            // Botón de "Escanear Nuevo Recibo" destacado
                            Button(action: {
                                isScanning = true
                            }) {
                                HStack(spacing: 12) {
                                    Image(systemName: "doc.text.viewfinder")
                                        .font(.system(size: 20, weight: .semibold))
                                    Text("Escanear Nuevo Recibo")
                                        .font(.brandButton())
                                }
                                .foregroundColor(Brand.Primary.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Brand.Primary.red)
                                .cornerRadius(12)
                                .shadow(color: Brand.Primary.red.opacity(0.3), radius: 8, x: 0, y: 4)
                            }
                            .padding(.horizontal, 20)
                            
                            // Lista de recibos guardados
                            VStack(spacing: 12) {
                                ForEach(receiptStore.receipts) { receipt in
                                    NavigationLink(destination: SavedReceiptDetailView(receipt: receipt, receiptStore: receiptStore)) {
                                        ReceiptCardView(receipt: receipt)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 20)
                        }
                    }
                    .background(Color(UIColor.systemGroupedBackground))
                }
                
                // Botón de cancelar cuando está escaneando
                if isScanning {
                    HStack {
                        Button(action: {
                            isScanning = false
                        }) {
                            HStack {
                                Image(systemName: "xmark.circle.fill")
                                Text("Cancelar")
                            }
                            .font(.brandButton())
                            .foregroundColor(Brand.Primary.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Brand.Accent.alert)
                            .cornerRadius(12)
                            .shadow(color: Brand.Accent.alert.opacity(0.3), radius: 5, x: 0, y: 2)
                        }
                    }
                    .padding()
                    .background(Color(UIColor.systemBackground))
                }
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

// MARK: - Receipt Card View Component
struct ReceiptCardView: View {
    let receipt: Receipt
    
    var body: some View {
        HStack(spacing: 0) {
            // Borde rojo a la izquierda (similar a la imagen)
            Rectangle()
                .fill(Brand.Primary.red)
                .frame(width: 5)
            
            // Contenido del recibo
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    // Compañía
                    if let company = receipt.company {
                        Text(company)
                            .font(.system(size: 22, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(UIColor.label))
                    }
                    
                    Spacer()
                    
                    // Precio en verde
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("$")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Brand.Accent.positive)
                        Text(receipt.totalAmount)
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(Brand.Accent.positive)
                    }
                }
                
                // Fecha del recibo
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.system(size: 12))
                        .foregroundColor(Brand.Primary.gray)
                    
                    if let cutoffDate = receipt.cutoffDate, let dueDate = receipt.dueDate {
                        Text("\(cutoffDate) al \(dueDate)")
                            .font(.brandCaption())
                            .foregroundColor(Brand.Primary.gray)
                    } else if let dueDate = receipt.dueDate {
                        Text("Vence: \(dueDate)")
                            .font(.brandCaption())
                            .foregroundColor(Brand.Primary.gray)
                    } else {
                        Text("Escaneado: \(receipt.scannedDate, style: .date)")
                            .font(.brandCaption())
                            .foregroundColor(Brand.Primary.gray)
                    }
                }
                
                // Consumo con ícono
                if let amount = receipt.consumptionAmount, let unit = receipt.consumptionUnit {
                    HStack(spacing: 4) {
                        Image(systemName: getConsumptionIcon(for: receipt.company))
                            .font(.system(size: 12))
                            .foregroundColor(Brand.Primary.gray)
                        
                        Text("\(amount) \(unit)")
                            .font(.brandCaption())
                            .foregroundColor(Brand.Primary.gray)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
    
    // Helper para obtener el ícono según la compañía
    private func getConsumptionIcon(for company: String?) -> String {
        guard let company = company else { return "bolt.fill" }
        
        switch company.uppercased() {
        case "CFE":
            return "bolt.fill"
        case "SADM", "NATURGY":
            return "drop.fill"
        case "TELMEX", "TELCEL":
            return "antenna.radiowaves.left.and.right"
        default:
            return "bolt.fill"
        }
    }
}

#Preview {
    ReceiptScannerView()
}
