//
//  Models.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 12/06/2026.
//

import SwiftData
import Foundation

// MARK: - Enums

enum TeaType: String, Codable, CaseIterable {
    case blackTea    = "Black Tea"
    case greenTea    = "Green Tea"
    case whiteTea    = "White Tea"
    case oolongTea   = "Oolong Tea"
    case puerTea     = "Pu-er Tea"
    case herbal      = "Herbal"
    case yerbaMate   = "Yerba Mate"
    case other       = "Other"
}

enum BrewMethod: String, Codable, CaseIterable {
    case gongfu   = "Gongfu"
    case japanese = "Japanese"
    case western  = "Western"
    case yerbaMate = "Yerba Mate"
    case turkish  = "Turkish"
    case custom   = "Custom"
}

enum FlavorTag: String, Codable, CaseIterable {
    case mineralMarine     = "Mineral & Marine"
    case vegetalHerbaceous = "Vegetal & Herbaceous"
    case fruityBerry       = "Fruity & Berry"
    case driedFruit        = "Dried Fruit"
    case floral            = "Floral"
    case sweetCreamy       = "Sweet & Creamy"
    case grainBakery       = "Grain & Bakery"
    case nutty             = "Nutty"
    case spicy             = "Spicy"
    case woody             = "Woody"
    case earthy            = "Earthy"
    case roastedSmoky      = "Roasted & Smoky"
}

struct FlavorProfile: Codable, Hashable {
    var tag: FlavorTag
    var intensity: Int  // 0–3
}

// MARK: - Supporting Models

@Model
final class TeaEquipment {
    @Attribute(.unique) var id: String
    var name: String
    var volumeML: Int
    var desc: String
    var isPreset: Bool
    var createdAt: Date

    init(name: String, volumeML: Int, desc: String, isPreset: Bool = false) {
        self.id = UUID().uuidString
        self.name = name
        self.volumeML = volumeML
        self.desc = desc
        self.isPreset = isPreset
        self.createdAt = Date()
    }
}

@Model
final class Steep {
    @Attribute(.unique) var id: String
    var index: Int
    var durationSeconds: Int
    var notes: String

    init(index: Int, durationSeconds: Int, notes: String = "") {
        self.id = UUID().uuidString
        self.index = index
        self.durationSeconds = durationSeconds
        self.notes = notes
    }
}

@Model
final class TeaOrigin {
    @Attribute(.unique) var id: String
    var country: String
    var region: String
    var harvestYear: Int?
    var harvestSeason: String

    init(country: String, region: String = "", harvestYear: Int? = nil, harvestSeason: String = "") {
        self.id = UUID().uuidString
        self.country = country
        self.region = region
        self.harvestYear = harvestYear
        self.harvestSeason = harvestSeason
    }
}

// MARK: - Core Model

@Model
final class TeaSession {
    @Attribute(.unique) var id: String
    var dateCreated: Date
    var isRitualMode: Bool

    // Tea details
    var teaName: String
    var teaType: TeaType
    var origin: TeaOrigin?

    // Brew parameters
    var brewMethod: BrewMethod
    var equipment: TeaEquipment?
    var waterTemperatureCelsius: Int
    var waterML: Int
    var teaWeightG: Double

    // Steeps
    @Relationship(deleteRule: .cascade) var steeps: [Steep]

    // Post-session
    var rating: Int                        // 0–5
    var flavorMemory: [FlavorProfile]      // rose chart data
    var flavorCaptured: Bool               // false = user skipped
    var photo: Data?
    var notes: String

    init(
        teaName: String,
        teaType: TeaType = .oolongTea,
        brewMethod: BrewMethod = .gongfu,
        waterTemperatureCelsius: Int = 95,
        waterML: Int = 120,
        teaWeightG: Double = 5.0,
        isRitualMode: Bool = false
    ) {
        self.id = UUID().uuidString
        self.dateCreated = Date()
        self.teaName = teaName
        self.teaType = teaType
        self.brewMethod = brewMethod
        self.waterTemperatureCelsius = waterTemperatureCelsius
        self.waterML = waterML
        self.teaWeightG = teaWeightG
        self.isRitualMode = isRitualMode
        self.steeps = []
        self.rating = 0
        self.flavorMemory = []
        self.flavorCaptured = false
        self.notes = ""
    }
}

