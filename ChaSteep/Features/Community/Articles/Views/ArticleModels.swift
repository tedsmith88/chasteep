//
//  ArticleModels.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 04/07/2026.
//

import Foundation
import MapKit

enum ArticleBlock {
    case heading(String)
    case paragraph(String)
    case image(name: String, caption: String?)
    case quote(text: String, attribution: String?)
    case mapLocation(name: String, coordinate: CLLocationCoordinate2D)
}

struct Article: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let date: Date
    let heroImageName: String
    let readTimeMinutes: Int
    let blocks: [ArticleBlock]
    let linkedBrewTitle: String?  // matches a CommunityBrew.title if present

    static var all: [Article] {
        [puerhArticle, matchaArticle, oolongArticle, japaneseTeaCeremonyArticle]
    }

    // MARK: - Pu-erh Article
    static var puerhArticle: Article {
        Article(
            id: "puerh-origins",
            title: "How Pu-erh Was Invented",
            subtitle: "The accidental fermentation that changed tea forever",
            date: Calendar.current.date(from: DateComponents(year: 2026, month: 6, day: 20))!,
            heroImageName: "puerhTeaCakes",
            readTimeMinutes: 4,
            blocks: [
                .paragraph("Deep in the mountains of Yunnan province, tea merchants centuries ago faced a problem that would accidentally birth one of the world's most treasured teas. The journey from remote tea gardens to distant markets in Tibet and beyond could take months, carried by horse and camel caravans along the Ancient Tea Horse Road."),

                .image(name: "teaTerraces", caption: "Terraced tea gardens in Yunnan, where pu-erh's story begins"),

                .heading("An Accidental Discovery"),

                .paragraph("Raw green tea, compressed into cakes for easier transport, was never meant to sit for months in humid conditions. But that's exactly what happened. Exposed to moisture, heat, and time during the long caravan journeys, the tea leaves began to ferment — a transformation nobody had intended."),

                .quote(
                    text: "What should have spoiled the tea instead transformed it into something entirely new: darker, earthier, and strangely more valuable than before.",
                    attribution: nil
                ),

                .paragraph("Merchants discovered that instead of ruining the tea, this slow fermentation mellowed its harsh, bitter edges into something smoother and deeply complex. The longer the aging process, the more prized the tea became."),

                .image(name: "yixingPot", caption: "Traditional Yixing clay pots are prized for brewing aged pu-erh"),

                .heading("Two Paths of Fermentation"),

                .paragraph("Today, pu-erh exists in two distinct forms. Sheng (raw) pu-erh continues to ferment slowly and naturally over years, sometimes decades, developing complexity the way fine wine does. Shou (ripe) pu-erh, developed in the 1970s, uses an accelerated fermentation process that mimics decades of aging in just months."),

                .image(name: "gongfuSet", caption: "A traditional gongfu brewing setup, ideal for pu-erh"),

                .paragraph("Both styles carry the legacy of that first accidental fermentation on the Tea Horse Road — a reminder that some of the world's most beloved things are born not from perfect planning, but from patience, time, and a willingness to let nature take its course."),

                .mapLocation(
                    name: "Yunnan Province, China",
                    coordinate: CLLocationCoordinate2D(latitude: 25.04, longitude: 101.00)
                )
            ],
            linkedBrewTitle: "Shu Puer Ritual"
        )
    }

    // MARK: - Matcha Article
    static var matchaArticle: Article {
        Article(
            id: "matcha-art",
            title: "The Art of Matcha",
            subtitle: "Whisking stillness into every bowl",
            date: Calendar.current.date(from: DateComponents(year: 2026, month: 6, day: 25))!,
            heroImageName: "matchaWhisking",
            readTimeMinutes: 3,
            blocks: [
                .paragraph("Unlike most teas, matcha is not steeped — it is whisked whole. The entire leaf, ground into a fine powder, is suspended directly in water, meaning you consume the whole leaf rather than an infusion of it."),

                .image(name: "freshLeaves", caption: "Shade-grown leaves develop matcha's signature vivid color and umami depth"),

                .heading("Shade Before Harvest"),

                .paragraph("Weeks before harvest, matcha's source leaves are shaded from direct sunlight. This stress response increases chlorophyll and amino acid production, giving matcha its vibrant green color and distinctive sweet, savory character."),

                .quote(
                    text: "The whisk moves in a rhythm, not a rush — the goal is a fine, even foam, not speed.",
                    attribution: "Traditional tea ceremony teaching"
                ),

                .paragraph("The bamboo whisk, or chasen, is used in quick, light zigzag motions rather than a full stir. This technique aerates the matcha into a smooth, frothy layer that softens its intensity and rounds out the flavor."),
            ],
            linkedBrewTitle: nil
        )
    }
    
    // MARK: - Oolong Article
    static var oolongArticle: Article {
        Article(
            id: "oolong-spectrum",
            title: "The Oolong Spectrum",
            subtitle: "One tea, endless shades between green and black",
            date: Calendar.current.date(from: DateComponents(year: 2026, month: 7, day: 1))!,
            heroImageName: "oolongUnfurled",
            readTimeMinutes: 4,
            blocks: [
                .paragraph("Of all tea categories, oolong holds the widest range. While green tea stops oxidation almost immediately and black tea pushes it to completion, oolong lives in the space between — anywhere from 10% to 80% oxidized, depending on the style and the maker's intent."),

                .image(name: "oolongLeavesPile", caption: "Rolled oolong leaves, tightly curled to preserve aroma"),

                .heading("A Craft of Judgment, Not Formula"),

                .paragraph("There is no fixed recipe for oolong. A tea master watches the leaves — their color shifting from jade to amber at the edges — and decides, steep by steep, batch by batch, when oxidation has reached the right point. This is why two oolongs from neighboring gardens can taste worlds apart."),

                .quote(
                    text: "Green tea is a photograph. Oolong is a conversation between the leaf and the maker.",
                    attribution: nil
                ),

                .paragraph("Lightly oxidized oolongs, like Tie Guan Yin, stay close to green tea — floral, bright, vegetal. Heavily oxidized styles, like Da Hong Pao, lean toward black tea's depth — roasted, mineral, almost smoky. Both are oolong. Neither is more correct."),

                .image(name: "oolongLeavesCup", caption: "Oolong unfurling during a gongfu steep"),

                .heading("The Rolling Technique"),

                .paragraph("Beyond oxidation, oolong is defined by its shaping. Leaves are rolled — sometimes into tight balls, sometimes twisted long — which slows the release of flavor across multiple steeps. This is why a single oolong leaf can be steeped six, seven, even ten times, each infusion revealing something the last one didn't."),

                .paragraph("That range, that patience, that refusal to be reduced to a single flavor profile — this is what makes oolong endlessly rewarding to explore, and nearly impossible to master completely.")
            ],
            linkedBrewTitle: nil
        )
    }

    // MARK: - Japanese Tea Ceremony Article
    static var japaneseTeaCeremonyArticle: Article {
        Article(
            id: "japanese-tea-ceremony",
            title: "Inside the Japanese Tea Ceremony",
            subtitle: "Chanoyu, the way of tea, and the art of a single moment",
            date: Calendar.current.date(from: DateComponents(year: 2026, month: 7, day: 5))!,
            heroImageName: "tatamiTeaRoom",
            readTimeMinutes: 5,
            blocks: [
                .paragraph("Chanoyu — literally 'hot water for tea' — is not simply a way of preparing matcha. It is a choreographed practice built around a single idea: that this exact gathering, on this exact day, with these exact guests, will never happen again."),

                .heading("Ichigo Ichie — One Time, One Meeting"),

                .paragraph("This phrase sits at the philosophical center of the ceremony. Every gesture — the placement of the scoop, the fold of the cloth, the angle at which a bowl is turned before drinking — is performed with the awareness that this moment is singular and fleeting."),

                .quote(
                    text: "Treasure every encounter, for it will never recur.",
                    attribution: "Traditional tea ceremony principle"
                ),

                .image(name: "matchaBowlWhisk", caption: "Preparing matcha with a bamboo chasen, whisked into a fine foam"),

                .heading("The Room Itself Is Part of the Ritual"),

                .paragraph("A traditional tea room, or chashitsu, is deliberately small and spare — often just enough space for a handful of guests seated on tatami mats. Guests enter through a low doorway, forcing everyone, regardless of status, to bow as they cross the threshold. Inside, a single scroll or flower arrangement is chosen specifically for that day's gathering, never repeated."),

                .paragraph("Nothing in the room is accidental. The tea bowl might be centuries old or made that morning — what matters is not its value, but whether it suits this particular gathering, this particular season, this particular light coming through the paper screens."),

                .heading("A Practice, Not a Performance"),

                .paragraph("Students of chanoyu often spend decades refining movements that appear, to an outside eye, almost identical from year to year. The goal was never novelty. It was presence — the ability to make a bowl of tea with total attention, and to offer that same attention to whoever receives it.")
            ],
            linkedBrewTitle: nil
        )
    }
}
