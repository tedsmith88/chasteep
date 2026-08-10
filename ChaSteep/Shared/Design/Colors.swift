//
//  Colors.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 13/06/2026.
//

import SwiftUI

extension Color {
    // MARK: - ChaSteep Palette
    static let warmSand    = Color(hex: "E8DCC8")
    static let deepLeaf    = Color(hex: "1D5C3C")
    static let teaAmber    = Color(hex: "C4956B")
    static let fogGray     = Color(hex: "A8A49E")
    static let softClay    = Color(hex: "D4C4B0")
    static let offWhite    = Color(hex: "F5F0E8")
    static let deepForest  = Color(hex: "0F3D28")
    static let mutedRed    = Color(hex: "B85C52")
}

// MARK: - Hex Initializer
extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)

        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8)  & 0xFF) / 255
        let b = Double(rgb         & 0xFF) / 255

        self.init(red: r, green: g, blue: b)
    }
}
