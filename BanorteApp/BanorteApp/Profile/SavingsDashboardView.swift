//
//  SavingsDashboardView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 26/10/25.
//

import SwiftUI
import Charts

struct SavingsDashboardView: View {
    @EnvironmentObject var session: SessionManager
    @State private var savingsData: [SavingsMonth] = []
    @State private var isLoading = true
    
    private var currentBalance: Double {
        session.currentUser?.saldoCuenta ?? 0.0
    }
    
    private var savingsGoal: Double = 50000.0
    
    private var savingsProgress: Double {
        min(currentBalance / savingsGoal, 1.0)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header con saldo actual
                VStack(alignment: .leading, spacing: 8) {
                    Text("Tu Ahorro")
                        .font(.system(size: 28, weight: .bold))
                    
                    Text(session.currentUser?.formattedBalance ?? "$0.00")
                        .font(.system(size: 42, weight: .bold))
                        .foregroundColor(Brand.Primary.red)
                    
                    Text("Saldo actual en cuenta")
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
                    // Gráfica de progreso
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Progreso de Ahorro")
                            .font(.system(size: 18, weight: .semibold))
                            .padding(.horizontal, 20)
                        
                        Chart {
                            ForEach(savingsData) { item in
                                LineMark(
                                    x: .value("Mes", item.month),
                                    y: .value("Ahorro", item.amount)
                                )
                                .foregroundStyle(Brand.Accent.positive)
                                .lineStyle(StrokeStyle(lineWidth: 3))
                                .symbol(Circle().strokeBorder(lineWidth: 2))
                                .interpolationMethod(.catmullRom)
                                
                                AreaMark(
                                    x: .value("Mes", item.month),
                                    y: .value("Ahorro", item.amount)
                                )
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Brand.Accent.positive.opacity(0.4), Brand.Accent.positive.opacity(0.05)],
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
                    
                    // Meta de ahorro
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Meta de Ahorro")
                            .font(.system(size: 18, weight: .semibold))
                        
                        VStack(spacing: 12) {
                            HStack {
                                Text("Objetivo: $\(Int(savingsGoal))")
                                    .font(.brandBody())
                                Spacer()
                                Text("\(Int(savingsProgress * 100))%")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(Brand.Accent.positive)
                            }
                            
                            GeometryReader { geometry in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Brand.Primary.gray.opacity(0.2))
                                        .frame(height: 20)
                                    
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(
                                            LinearGradient(
                                                colors: [Brand.Accent.positive, Brand.Accent.positive.opacity(0.7)],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .frame(width: geometry.size.width * savingsProgress, height: 20)
                                        .animation(.spring(), value: savingsProgress)
                                }
                            }
                            .frame(height: 20)
                            
                            HStack {
                                Text("Ahorro actual")
                                Spacer()
                                Text("Meta")
                            }
                            .font(.system(size: 11))
                            .foregroundColor(Brand.Primary.gray)
                        }
                        .padding()
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    
                    // Estadísticas
                    HStack(spacing: 16) {
                        StatCard(
                            title: "Ahorro Promedio",
                            value: "$\(Int(savingsData.map { $0.amount }.reduce(0, +) / Double(savingsData.count)))",
                            icon: "chart.line.uptrend.xyaxis",
                            color: Brand.Accent.positive
                        )
                        
                        StatCard(
                            title: "Meta Restante",
                            value: "$\(Int(max(savingsGoal - currentBalance, 0)))",
                            icon: "target",
                            color: Brand.Primary.red
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Proyección
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Proyección")
                            .font(.system(size: 18, weight: .semibold))
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "lightbulb.fill")
                                    .foregroundColor(Brand.Accent.warning)
                                Text("Al ritmo actual alcanzarás tu meta en:")
                                    .font(.brandBody())
                            }
                            
                            let monthsToGoal = calculateMonthsToGoal()
                            Text("\(monthsToGoal) meses")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(Brand.Primary.red)
                        }
                        .padding()
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .padding(.vertical, 20)
        }
        .background(Color(UIColor.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadSavingsData()
        }
    }
    
    private func loadSavingsData() async {
        // Simular carga de datos
        try? await Task.sleep(nanoseconds: 500_000_000)
        
        // TODO: Calcular datos reales desde el historial
        savingsData = [
            SavingsMonth(month: "Ene", amount: 3200),
            SavingsMonth(month: "Feb", amount: 3800),
            SavingsMonth(month: "Mar", amount: 4100),
            SavingsMonth(month: "Abr", amount: 3950),
            SavingsMonth(month: "May", amount: 4250),
            SavingsMonth(month: "Jun", amount: currentBalance)
        ]
        isLoading = false
    }
    
    private func calculateMonthsToGoal() -> Int {
        guard !savingsData.isEmpty else { return 0 }
        
        let avgSavings = savingsData.map { $0.amount }.reduce(0, +) / Double(savingsData.count)
        let remaining = max(savingsGoal - currentBalance, 0)
        
        if avgSavings <= 0 {
            return 0
        }
        
        return Int(ceil(remaining / (avgSavings * 0.1))) // Estimación conservadora
    }
}

struct SavingsMonth: Identifiable {
    let id = UUID()
    let month: String
    let amount: Double
}

#Preview {
    NavigationView {
        SavingsDashboardView()
            .environmentObject(SessionManager())
    }
}

