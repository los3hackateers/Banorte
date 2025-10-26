//
//  ConsumptionMiniCard.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import SwiftUI

struct ConsumptionMiniCard<Destination: View>: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let destination: () -> Destination
    
    var body: some View {
        NavigationLink(destination: destination) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 45, height: 45)
                    
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundColor(color)
                }
                
                VStack(spacing: 4) {
                    Text(title)
                        .font(.system(size: 11))
                        .foregroundColor(Brand.Primary.gray)
                    
                    Text(value)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(Color(UIColor.label))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    NavigationView {
        HStack(spacing: 12) {
            ConsumptionMiniCard(
                title: "Electricidad",
                value: "280 kWh",
                icon: "bolt.fill",
                color: Brand.Accent.warning
            ) {
                Text("Dashboard de Electricidad")
            }
            
            ConsumptionMiniCard(
                title: "Agua",
                value: "18 m³",
                icon: "drop.fill",
                color: .blue
            ) {
                Text("Dashboard de Agua")
            }
        }
        .padding()
    }
}

