//
//  StatCard.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 26/10/25.
//

import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
                Spacer()
            }
            
            Text(value)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Color(UIColor.label))
            
            Text(title)
                .font(.brandCaption())
                .foregroundColor(Brand.Primary.gray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    HStack(spacing: 16) {
        StatCard(
            title: "Promedio Mensual",
            value: "$8,320",
            icon: "chart.bar.fill",
            color: Brand.Primary.red
        )
        
        StatCard(
            title: "Total Anual",
            value: "$99,840",
            icon: "calendar.badge.exclamationmark",
            color: Brand.Accent.alert
        )
    }
    .padding()
}

