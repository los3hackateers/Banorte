//
//  GeminiAPIService.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import Foundation

class GeminiAPIService {
    static let shared = GeminiAPIService()
    
    private let baseURL = "https://api-banorte.onrender.com"
    
    private init() {}
    
    func fetchGeminiInsights(userId: Int) async throws -> GeminiInsightsResponse {
        guard let url = URL(string: "\(baseURL)/gemini_insights") else {
            throw GeminiAPIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = ["user_id": userId]
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw GeminiAPIError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            throw GeminiAPIError.serverError(httpResponse.statusCode)
        }
        
        let decoder = JSONDecoder()
        return try decoder.decode(GeminiInsightsResponse.self, from: data)
    }
}

enum GeminiAPIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(Int)
    case decodingError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid server response"
        case .serverError(let code):
            return "Server error with code: \(code)"
        case .decodingError:
            return "Failed to decode response"
        }
    }
}

