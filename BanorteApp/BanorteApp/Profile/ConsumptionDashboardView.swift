//
//  ConsumptionDashboardView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 26/10/25.
//

import SwiftUI
import SwiftData
import Charts

struct ConsumptionDashboardView: View {
    @EnvironmentObject var session: SessionManager
    let consumptionType: ReceiptType
    @Query private var receipts: [Receipt]
    
    private var filteredReceipts: [Receipt] {
        receipts.filter { $0.type == consumptionType }
            .sorted { $0.scannedDate < $1.scannedDate }
    }
    
    private var consumptionData: [ConsumptionData] {
        filteredReceipts.compactMap { receipt in
            if let amount = receipt.consumptionAmount,
               let doubleAmount = Double(amount.replacingOccurrences(of: ",", with: "")) {
                let totalAmount = Double(receipt.totalAmount.replacingOccurrences(of: "$", with: "").replacingOccurrences(of: ",", with: "")) ?? 0
                return ConsumptionData(
                    period: receipt.billingPeriod ?? formatDate(receipt.scannedDate),
                    consumption: doubleAmount,
                    amount: totalAmount,
                    unit: receipt.consumptionUnit ?? ""
                )
            }
            return nil
        }
    }
    
    private var averageConsumption: Double {
        guard !consumptionData.isEmpty else { return 0 }
        return consumptionData.map { $0.consumption }.reduce(0, +) / Double(consumptionData.count)
    }
    
    private var totalSpent: Double {
        consumptionData.map { $0.amount }.reduce(0, +)
    }
    
    private var consumptionColor: Color {
        switch consumptionType {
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
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: consumptionType.icon)
                            .font(.system(size: 32))
                            .foregroundColor(consumptionColor)
                        
                        Text("Consumo de \(consumptionType.rawValue)")
                            .font(.system(size: 24, weight: .bold))
                    }
                    Text("\(filteredReceipts.count) recibos registrados")
                        .font(.brandCaption())
                        .foregroundColor(Brand.Primary.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                if !consumptionData.isEmpty {
                    // Estadísticas principales
                    HStack(spacing: 16) {
                        StatCard(
                            title: "Consumo Promedio",
                            value: String(format: "%.1f", averageConsumption),
                            icon: consumptionType.icon,
                            color: consumptionColor
                        )
                        
                        StatCard(
                            title: "Gasto Total",
                            value: String(format: "$%.0f", totalSpent),
                            icon: "dollarsign.circle.fill",
                            color: Brand.Primary.red
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Gráfica de consumo
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Historial de Consumo")
                            .font(.system(size: 18, weight: .semibold))
                            .padding(.horizontal, 20)
                        
                        Chart {
                            ForEach(consumptionData) { item in
                                LineMark(
                                    x: .value("Periodo", item.period),
                                    y: .value("Consumo", item.consumption)
                                )
                                .foregroundStyle(consumptionColor)
                                .lineStyle(StrokeStyle(lineWidth: 3))
                                .symbol(Circle().strokeBorder(lineWidth: 2))
                                .interpolationMethod(.catmullRom)
                                
                                PointMark(
                                    x: .value("Periodo", item.period),
                                    y: .value("Consumo", item.consumption)
                                )
                                .foregroundStyle(consumptionColor)
                            }
                        }
                        .chartYAxis {
                            AxisMarks(position: .leading)
                        }
                        .frame(height: 220)
                        .padding()
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                        .padding(.horizontal, 20)
                    }
                    
                    // Gráfica de gastos
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Historial de Gastos")
                            .font(.system(size: 18, weight: .semibold))
                            .padding(.horizontal, 20)
                        
                        Chart {
                            ForEach(consumptionData) { item in
                                BarMark(
                                    x: .value("Periodo", item.period),
                                    y: .value("Monto", item.amount)
                                )
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Brand.Primary.red, Brand.Primary.red.opacity(0.6)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .cornerRadius(6)
                            }
                        }
                        .chartYAxis {
                            AxisMarks(position: .leading)
                        }
                        .frame(height: 220)
                        .padding()
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                        .padding(.horizontal, 20)
                    }
                    
                    // Análisis
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Análisis")
                            .font(.system(size: 18, weight: .semibold))
                        
                        VStack(spacing: 12) {
                            AnalysisRow(
                                icon: "arrow.up.arrow.down",
                                title: "Variación",
                                value: calculateVariation(),
                                isPositive: calculateVariation().starts(with: "-")
                            )
                            
                            Divider()
                            
                            AnalysisRow(
                                icon: "calendar",
                                title: "Último registro",
                                value: formatDate(filteredReceipts.last?.scannedDate ?? Date()),
                                isPositive: nil
                            )
                            
                            Divider()
                            
                            AnalysisRow(
                                icon: "chart.bar.fill",
                                title: "Recibos pendientes",
                                value: "\(filteredReceipts.filter { !$0.isPaid }.count)",
                                isPositive: filteredReceipts.filter { !$0.isPaid }.count == 0
                            )
                        }
                        .padding()
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    
                } else {
                    // Estado vacío
                    VStack(spacing: 16) {
                        Image(systemName: "chart.bar.xaxis")
                            .font(.system(size: 64))
                            .foregroundColor(Brand.Primary.gray.opacity(0.5))
                        
                        Text("No hay datos de consumo")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Brand.Primary.gray)
                        
                        Text("Escanea un recibo de \(consumptionType.rawValue) para ver tu historial")
                            .font(.brandCaption())
                            .foregroundColor(Brand.Primary.gray)
                            .multilineTextAlignment(.center)
                    }
                    .frame(height: 300)
                    .padding()
                }
            }
            .padding(.vertical, 20)
        }
        .background(Color(UIColor.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        formatter.locale = Locale(identifier: "es_MX")
        return formatter.string(from: date)
    }
    
    private func calculateVariation() -> String {
        guard consumptionData.count >= 2 else { return "N/A" }
        
        let latest = consumptionData.last!.consumption
        let previous = consumptionData[consumptionData.count - 2].consumption
        
        let variation = ((latest - previous) / previous) * 100
        let sign = variation >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.1f", variation))%"
    }
}

struct ConsumptionData: Identifiable {
    let id = UUID()
    let period: String
    let consumption: Double
    let amount: Double
    let unit: String
}

struct AnalysisRow: View {
    let icon: String
    let title: String
    let value: String
    let isPositive: Bool?
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Brand.Primary.gray)
                .frame(width: 24)
            
            Text(title)
                .font(.brandBody())
                .foregroundColor(Brand.Primary.gray)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(
                    isPositive == nil ? Color(UIColor.label) :
                    isPositive! ? Brand.Accent.positive : Brand.Accent.alert
                )
        }
    }
}

#Preview {
    NavigationView {
        ConsumptionDashboardView(consumptionType: .electricity)
            .environmentObject(SessionManager())
    }
}

