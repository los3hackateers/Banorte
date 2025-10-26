//
//  ScannerOverlayView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import SwiftUI

struct ScannerOverlayView: View {
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.opacity(0.5)
                    .edgesIgnoringSafeArea(.all)
                VStack {
                    Spacer()
                    ZStack {
                        Rectangle()
                            .fill(Color.clear)
                            .frame(width: geometry.size.width * 0.85, height: geometry.size.height * 0.65)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Brand.Primary.red.opacity(0.3), lineWidth: 1)
                            )
                            .overlay(
                                ZStack {
                                    CornerBracket(corner: .topLeft)
                                    CornerBracket(corner: .topRight)
                                    CornerBracket(corner: .bottomLeft)
                                    CornerBracket(corner: .bottomRight)
                                }
                            )
                    }
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "doc.text.viewfinder")
                            .font(.system(size: 40))
                            .foregroundColor(Brand.Primary.white)
                        Text("Posiciona el recibo dentro del marco")
                            .font(.brandBody())
                            .fontWeight(.semibold)
                            .foregroundColor(Brand.Primary.white)
                            .multilineTextAlignment(.center)
                        Text("Asegúrate de que el texto sea legible")
                            .font(.brandCaption())
                            .foregroundColor(Brand.Primary.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 80)
                }
            }
        }
        .allowsHitTesting(false)
    }
}

struct CornerBracket: View {
    enum Corner {
        case topLeft, topRight, bottomLeft, bottomRight
    }
    let corner: Corner
    let length: CGFloat = 40
    let thickness: CGFloat = 4
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                switch corner {
                case .topLeft:
                    VStack(spacing: 0) {
                        HStack(spacing: 0) {
                            Rectangle()
                                .fill(Brand.Primary.red)
                                .frame(width: length, height: thickness)
                            Spacer()
                        }
                        HStack(spacing: 0) {
                            Rectangle()
                                .fill(Brand.Primary.red)
                                .frame(width: thickness, height: length)
                            Spacer()
                        }
                        Spacer()
                    }
                case .topRight:
                    VStack(spacing: 0) {
                        HStack(spacing: 0) {
                            Spacer()
                            Rectangle()
                                .fill(Brand.Primary.red)
                                .frame(width: length, height: thickness)
                        }
                        HStack(spacing: 0) {
                            Spacer()
                            Rectangle()
                                .fill(Brand.Primary.red)
                                .frame(width: thickness, height: length)
                        }
                        Spacer()
                    }
                case .bottomLeft:
                    VStack(spacing: 0) {
                        Spacer()
                        HStack(spacing: 0) {
                            Rectangle()
                                .fill(Brand.Primary.red)
                                .frame(width: thickness, height: length)
                            Spacer()
                        }
                        HStack(spacing: 0) {
                            Rectangle()
                                .fill(Brand.Primary.red)
                                .frame(width: length, height: thickness)
                            Spacer()
                        }
                    }
                case .bottomRight:
                    VStack(spacing: 0) {
                        Spacer()
                        HStack(spacing: 0) {
                            Spacer()
                            Rectangle()
                                .fill(Brand.Primary.red)
                                .frame(width: thickness, height: length)
                        }
                        HStack(spacing: 0) {
                            Spacer()
                            Rectangle()
                                .fill(Brand.Primary.red)
                                .frame(width: length, height: thickness)
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    ZStack {
        Color.gray
        ScannerOverlayView()
    }
}

