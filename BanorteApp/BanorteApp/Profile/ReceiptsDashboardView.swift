//
//  ReceiptsDashboardView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 26/10/25.
//

import SwiftUI
import SwiftData
import Charts

struct ReceiptsDashboardView: View {
    @EnvironmentObject var session: SessionManager
    @Query(sort: \Receipt.scannedDate, order: .reverse) private var receipts: [Receipt]
    
    private var paidCount: Int {
        receipts.filter { $0.isPaid }.count
    }
    
    private var pendingCount: Int {
        receipts.filter { !$0.isPaid }.count
    }
    
    private var receiptsByType: [ReceiptTypeData] {
        let grouped = Dictionary(grouping: receipts, by: { $0.type })
        return grouped.map { ReceiptTypeData(type: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }
    }
    
    private var totalAmount: Double {
        receipts.compactMap { Double($0.totalAmount.replacingOccurrences(of: "$", with: "").replacingOccurrences(of: ",", with: "")) }
            .reduce(0, +)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Recibos Escaneados")
                        .font(.system(size: 28, weight: .bold))
                    Text("\(receipts.count) recibos en total")
                        .font(.brandCaption())
                        .foregroundColor(Brand.Primary.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // Estadísticas principales
                HStack(spacing: 16) {
                    StatCard(
                        title: "Pagados",
                        value: "\(paidCount)",
                        icon: "checkmark.circle.fill",
                        color: Brand.Accent.positive
                    )
                    
                    StatCard(
                        title: "Pendientes",
                        value: "\(pendingCount)",
                        icon: "clock.fill",
                        color: Brand.Accent.alert
                    )
                }
                .padding(.horizontal, 20)
                
                // Gráfica circular de estado
                if receipts.count > 0 {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Estado de Pagos")
                            .font(.system(size: 18, weight: .semibold))
                            .padding(.horizontal, 20)
                        
                        Chart {
                            SectorMark(
                                angle: .value("Pagados", paidCount),
                                innerRadius: .ratio(0.5),
                                angularInset: 1.5
                            )
                            .foregroundStyle(Brand.Accent.positive)
                            .cornerRadius(4)
                            
                            SectorMark(
                                angle: .value("Pendientes", pendingCount),
                                innerRadius: .ratio(0.5),
                                angularInset: 1.5
                            )
                            .foregroundStyle(Brand.Accent.alert)
                            .cornerRadius(4)
                        }
                        .frame(height: 220)
                        .padding()
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                        .padding(.horizontal, 20)
                        
                        // Leyenda
                        HStack(spacing: 32) {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Brand.Accent.positive)
                                    .frame(width: 12, height: 12)
                                Text("Pagados: \(paidCount)")
                                    .font(.brandCaption())
                            }
                            
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Brand.Accent.alert)
                                    .frame(width: 12, height: 12)
                                Text("Pendientes: \(pendingCount)")
                                    .font(.brandCaption())
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Gráfica de barras por tipo
                    if !receiptsByType.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Distribución por Tipo")
                                .font(.system(size: 18, weight: .semibold))
                                .padding(.horizontal, 20)
                            
                            Chart {
                                ForEach(receiptsByType) { item in
                                    BarMark(
                                        x: .value("Tipo", item.type.rawValue),
                                        y: .value("Cantidad", item.count)
                                    )
                                    .foregroundStyle(by: .value("Tipo", item.type.rawValue))
                                    .cornerRadius(6)
                                }
                            }
                            .chartForegroundStyleScale([
                                "Luz": .yellow,
                                "Agua": .blue,
                                "Gas": .orange,
                                "Internet": .purple,
                                "Teléfono": .purple,
                                "Desconocido": .gray
                            ])
                            .chartYAxis {
                                AxisMarks(position: .leading)
                            }
                            .frame(height: 220)
                            .padding()
                            .background(Color(UIColor.secondarySystemGroupedBackground))
                            .cornerRadius(12)
                            .padding(.horizontal, 20)
                        }
                    }
                    
                    // Total de montos
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Monto Total")
                            .font(.system(size: 18, weight: .semibold))
                        
                        Text(String(format: "$%.2f", totalAmount))
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(Brand.Primary.red)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(UIColor.secondarySystemGroupedBackground))
                    .cornerRadius(12)
                    .padding(.horizontal, 20)
                    
                } else {
                    // Estado vacío
                    VStack(spacing: 16) {
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.system(size: 64))
                            .foregroundColor(Brand.Primary.gray.opacity(0.5))
                        
                        Text("No hay recibos escaneados")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Brand.Primary.gray)
                        
                        Text("Escanea tu primer recibo desde la pestaña Scanner")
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
}

struct ReceiptTypeData: Identifiable {
    let id = UUID()
    let type: ReceiptType
    let count: Int
}

#Preview {
    NavigationView {
        ReceiptsDashboardView()
            .environmentObject(SessionManager())
    }
}

