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
    
    // MARK: - Receipt Classification
    
    /// Estructura para almacenar patrones específicos por tipo de recibo
    private struct ReceiptPatterns {
        let total: [String]
        let consumption: [String]
        let unit: String?
        let dueDate: [String]
        let serviceNumber: [String]
    }
    
    /// Clasifica el tipo de recibo basándose en palabras clave
    private func classifyReceiptType(from text: String) -> (type: ReceiptType, confidence: Double) {
        let upperText = text.uppercased()
        
        // Características de recibo de luz (CFE)
        let electricityKeywords = ["CFE", "COMISIÓN FEDERAL", "COMISION FEDERAL", "ELECTRICIDAD", "KWH", "ENERGÍA", "ENERGIA", "WATTS", "KILOWATT"]
        let electricityScore = electricityKeywords.filter { upperText.contains($0) }.count
        
        // Características de recibo de agua (SADM, etc.)
        let waterKeywords = ["AGUA", "SADM", "SERVICIOS DE AGUA", "M³", "M3", "METROS CUBICOS", "METROS CÚBICOS", "POTABLE", "HIDRÁULICO", "HIDRAULICO"]
        let waterScore = waterKeywords.filter { upperText.contains($0) }.count
        
        // Características de recibo de gas (Naturgy, Gas Natural)
        let gasKeywords = ["GAS", "NATURGY", "GAS NATURAL", "GLP", "LICUADO"]
        let gasScore = gasKeywords.filter { upperText.contains($0) }.count
        
        // Características de internet
        let internetKeywords = ["INTERNET", "FIBRA", "MEGABITS", "MBPS", "BANDA ANCHA", "WIFI"]
        let internetScore = internetKeywords.filter { upperText.contains($0) }.count
        
        // Características de teléfono
        let phoneKeywords = ["TELCEL", "TELMEX", "TELEFONO", "TELÉFONO", "LINEA", "LÍNEA", "MOVIL", "MÓVIL"]
        let phoneScore = phoneKeywords.filter { upperText.contains($0) }.count
        
        // Determinar el tipo con mayor score
        let scores: [(ReceiptType, Int)] = [
            (.electricity, electricityScore),
            (.water, waterScore),
            (.gas, gasScore),
            (.internet, internetScore),
            (.phone, phoneScore)
        ]
        
        let maxScore = scores.max(by: { $0.1 < $1.1 })
        
        // Si no hay coincidencias claras, devolver unknown
        guard let result = maxScore, result.1 > 0 else {
            return (.unknown, 0.3)
        }
        
        // Calcular confianza basada en el número de coincidencias
        // A más coincidencias, mayor confianza
        let confidence = min(Double(result.1) / 3.0, 1.0) // Máximo 1.0
        
        return (result.0, confidence)
    }
    
    /// Retorna patrones específicos según el tipo de recibo
    private func getPatterns(for type: ReceiptType) -> ReceiptPatterns {
        switch type {
        case .electricity:
            return ReceiptPatterns(
                total: [
                    "TOTAL A PAGAR[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)",
                    "IMPORTE A PAGAR[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)",
                    "TOTAL DEL MES[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)",
                    "\\$([0-9,]+(?:\\.[0-9]{2})?)[\\s]*\\((?:TRECIENTOS|PESOS|CUATROCIENTOS|QUINIENTOS|SEISCIENTOS)"
                ],
                consumption: [
                    "ENERGÍA[\\s:]+([0-9,]+)[\\s]*(KWH|kWh)",
                    "CONSUMO[\\s:]+([0-9,]+)[\\s]*(KWH|kWh)",
                    "TOTAL CONSUMIDO[\\s:]+([0-9,]+)[\\s]*(KWH|kWh)",
                    "([0-9,]+)[\\s]*(KWH|kWh)"
                ],
                unit: "kWh",
                dueDate: [
                    "LIMITE DE PAGO[\\s:]+([0-9]{1,2}\\s+[A-Z]{3}\\s+[0-9]{2,4})",
                    "FECHA LIMITE[\\s:]+([0-9]{1,2}/[0-9]{2}/[0-9]{4})",
                    "VENCIMIENTO[\\s:]+([0-9]{2}/[A-Z]{3}/[0-9]{4})"
                ],
                serviceNumber: [
                    "NO\\. DE SERVICIO[\\s:]+([0-9]+)",
                    "SERVICIO[\\s:]+([0-9]+)",
                    "RMU[\\s:]+([0-9]+)"
                ]
            )
            
        case .water:
            return ReceiptPatterns(
                total: [
                    "TOTAL A PAGAR[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)",
                    "IMPORTE TOTAL[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)",
                    "PAGAR[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)",
                    "\\$([0-9,]+(?:\\.[0-9]{2})?)[\\s]*\\((?:PESOS)"
                ],
                consumption: [
                    "CONSUMO[\\s:]+([0-9,]+)[\\s]*(M³|m³|M3|m3)",
                    "METROS CUBICOS[\\s:]+([0-9,]+)",
                    "AGUA[\\s:]+([0-9,]+)[\\s]*(M³|m³)",
                    "([0-9,]+)[\\s]*(M³|m³|M3|m3)"
                ],
                unit: "m³",
                dueDate: [
                    "LIMITE DE PAGO[\\s:]+([0-9]{1,2}\\s+[A-Z]{3}\\s+[0-9]{2,4})",
                    "VENCIMIENTO[\\s:]+([0-9]{2}/[A-Z]{3}/[0-9]{4})",
                    "FECHA LIMITE[\\s:]+([0-9]{1,2}/[0-9]{2}/[0-9]{4})"
                ],
                serviceNumber: [
                    "NO\\. DE SERVICIO[\\s:]+([0-9]+)",
                    "CUENTA[\\s:]+([0-9]+)",
                    "CONTRATO[\\s:]+([0-9]+)"
                ]
            )
            
        case .gas:
            return ReceiptPatterns(
                total: [
                    "TOTAL A PAGAR[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)",
                    "IMPORTE TOTAL[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)",
                    "MONTO TOTAL[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)"
                ],
                consumption: [
                    "CONSUMO[\\s:]+([0-9,]+)[\\s]*(M³|m³)",
                    "GAS NATURAL[\\s:]+([0-9,]+)[\\s]*(M³|m³)",
                    "VOLUMEN[\\s:]+([0-9,]+)[\\s]*(M³|m³)",
                    "([0-9,]+)[\\s]*(M³|m³)"
                ],
                unit: "m³",
                dueDate: [
                    "LIMITE DE PAGO[\\s:]+([0-9]{1,2}\\s+[A-Z]{3}\\s+[0-9]{2,4})",
                    "VENCIMIENTO[\\s:]+([0-9]{2}/[A-Z]{3}/[0-9]{4})",
                    "FECHA LIMITE[\\s:]+([0-9]{1,2}/[0-9]{2}/[0-9]{4})"
                ],
                serviceNumber: [
                    "N\\.I\\.S\\.:[\\s]+([0-9-]+)",
                    "NIS[\\s:]+([0-9-]+)",
                    "CONTRATO[\\s:]+([0-9]+)"
                ]
            )
            
        case .internet, .phone:
            return ReceiptPatterns(
                total: [
                    "TOTAL A PAGAR[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)",
                    "IMPORTE TOTAL[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)",
                    "CARGO TOTAL[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)"
                ],
                consumption: [],
                unit: nil,
                dueDate: [
                    "LIMITE DE PAGO[\\s:]+([0-9]{1,2}\\s+[A-Z]{3}\\s+[0-9]{2,4})",
                    "VENCIMIENTO[\\s:]+([0-9]{2}/[A-Z]{3}/[0-9]{4})",
                    "FECHA LIMITE[\\s:]+([0-9]{1,2}/[0-9]{2}/[0-9]{4})"
                ],
                serviceNumber: [
                    "LINEA[\\s:]+([0-9]+)",
                    "NÚMERO[\\s:]+([0-9]+)",
                    "CUENTA[\\s:]+([0-9]+)"
                ]
            )
            
        case .unknown:
            return ReceiptPatterns(
                total: [
                    "TOTAL[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)",
                    "\\$([0-9,]+(?:\\.[0-9]{2})?)"
                ],
                consumption: [],
                unit: nil,
                dueDate: [],
                serviceNumber: []
            )
        }
    }
    
    /// Valida que los datos extraídos sean coherentes
    private func validateExtraction(total: String?, consumption: String?, type: ReceiptType) -> Bool {
        // Validar que el total sea un número válido
        guard let total = total,
              let totalValue = Double(total.replacingOccurrences(of: ",", with: "")),
              totalValue > 0,
              totalValue < 100000 else { // Límite razonable para recibos
            return false
        }
        
        // Si hay consumo, validar que sea razonable según el tipo
        if let consumption = consumption,
           let consumptionValue = Double(consumption.replacingOccurrences(of: ",", with: "")) {
            switch type {
            case .electricity:
                // Consumo típico de electricidad: 50-3000 kWh
                if consumptionValue < 10 || consumptionValue > 5000 {
                    return false
                }
            case .water:
                // Consumo típico de agua: 5-500 m³
                if consumptionValue < 1 || consumptionValue > 1000 {
                    return false
                }
            case .gas:
                // Consumo típico de gas: 1-500 m³
                if consumptionValue < 1 || consumptionValue > 1000 {
                    return false
                }
            default:
                break
            }
        }
        
        return true
    }
    
    private func extractReceiptInfo(from text: String) {
        // PASO 1: Clasificar el tipo de recibo automáticamente
        let (receiptType, confidence) = classifyReceiptType(from: text)
        
        // PASO 2: Obtener patrones específicos para este tipo
        let patterns = getPatterns(for: receiptType)
        
        // PASO 3: Extraer información usando los patrones específicos
        let total = extractFirst(from: text, patterns: patterns.total)
        let dueDate = extractFirst(from: text, patterns: patterns.dueDate)
        let consumption = extractFirst(from: text, patterns: patterns.consumption)
        let serviceNumber = extractFirst(from: text, patterns: patterns.serviceNumber)
        
        // PASO 4: Fechas adicionales (comunes a todos los tipos)
        let cutoffDatePatterns = [
            "CORTE A PARTIR[\\s:]+([0-9]{1,2}\\s+[A-Z]{3}\\s+[0-9]{2,4})",
            "MES FACTURADO[\\s:]+([A-Z]{3}/[0-9]{4})",
            "PERIODO DE CONSUMO[\\s:]+([0-9]{2}/[A-Z]{3}/[0-9]{4}\\s+a\\s+[0-9]{2}/[A-Z]{3}/[0-9]{4})",
            "Factura[\\s:]+([0-9]{1,2}[A-Za-z]{3}[0-9]{2})"
        ]
        let cutoffDate = extractFirst(from: text, patterns: cutoffDatePatterns)
        
        // PASO 5: Detectar compañía específica
        let company = detectCompany(from: text, type: receiptType)
        
        // PASO 6: Determinar unidad de consumo
        let finalUnit = patterns.unit ?? detectUnit(from: text)
        
        // PASO 7: Validar que tengamos al menos el total
        guard let total = total else {
            print("WARNING: No se pudo extraer el total del recibo")
            return
        }
        
        // Validar que los datos extraídos sean coherentes
        let isValid = validateExtraction(total: total, consumption: consumption, type: receiptType)
        if !isValid {
            print("WARNING: Validación fallida para recibo tipo \(receiptType.rawValue) - procesando de todos modos")
        }
        
        // PASO 8: Crear el recibo con toda la información
        let receipt = Receipt(
            type: receiptType,
            confidence: confidence,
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
        
        print("SUCCESS: Recibo detectado: \(receiptType.rawValue) con confianza \(String(format: "%.1f%%", confidence * 100))")
        
        DispatchQueue.main.async {
            self.currentReceipt = receipt
            self.showResult = true
            self.isScanning = false
        }
    }
    
    /// Detecta la compañía específica del recibo
    private func detectCompany(from text: String, type: ReceiptType) -> String? {
        let upperText = text.uppercased()
        
        switch type {
        case .electricity:
            if upperText.contains("CFE") || upperText.contains("COMISIÓN FEDERAL") {
                return "CFE"
            }
        case .water:
            if upperText.contains("SADM") {
                return "SADM"
            } else if upperText.contains("AGUA") {
                return "Servicios de Agua"
            }
        case .gas:
            if upperText.contains("NATURGY") {
                return "Naturgy"
            } else if upperText.contains("GAS NATURAL") {
                return "Gas Natural"
            }
        case .internet:
            if upperText.contains("TELMEX") {
                return "Telmex"
            } else if upperText.contains("TOTALPLAY") {
                return "Totalplay"
            } else if upperText.contains("IZZI") {
                return "Izzi"
            }
        case .phone:
            if upperText.contains("TELCEL") {
                return "Telcel"
            } else if upperText.contains("MOVISTAR") {
                return "Movistar"
            } else if upperText.contains("AT&T") {
                return "AT&T"
            }
        case .unknown:
            break
        }
        
        return nil
    }
    
    /// Detecta la unidad de consumo del texto
    private func detectUnit(from text: String) -> String? {
        let upperText = text.uppercased()
        
        if upperText.contains("KWH") || upperText.contains("KILOWATT") {
            return "kWh"
        } else if upperText.contains("M³") || upperText.contains("M3") || upperText.contains("METROS CUBICOS") {
            return "m³"
        } else if upperText.contains("MBPS") || upperText.contains("GB") {
            return "GB"
        }
        
        return nil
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
                    // Tipo de recibo con ícono
                    HStack(spacing: 6) {
                        Image(systemName: receipt.type.icon)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(getTypeColor(receipt.type))
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(receipt.type.rawValue)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Brand.Primary.gray)
                            
                            if let company = receipt.company {
                                Text(company)
                                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                                    .foregroundColor(Color(UIColor.label))
                            }
                        }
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
                        Image(systemName: receipt.type.icon)
                            .font(.system(size: 12))
                            .foregroundColor(Brand.Primary.gray)
                        
                        Text("\(amount) \(unit)")
                            .font(.brandCaption())
                            .foregroundColor(Brand.Primary.gray)
                    }
                }
                
                // Indicador de confianza (opcional, solo si es baja)
                if receipt.confidence < 0.7 {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.orange)
                        
                        Text("Verificar datos")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.orange)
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
    ReceiptScannerView()
}
