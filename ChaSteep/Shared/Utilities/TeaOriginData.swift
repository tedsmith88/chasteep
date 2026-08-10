//
//  TeaOriginData.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 08/07/2026.
//

import Foundation

enum TeaOriginData {
    static let countries: [String: [String]] = [
        "China": ["Wuyi Mountains", "Fujian", "Yunnan", "Zhejiang", "Anhui", "Hunan", "Sichuan", "Guangdong"],
        "Japan": ["Uji", "Shizuoka", "Kagoshima", "Kyoto"],
        "Taiwan": ["Alishan", "Nantou"],
        "India": ["Darjeeling", "Assam", "Nilgiri"],
        "Sri Lanka": ["Nuwara Eliya"],
        "Nepal": ["Ilam"],
        "Kenya": [],
        "Turkey": ["Rize"],
        "Georgia": [],
        "Vietnam": [],
        "Indonesia": ["Java"]
    ]

    static var countryNames: [String] {
        countries.keys.sorted()
    }

    static func regions(for country: String) -> [String] {
        countries[country] ?? []
    }
}
