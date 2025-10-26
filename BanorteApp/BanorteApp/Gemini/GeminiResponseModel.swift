//
//  GeminiResponseModel.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import Foundation

struct GeminiInsightsResponse: Codable {
    let insights: [String]
    let recommendations: [String]
    let reward: String?
    
    enum CodingKeys: String, CodingKey {
        case insights
        case recommendations
        case reward
    }
}

