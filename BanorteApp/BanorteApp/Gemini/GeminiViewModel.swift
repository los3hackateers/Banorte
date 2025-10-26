//
//  GeminiViewModel.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class GeminiViewModel: ObservableObject {
    @Published var response: GeminiInsightsResponse?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let apiService = GeminiAPIService.shared
    
    func loadInsights() async {
        isLoading = true
        errorMessage = nil
        
        // TODO: Replace with actual user_id from SessionManager
        let userId = 1
        
        do {
            let result = try await apiService.fetchGeminiInsights(userId: userId)
            response = result
        } catch {
            errorMessage = error.localizedDescription
            print("Error loading insights: \(error)")
        }
        
        isLoading = false
    }
}

