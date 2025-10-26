//
//  ServiceModel.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import Foundation

enum ServiceCategory: String, CaseIterable {
    case todos = "Todos"
    case destacados = "Destacados"
    case luzYGas = "Luz y gas"
    case agua = "Agua"
    case internetTVTelecom = "Internet, TV y teleco"
    case telefono = "Teléfono"
    case impuestos = "Impuestos"
    case otros = "Otros"
}

struct Service: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let category: ServiceCategory
    let icon: String
    let iconColor: String
    
    static func == (lhs: Service, rhs: Service) -> Bool {
        lhs.id == rhs.id
    }
    
    static let sampleServices: [Service] = [
        // Luz y Gas
        Service(name: "CFE", category: .luzYGas, icon: "bolt.fill", iconColor: "#34C759"),
        Service(name: "Gas Natural de México", category: .luzYGas, icon: "flame.fill", iconColor: "#FF9500"),
        Service(name: "Gas LP", category: .luzYGas, icon: "fuelpump.fill", iconColor: "#5856D6"),
        
        // Agua
        Service(name: "AyDM - Agua y Drenaje Monterrey", category: .agua, icon: "drop.fill", iconColor: "#007AFF"),
        Service(name: "SAPAL", category: .agua, icon: "drop.fill", iconColor: "#5AC8FA"),
        Service(name: "SIMAPAG", category: .agua, icon: "drop.fill", iconColor: "#0066CC"),
        
        // Internet, TV y Teleco
        Service(name: "Totalplay", category: .internetTVTelecom, icon: "globe", iconColor: "#FF9500"),
        Service(name: "Megacable", category: .internetTVTelecom, icon: "tv.fill", iconColor: "#5856D6"),
        Service(name: "Izzi", category: .internetTVTelecom, icon: "tv.fill", iconColor: "#FF2D55"),
        Service(name: "Sky", category: .internetTVTelecom, icon: "tv.fill", iconColor: "#007AFF"),
        Service(name: "Telmex", category: .internetTVTelecom, icon: "antenna.radiowaves.left.and.right", iconColor: "#007AFF"),
        Service(name: "VeTV", category: .internetTVTelecom, icon: "tv.fill", iconColor: "#34C759"),
        Service(name: "CableMás", category: .internetTVTelecom, icon: "tv.fill", iconColor: "#5856D6"),
        
        // Teléfono
        Service(name: "Movistar", category: .telefono, icon: "phone.fill", iconColor: "#0BB66A"),
        Service(name: "AT&T", category: .telefono, icon: "phone.fill", iconColor: "#00A8E6"),
        Service(name: "Telcel", category: .telefono, icon: "phone.fill", iconColor: "#0BB66A"),
        
        // Impuestos
        Service(name: "SAT - Impuestos", category: .impuestos, icon: "doc.text.fill", iconColor: "#EB0029"),
        Service(name: "Predial", category: .impuestos, icon: "house.fill", iconColor: "#5856D6"),
        
        // Otros
        Service(name: "Netflix", category: .otros, icon: "play.tv.fill", iconColor: "#E50914"),
        Service(name: "Spotify", category: .otros, icon: "music.note", iconColor: "#1DB954"),
    ]
}

