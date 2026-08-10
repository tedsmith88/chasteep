//
//  WidgetDataStore.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 11/07/2026.
//

import Foundation

struct ChaSteepWidgetData: Codable {
    var currentStreak: Int
    var totalSessions: Int
    var lastTeaName: String
    var lastBrewedDate: Date?
}

enum WidgetDataStore {
    static let suiteName = "group.com.foverchenko.ChaSteep"
    static let key = "chasteep.widgetData"

    static func save(_ data: ChaSteepWidgetData) {
        guard let defaults = UserDefaults(suiteName: suiteName) else { return }
        if let encoded = try? JSONEncoder().encode(data) {
            defaults.set(encoded, forKey: key)
        }
    }

    static func load() -> ChaSteepWidgetData {
        guard let defaults = UserDefaults(suiteName: suiteName),
              let raw = defaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode(ChaSteepWidgetData.self, from: raw)
        else {
            return ChaSteepWidgetData(currentStreak: 0, totalSessions: 0, lastTeaName: "", lastBrewedDate: nil)
        }
        return decoded
    }
}
