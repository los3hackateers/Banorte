//
//  Brand.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import Foundation
import SwiftUI

// MARK: - Brand Colors
struct Brand {
    
    // MARK: - Primary Colors (Principales)
    struct Primary {
        static let red = Color(hex: "#EB0029")      // Rojo Banorte
        static let gray = Color(hex: "#5B6670")     // Gris Banorte
        static let white = Color(hex: "#FFFFFF")    // Blanco
    }
    
    // MARK: - Additional Colors (Adicionales)
    struct Accent {
        static let link = Color(hex: "#EB0029")     // Enlaces/Links
        static let positive = Color(hex: "#6CC04A") // Positivo
        static let alert = Color(hex: "#FF671B")    // Alertas
        static let warning = Color(hex: "#FFA400")  // Avisos
    }
    
    // MARK: - Typography Sizes
    // Todas las tipografías son múltiplos de 5px según las guías de marca
    struct Typography {
        static let extraSmall: CGFloat = 10   // Mínimo para app (8px guideline, usando 10px)
        static let small: CGFloat = 15        // Mínimo para web
        static let medium: CGFloat = 20
        static let large: CGFloat = 25
        static let extraLarge: CGFloat = 30
        static let title: CGFloat = 35
        static let hero: CGFloat = 40
    }
}

// MARK: - Brand Typography Extensions
extension Font {
    /// Títulos principales - 35pt, bold
    /// Uso: .font(.brandTitle())
    static func brandTitle() -> Font {
        return .system(size: 35, weight: .bold, design: .rounded)
    }
    
    /// Subtítulos - 25pt, bold
    /// Uso: .font(.brandSubtitle())
    static func brandSubtitle() -> Font {
        return .system(size: 25, weight: .bold, design: .rounded)
    }
    
    /// Headers/Encabezados - 20pt, semibold
    /// Uso: .font(.brandHeader())
    static func brandHeader() -> Font {
        return .system(size: 20, weight: .semibold, design: .rounded)
    }
    
    /// Texto del cuerpo - 15pt, regular
    /// Uso: .font(.brandBody())
    static func brandBody() -> Font {
        return .system(size: 15, weight: .regular, design: .rounded)
    }
    
    /// Botones - 20pt, semibold
    /// Uso: .font(.brandButton())
    static func brandButton() -> Font {
        return .system(size: 20, weight: .semibold, design: .rounded)
    }
    
    /// Menús - 15pt, medium
    /// Uso: .font(.brandMenu())
    static func brandMenu() -> Font {
        return .system(size: 15, weight: .medium, design: .rounded)
    }
    
    /// Campos de texto - 15pt, regular
    /// Uso: .font(.brandTextField())
    static func brandTextField() -> Font {
        return .system(size: 15, weight: .regular, design: .rounded)
    }
    
    /// Caption/Texto pequeño - 12pt, regular
    /// Uso: .font(.brandCaption())
    static func brandCaption() -> Font {
        return .system(size: 12, weight: .regular, design: .rounded)
    }
}

// MARK: - Usage Examples
/*
 
 Ejemplos de uso en tus vistas:
 
 // COLORES
 Text("Hola")
     .foregroundColor(Brand.Primary.red)
 
 Button("Continuar") { }
     .background(Brand.Primary.red)
     .foregroundColor(Brand.Primary.white)
 
 // TIPOGRAFÍA
 Text("Título Principal")
     .font(.brandTitle())
     .foregroundColor(Brand.Primary.red)
 
 Text("Subtítulo")
     .font(.brandSubtitle())
 
 Text("Texto del cuerpo")
     .font(.brandBody())
 
 Button("Continuar") { }
     .font(.brandButton())
 
 */
