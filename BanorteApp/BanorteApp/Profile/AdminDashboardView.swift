//
//  AdminDashboardView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 26/10/25.
//

import SwiftUI
import Charts

struct AdminDashboardView: View {
    @EnvironmentObject var session: SessionManager
    @State private var users: [UserListResponse] = []
    @State private var selectedUser: UserListResponse?
    @State private var isLoading = true

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Panel de Administración")
                            .font(.system(size: 28, weight: .bold))
                        Text("Selecciona un usuario para ver sus datos")
                            .font(.brandCaption())
                            .foregroundColor(Brand.Primary.gray)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 20)

                    if isLoading {
                        ProgressView()
                            .padding()
                    } else {
                        VStack(spacing: 12) {
                            ForEach(users) { user in
                                Button(action: {
                                    selectedUser = user
                                }) {
                                    UserRow(user: user, isSelected: selectedUser?.id_usuario == user.id_usuario)
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        if let selectedUser = selectedUser {
                            VStack(spacing: 24) {
                                Text("Dashboards de \(selectedUser.nombre)")
                                    .font(.system(size: 22, weight: .bold))
                                    .padding(.top, 20)

                                ExpensesDashboardCard(userId: selectedUser.id_usuario)

                                ReceiptsDashboardCard(userId: selectedUser.id_usuario)

                                SavingsDashboardCard(userId: selectedUser.id_usuario)

                                HStack(spacing: 12) {
                                    ConsumptionDashboardCard(userId: selectedUser.id_usuario, type: .electricity)

                                    ConsumptionDashboardCard(userId: selectedUser.id_usuario, type: .water)
                                }
                            }
                            .padding(.horizontal, 20)
                        }

                        Button(action: {
                            session.logout()
                        }) {
                            HStack {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                    .font(.system(size: 18))
                                Text("Cerrar Sesión")
                                    .font(.brandButton())
                            }
                            .foregroundColor(Brand.Primary.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(Brand.Primary.red)
                            .cornerRadius(12)
                            .shadow(color: Brand.Primary.red.opacity(0.3), radius: 5, x: 0, y: 2)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .padding(.bottom, 30)
                    }
                }
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
        }
        .task {
            await loadUsers()
        }
    }

    private func loadUsers() async {
        do {
            users = try await APIService.shared.getAllUsers()
            isLoading = false
        } catch {
            print("Error loading users: \(error.localizedDescription)")
            isLoading = false
        }
    }
}

struct UserRow: View {
    let user: UserListResponse
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            Brand.Primary.gray.opacity(0.3),
                            Brand.Primary.red.opacity(0.8)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.white)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(user.nombre)
                    .font(.system(size: 16, weight: .semibold))
                Text(user.email)
                    .font(.system(size: 13))
                    .foregroundColor(Brand.Primary.gray)
            }

            Spacer()

            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(Brand.Primary.red)
            }
        }
        .padding()
        .background(isSelected ? Brand.Primary.red.opacity(0.1) : Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isSelected ? Brand.Primary.red : Color.clear, lineWidth: 2)
        )
    }
}

struct ExpensesDashboardCard: View {
    let userId: Int
    @State private var monthlyData: [MonthlyExpense] = []
    @State private var isLoading = true

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Gastos del Mes")
                .font(.system(size: 18, weight: .semibold))

            if isLoading {
                ProgressView()
                    .frame(height: 200)
            } else if !monthlyData.isEmpty {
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
                .frame(height: 200)
            } else {
                Text("Sin datos de gastos")
                    .foregroundColor(Brand.Primary.gray)
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding()
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .task {
            await loadExpenses()
        }
    }

