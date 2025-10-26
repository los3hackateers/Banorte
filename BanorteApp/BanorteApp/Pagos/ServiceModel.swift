//
//  ServiceModel.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import Foundation

enum ServiceCategory: String, CaseIterable {
    case todos = "Todos"
    case luzYGas = "Luz y gas"
    case agua = "Agua"
    case internetTVTelecom = "Internet, TV y teleco"
    case telefono = "Teléfono"
    case impuestos = "Impuestos"
    case otros = "Otros"
    
    // Map from API tipo_servicio to ServiceCategory
    static func fromTipoServicio(_ tipo: String) -> ServiceCategory {
        let tipoLower = tipo.lowercased()
        
        if tipoLower.contains("luz") || tipoLower.contains("gas") || tipoLower.contains("electricidad") {
            return .luzYGas
        } else if tipoLower.contains("agua") {
            return .agua
        } else if tipoLower.contains("internet") || tipoLower.contains("tv") || tipoLower.contains("telecom") {
            return .internetTVTelecom
        } else if tipoLower.contains("teléfono") || tipoLower.contains("telefono") {
            return .telefono
        } else if tipoLower.contains("impuesto") {
            return .impuestos
        } else {
            return .otros
        }
    }
}

struct Service: Identifiable, Equatable {
    let id = UUID()
    let servicioId: Int?
    let name: String
    let category: ServiceCategory
    let icon: String
    let iconColor: String
    
    static func == (lhs: Service, rhs: Service) -> Bool {
        lhs.id == rhs.id
    }
    
    // Create Service from API response
    static func fromAPIResponse(_ response: ServiceResponse) -> Service {
        let category = ServiceCategory.fromTipoServicio(response.tipo_servicio)
        let (icon, color) = getIconAndColor(for: response.tipo_servicio, provider: response.proveedor_servicio)
        
        return Service(
            servicioId: response.servicio_id,
            name: response.proveedor_servicio,
            category: category,
            icon: icon,
            iconColor: color
        )
    }
    
    // Get icon and color based on service type and provider
    private static func getIconAndColor(for tipo: String, provider: String) -> (String, String) {
        let tipoLower = tipo.lowercased()
        let providerLower = provider.lowercased()
        
        // Gas y Luz
        if tipoLower.contains("gas") {
            return ("flame.fill", "#FF9500")
        } else if tipoLower.contains("luz") || tipoLower.contains("electricidad") {
            return ("bolt.fill", "#34C759")
        }
        
        // Agua
        if tipoLower.contains("agua") {
            return ("drop.fill", "#007AFF")
        }
        
        // Internet/TV
        if tipoLower.contains("internet") || tipoLower.contains("tv") || tipoLower.contains("telecom") {
            if providerLower.contains("telmex") {
                return ("antenna.radiowaves.left.and.right", "#007AFF")
            } else if providerLower.contains("sky") {
                return ("tv.fill", "#007AFF")
            } else if providerLower.contains("izzi") {
                return ("tv.fill", "#FF2D55")
            } else {
                return ("globe", "#5856D6")
            }
        }
        
        // Teléfono
        if tipoLower.contains("teléfono") || tipoLower.contains("telefono") {
            return ("phone.fill", "#0BB66A")
        }
        
        // Impuestos
        if tipoLower.contains("impuesto") {
            return ("doc.text.fill", "#EB0029")
        }
        
        // Otros
        if providerLower.contains("netflix") {
            return ("play.tv.fill", "#E50914")
        } else if providerLower.contains("spotify") {
            return ("music.note", "#1DB954")
        }
        
        // Default
        return ("doc.text.fill", "#5856D6")
    }
    
    static let sampleServices: [Service] = [
        // Luz y Gas
        Service(servicioId: nil, name: "CFE", category: .luzYGas, icon: "bolt.fill", iconColor: "#34C759"),
        Service(servicioId: nil, name: "Gas Natural de México", category: .luzYGas, icon: "flame.fill", iconColor: "#FF9500"),
        Service(servicioId: nil, name: "Gas LP", category: .luzYGas, icon: "fuelpump.fill", iconColor: "#5856D6"),
        
        // Agua
        Service(servicioId: nil, name: "AyDM - Agua y Drenaje Monterrey", category: .agua, icon: "drop.fill", iconColor: "#007AFF"),
        Service(servicioId: nil, name: "SAPAL", category: .agua, icon: "drop.fill", iconColor: "#5AC8FA"),
        Service(servicioId: nil, name: "SIMAPAG", category: .agua, icon: "drop.fill", iconColor: "#0066CC"),
        
        // Internet, TV y Teleco
        Service(servicioId: nil, name: "Totalplay", category: .internetTVTelecom, icon: "globe", iconColor: "#FF9500"),
        Service(servicioId: nil, name: "Megacable", category: .internetTVTelecom, icon: "tv.fill", iconColor: "#5856D6"),
        Service(servicioId: nil, name: "Izzi", category: .internetTVTelecom, icon: "tv.fill", iconColor: "#FF2D55"),
        Service(servicioId: nil, name: "Sky", category: .internetTVTelecom, icon: "tv.fill", iconColor: "#007AFF"),
        Service(servicioId: nil, name: "Telmex", category: .internetTVTelecom, icon: "antenna.radiowaves.left.and.right", iconColor: "#007AFF"),
        Service(servicioId: nil, name: "VeTV", category: .internetTVTelecom, icon: "tv.fill", iconColor: "#34C759"),
        Service(servicioId: nil, name: "CableMás", category: .internetTVTelecom, icon: "tv.fill", iconColor: "#5856D6"),
        
        // Teléfono
        Service(servicioId: nil, name: "Movistar", category: .telefono, icon: "phone.fill", iconColor: "#0BB66A"),
        Service(servicioId: nil, name: "AT&T", category: .telefono, icon: "phone.fill", iconColor: "#00A8E6"),
        Service(servicioId: nil, name: "Telcel", category: .telefono, icon: "phone.fill", iconColor: "#0BB66A"),
        
        // Impuestos
        Service(servicioId: nil, name: "SAT - Impuestos", category: .impuestos, icon: "doc.text.fill", iconColor: "#EB0029"),
        Service(servicioId: nil, name: "Predial", category: .impuestos, icon: "house.fill", iconColor: "#5856D6"),
        
        // Otros
        Service(servicioId: nil, name: "Netflix", category: .otros, icon: "play.tv.fill", iconColor: "#E50914"),
        Service(servicioId: nil, name: "Spotify", category: .otros, icon: "music.note", iconColor: "#1DB954"),
    ]
}

