//
//  GeminiView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import SwiftUI

struct GeminiView: View {
    @StateObject private var viewModel = GeminiViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                if viewModel.isLoading {
                    VStack(spacing: 16) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: Brand.Primary.red))
                        Text("Generando insights...")
                            .font(.brandBody())
                            .foregroundColor(.secondary)
                    }
                } else if let response = viewModel.response {
                    ScrollView {
                        VStack(spacing: 24) {
                            if !response.recommendations.isEmpty {
                                RecommendationsSection(recommendations: response.recommendations)
                            }
                            
                            if !response.insights.isEmpty {
                                InsightsSection(insights: response.insights)
                            }
                            
                            if let reward = response.reward, !reward.isEmpty {
                                RewardSection(reward: reward)
                            }
                            
                            if response.insights.isEmpty && response.recommendations.isEmpty && response.reward == nil {
                                EmptyStateView()
                            }
                        }
                        .padding()
                    }
                    .refreshable {
                        await viewModel.loadInsights()
                    }
                } else if viewModel.errorMessage != nil {
                    ErrorView(
                        message: viewModel.errorMessage ?? "Error desconocido",
                        onRetry: {
                            Task {
                                await viewModel.loadInsights()
                            }
                        }
                    )
                } else {
                    EmptyStateView()
                }
            }
            .navigationTitle("Insights Gemini")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        Task {
                            await viewModel.loadInsights()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(Brand.Primary.red)
                    }
                }
            }
        }
        .task {
            await viewModel.loadInsights()
        }
    }
}

struct RecommendationsSection: View {
    let recommendations: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recomendaciones")
                .font(.brandHeader())
                .foregroundColor(Brand.Primary.red)
            
            ForEach(recommendations.indices, id: \.self) { index in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(index + 1)")
                        .font(.brandBody())
                        .foregroundColor(Brand.Primary.white)
                        .frame(width: 28, height: 28)
                        .background(Brand.Primary.red)
                        .clipShape(Circle())
                    
                    Text(recommendations[index])
                        .font(.brandBody())
                        .foregroundColor(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
        }
    }
}

struct InsightsSection: View {
    let insights: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Insights")
                .font(.brandHeader())
                .foregroundColor(Brand.Primary.red)
            
            ForEach(insights.indices, id: \.self) { index in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(Brand.Primary.red)
                        .frame(width: 28)
                    
                    Text(insights[index])
                        .font(.brandBody())
                        .foregroundColor(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
        }
    }
}

struct RewardSection: View {
    let reward: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "gift.fill")
                    .foregroundColor(Brand.Primary.red)
                
                Text("Recompensa")
                    .font(.brandHeader())
                    .foregroundColor(Brand.Primary.red)
            }
            
            HStack {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                
                Text(reward)
                    .font(.brandBody())
                    .foregroundColor(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding()
            .background(
                LinearGradient(
                    colors: [Brand.Primary.red.opacity(0.1), Brand.Primary.red.opacity(0.05)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Brand.Primary.red.opacity(0.3), lineWidth: 2)
            )
        }
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "sparkles")
                .font(.system(size: 60))
                .foregroundColor(Brand.Primary.red.opacity(0.5))
            
            Text("No hay insights disponibles")
                .font(.brandHeader())
                .foregroundColor(.secondary)
            
            Text("Intenta refrescar o contacta soporte")
                .font(.brandCaption())
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ErrorView: View {
    let message: String
    let onRetry: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            
            Text("Error")
                .font(.brandHeader())
                .foregroundColor(.primary)
            
            Text(message)
                .font(.brandBody())
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: onRetry) {
                Text("Reintentar")
                    .font(.brandButton())
                    .foregroundColor(Brand.Primary.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 12)
                    .background(Brand.Primary.red)
                    .cornerRadius(12)
            }
        }
    }
}

#Preview {
    GeminiView()
}