    private func loadExpenses() async {
        try? await Task.sleep(nanoseconds: 300_000_000)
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

struct ReceiptsDashboardCard: View {
    let userId: Int
    @State private var totalReceipts = 15
    @State private var paidReceipts = 12
    @State private var pendingReceipts = 3
    @State private var isLoading = true

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recibos Escaneados")
                .font(.system(size: 18, weight: .semibold))

            if isLoading {
                ProgressView()
                    .frame(height: 200)
            } else {
                Chart {
                    SectorMark(
                        angle: .value("Pagados", paidReceipts),
                        innerRadius: .ratio(0.5),
                        angularInset: 1.5
                    )
                    .foregroundStyle(Brand.Accent.positive)
                    .cornerRadius(4)

                    SectorMark(
                        angle: .value("Pendientes", pendingReceipts),
                        innerRadius: .ratio(0.5),
                        angularInset: 1.5
                    )
                    .foregroundStyle(Brand.Accent.alert)
                    .cornerRadius(4)
                }
                .frame(height: 200)

                HStack(spacing: 32) {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Brand.Accent.positive)
                            .frame(width: 12, height: 12)
                        Text("Pagados: \(paidReceipts)")
                            .font(.brandCaption())
                    }

                    HStack(spacing: 8) {
                        Circle()
                            .fill(Brand.Accent.alert)
                            .frame(width: 12, height: 12)
                        Text("Pendientes: \(pendingReceipts)")
                            .font(.brandCaption())
                    }
                }
            }
        }
        .padding()
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .task {
            await loadReceipts()
        }
    }

    private func loadReceipts() async {
        try? await Task.sleep(nanoseconds: 300_000_000)
        isLoading = false
    }
}

struct SavingsDashboardCard: View {
    let userId: Int
    @State private var savingsAmount: Double = 4130.50
    @State private var savingsData: [SavingsMonth] = []
    @State private var isLoading = true

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ahorro este Mes")
                .font(.system(size: 18, weight: .semibold))

            if isLoading {
                ProgressView()
                    .frame(height: 200)
            } else {
                Text(String(format: "$%.2f", savingsAmount))
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(Brand.Primary.red)

                if !savingsData.isEmpty {
                    Chart {
                        ForEach(savingsData) { item in
                            LineMark(
                                x: .value("Mes", item.month),
                                y: .value("Ahorro", item.amount)
                            )
                            .foregroundStyle(Brand.Accent.positive)
                            .lineStyle(StrokeStyle(lineWidth: 3))
                            .interpolationMethod(.catmullRom)
                        }
                    }
                    .chartYAxis {
                        AxisMarks(position: .leading)
                    }
                    .frame(height: 150)
                }
            }
        }
        .padding()
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .task {
            await loadSavings()
        }
    }

    private func loadSavings() async {
        try? await Task.sleep(nanoseconds: 300_000_000)
        savingsData = [
            SavingsMonth(month: "Ene", amount: 3200),
            SavingsMonth(month: "Feb", amount: 3800),
            SavingsMonth(month: "Mar", amount: 4100),
            SavingsMonth(month: "Abr", amount: 3950),
            SavingsMonth(month: "May", amount: 4250),
            SavingsMonth(month: "Jun", amount: savingsAmount)
        ]
        isLoading = false
    }
}

struct ConsumptionDashboardCard: View {
    let userId: Int
    let type: ReceiptType
    @State private var consumptionValue = "280 kWh"
    @State private var isLoading = true

    var typeColor: Color {
        switch type {
        case .electricity:
            return Brand.Accent.warning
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
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: type.icon)
                    .foregroundColor(typeColor)
                Text(type.rawValue)
                    .font(.system(size: 16, weight: .semibold))
            }

            if isLoading {
                ProgressView()
                    .frame(height: 60)
            } else {
                Text(consumptionValue)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(typeColor)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .task {
            await loadConsumption()
        }
    }

    private func loadConsumption() async {
        try? await Task.sleep(nanoseconds: 300_000_000)
        if type == .water {
            consumptionValue = "18 m³"
        }
        isLoading = false
    }
}

#Preview {
    AdminDashboardView()
        .environmentObject(SessionManager())
}

