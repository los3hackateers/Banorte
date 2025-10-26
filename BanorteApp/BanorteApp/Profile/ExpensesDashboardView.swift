//
//  ExpensesDashboardView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 26/10/25.
//

import SwiftUI
import Charts

struct ExpensesDashboardView: View {
    @EnvironmentObject var session: SessionManager
    @State private var monthlyData: [MonthlyExpense] = []
    @State private var isLoading = true
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Gastos Mensuales")
                        .font(.system(size: 28, weight: .bold))
                    Text("Análisis de tus gastos por mes")
                        .font(.brandCaption())
                        .foregroundColor(Brand.Primary.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                if isLoading {
                    ProgressView()
                        .frame(height: 200)
                } else {
                    // Gráfica de línea temporal
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tendencia de Gastos")
                            .font(.system(size: 18, weight: .semibold))
                            .padding(.horizontal, 20)
                        
                        Chart {
                            ForEach(monthlyData) { item in
                                LineMark(
                                    x: .value("Mes", item.month),
                                    y: .value("Gasto", item.amount)
                                )
                                .foregroundStyle(Brand.Primary.red)
                                .symbol(Circle().strokeBorder(lineWidth: 2))
                                .interpolationMethod(.catmullRom)
                                
                                AreaMark(
                                    x: .value("Mes", item.month),
                                    y: .value("Gasto", item.amount)
                                )
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Brand.Primary.red.opacity(0.3), Brand.Primary.red.opacity(0.05)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .interpolationMethod(.catmullRom)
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
                    
                    // Estadísticas
                    HStack(spacing: 16) {
                        StatCard(
                            title: "Promedio Mensual",
                            value: "$\(Int(monthlyData.map { $0.amount }.reduce(0, +) / Double(monthlyData.count)))",
                            icon: "chart.bar.fill",
                            color: Brand.Primary.red
                        )
                        
                        StatCard(
                            title: "Total Semestre",
                            value: "$\(Int(monthlyData.map { $0.amount }.reduce(0, +)))",
                            icon: "calendar.badge.exclamationmark",
                            color: Brand.Accent.alert
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Gráfica de barras
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Comparativa Mensual")
                            .font(.system(size: 18, weight: .semibold))
                            .padding(.horizontal, 20)
                        
                        Chart {
                            ForEach(monthlyData) { item in
                                BarMark(
                                    x: .value("Mes", item.month),
                                    y: .value("Gasto", item.amount)
                                )
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Brand.Primary.red, Brand.Primary.red.opacity(0.7)],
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
                }
            }
            .padding(.vertical, 20)
        }
        .background(Color(UIColor.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadData()
        }
    }
    
    private func loadData() async {
        // Simular carga de datos
        try? await Task.sleep(nanoseconds: 500_000_000)
        
        guard let userId = session.currentUser?.userId else {
            isLoading = false
            return
        }
        
        // TODO: Cargar datos reales de la API
        // let receipts = try? await APIService.shared.getReceipts(userId: userId)
        // Procesar receipts para obtener gastos mensuales
        
        // Por ahora usar datos de ejemplo
        monthlyData = [
            MonthlyExpense(month: "Ene", amount: 7200),
            MonthlyExpense(month: "Feb", amount: 8100),
            MonthlyExpense(month: "Mar", amount: 7500),
            MonthlyExpense(month: "Abr", amount: 8200),
            MonthlyExpense(month: "May", amount: 8900),
            MonthlyExpense(month: "Jun", amount: 8320)
        ]
        isLoading = false
    }
}

struct MonthlyExpense: Identifiable {
    let id = UUID()
    let month: String
    let amount: Double
}

#Preview {
    NavigationView {
        ExpensesDashboardView()
            .environmentObject(SessionManager())
    }
}

