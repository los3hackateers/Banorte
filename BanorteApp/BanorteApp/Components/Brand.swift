//
//  Brand.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import Foundation
import SwiftUI

struct Brand {
    struct Primary {
        static let red = Color(hex: "#EB0029")
        static let gray = Color(hex: "#5B6670")
        static let white = Color(hex: "#FFFFFF")
    }
    struct Accent {
        static let link = Color(hex: "#EB0029")
        static let positive = Color(hex: "#6CC04A")
        static let alert = Color(hex: "#FF671B")
        static let warning = Color(hex: "#FFA400")
    }
    struct Typography {
        static let extraSmall: CGFloat = 10
        static let small: CGFloat = 15
        static let medium: CGFloat = 20
        static let large: CGFloat = 25
        static let extraLarge: CGFloat = 30
        static let title: CGFloat = 35
        static let hero: CGFloat = 40
    }
}

extension Font {
    static func brandTitle() -> Font {
        return .system(size: 35, weight: .bold, design: .rounded)
    }
    static func brandSubtitle() -> Font {
        return .system(size: 25, weight: .bold, design: .rounded)
    }
    static func brandHeader() -> Font {
        return .system(size: 20, weight: .semibold, design: .rounded)
    }
    static func brandBody() -> Font {
        return .system(size: 15, weight: .regular, design: .rounded)
    }
    static func brandButton() -> Font {
        return .system(size: 20, weight: .semibold, design: .rounded)
    }
    static func brandMenu() -> Font {
        return .system(size: 15, weight: .medium, design: .rounded)
    }
    static func brandTextField() -> Font {
        return .system(size: 15, weight: .regular, design: .rounded)
    }
    static func brandCaption() -> Font {
        return .system(size: 12, weight: .regular, design: .rounded)
    }
}

/*
 Ejemplos de uso en tus vistas:
 Text("Hola")
     .foregroundColor(Brand.Primary.red)
 Button("Continuar") { }
     .background(Brand.Primary.red)
     .foregroundColor(Brand.Primary.white)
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