// MARK: - Community Brew

@Model
final class CommunityBrew {
    @Attribute(.unique) var id: String
    var title: String
    var desc: String
    var teaName: String
    var teaType: TeaType
    var brewMethod: BrewMethod
    var waterTemperatureCelsius: Int
    var waterML: Int
    var recommendedVessel: String = ""
    var teaWeightG: Double
    @Relationship(deleteRule: .cascade) var steeps: [Steep]

    init(title: String, desc: String, teaName: String, teaType: TeaType,
         brewMethod: BrewMethod, waterTemperatureCelsius: Int,
         waterML: Int, teaWeightG: Double) {
        self.id = UUID().uuidString
        self.title = title
        self.desc = desc
        self.teaName = teaName
        self.teaType = teaType
        self.brewMethod = brewMethod
        self.waterTemperatureCelsius = waterTemperatureCelsius
        self.waterML = waterML
        self.teaWeightG = teaWeightG
        self.steeps = []
    }
}

// MARK: - Equipment Presets
extension TeaEquipment {
    static var presetEquipment: [TeaEquipment] {
        [
            TeaEquipment(name: "Gaiwan", volumeML: 120,
                desc: "Traditional lid and bowl for precise control.", isPreset: true),
            TeaEquipment(name: "Kyusu", volumeML: 200,
                desc: "Side-handled teapot ideal for Japanese greens.", isPreset: true),
            TeaEquipment(name: "Yixing Teapot", volumeML: 150,
                desc: "Unglazed clay that absorbs flavor over time.", isPreset: true),
            TeaEquipment(name: "Glass Cup", volumeML: 250,
                desc: "Simple brewing vessel for full leaf visibility.", isPreset: true)
        ]
    }
}

// MARK: - Community Brew Templates
extension CommunityBrew {
    var steepDrafts: [SteepDraft] {
        steeps.enumerated().map { index, steep in
            SteepDraft(index: steep.index, durationSeconds: steep.durationSeconds)
        }
    }

    static var templates: [CommunityBrew] {
        let gongfu = CommunityBrew(
            title: "Classic Gongfu",
            desc: "A timeless approach to oolong brewing.",
            teaName: "Da Hong Pao",
            teaType: .oolongTea,
            brewMethod: .gongfu,
            waterTemperatureCelsius: 95,
            waterML: 120,
            teaWeightG: 5.0
        )
        gongfu.recommendedVessel = "Gaiwan"

        let sencha = CommunityBrew(
            title: "Morning Sencha",
            desc: "Smooth green tea with careful temperature.",
            teaName: "Sencha",
            teaType: .greenTea,
            brewMethod: .japanese,
            waterTemperatureCelsius: 70,
            waterML: 200,
            teaWeightG: 4.0
        )
        sencha.recommendedVessel = "Kyusu"

        let whitePeony = CommunityBrew(
            title: "Aged White Peony",
            desc: "Delicate and floral, perfect for afternoon.",
            teaName: "Bai Mu Dan",
            teaType: .whiteTea,
            brewMethod: .western,
            waterTemperatureCelsius: 85,
            waterML: 250,
            teaWeightG: 3.0
        )
        whitePeony.recommendedVessel = "Glass Cup"

        let puer = CommunityBrew(
            title: "Shu Puer Ritual",
            desc: "Earthy and grounding. Best with a gaiwan.",
            teaName: "Shu Puer",
            teaType: .puerTea,
            brewMethod: .gongfu,
            waterTemperatureCelsius: 98,
            waterML: 120,
            teaWeightG: 6.0
        )
        puer.recommendedVessel = "Gaiwan"

        return [gongfu, sencha, whitePeony, puer]
    }
}
