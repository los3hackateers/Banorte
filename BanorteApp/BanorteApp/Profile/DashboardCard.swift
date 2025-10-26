//
//  DashboardCard.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import SwiftUI

struct DashboardCard<Destination: View>: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let subtitle: String
    let destination: () -> Destination
    
    var body: some View {
        NavigationLink(destination: destination) {
            HStack(spacing: 16) {
                // Ícono
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: icon)
                        .font(.system(size: 22))
                        .foregroundColor(color)
                }
                
                // Contenido
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.brandCaption())
                        .foregroundColor(Brand.Primary.gray)
                    
                    Text(value)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(Color(UIColor.label))
                    
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundColor(Brand.Primary.gray)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Brand.Primary.gray.opacity(0.5))
            }
            .padding(16)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
            .padding(.horizontal, 20)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    NavigationView {
        DashboardCard(
            title: "Gastos del Mes",
            value: "$8,320.00",
            icon: "chart.line.uptrend.xyaxis",
            color: Brand.Accent.alert,
            subtitle: "+12% vs mes anterior"
        ) {
            Text("Dashboard de Gastos")
        }
    }
}

