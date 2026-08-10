//
//  ChaSteepWidget.swift
//  ChaSteepWidget
//
//  Created by Fedor Overchenko on 10/07/2026.
//

import WidgetKit
import SwiftUI

// MARK: - Timeline Entry
struct ChaSteepEntry: TimelineEntry {
    let date: Date
    let widgetData: ChaSteepWidgetData
}

// MARK: - Timeline Provider
struct ChaSteepProvider: TimelineProvider {
    func placeholder(in context: Context) -> ChaSteepEntry {
        ChaSteepEntry(date: Date(), widgetData: ChaSteepWidgetData(
            currentStreak: 5, totalSessions: 24, lastTeaName: "Da Hong Pao", lastBrewedDate: Date()
        ))
    }

    func getSnapshot(in context: Context, completion: @escaping (ChaSteepEntry) -> Void) {
        completion(ChaSteepEntry(date: Date(), widgetData: WidgetDataStore.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ChaSteepEntry>) -> Void) {
        let entry = ChaSteepEntry(date: Date(), widgetData: WidgetDataStore.load())
        let timeline = Timeline(entries: [entry], policy: .never)
        completion(timeline)
    }
}

// MARK: - Widget View
struct ChaSteepWidgetView: View {
    var entry: ChaSteepProvider.Entry

    var body: some View {
        ZStack {
            Color("WidgetBackground")

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(Color("WidgetAmber"))
                    Text("\(entry.widgetData.currentStreak)")
                        .font(.system(size: 32, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color("WidgetLeaf"))
                    Text(entry.widgetData.currentStreak == 1 ? "day" : "days")
                        .font(.system(size: 14))
                        .foregroundStyle(Color("WidgetGray"))
                        .padding(.top, 12)
                }

                Text("Brewing Streak")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color("WidgetGray"))

                Spacer()

                if !entry.widgetData.lastTeaName.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Last brewed")
                            .font(.system(size: 10))
                            .foregroundStyle(Color("WidgetGray"))
                        Text(entry.widgetData.lastTeaName)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Color("WidgetLeaf"))
                            .lineLimit(1)
                    }
                }
            }
            .padding(16)
        }
    }
}

// MARK: - Widget Configuration
struct ChaSteepWidget: Widget {
    let kind: String = "ChaSteepWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ChaSteepProvider()) { entry in
            ChaSteepWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    Color("WidgetBackground")
                }
        }
        .configurationDisplayName("ChaSteep Streak")
        .description("Track your daily brewing streak.")
        .supportedFamilies([.systemSmall])
    }
}

#Preview(as: .systemSmall) {
    ChaSteepWidget()
} timeline: {
    ChaSteepEntry(date: .now, widgetData: ChaSteepWidgetData(
        currentStreak: 5, totalSessions: 24, lastTeaName: "Da Hong Pao", lastBrewedDate: .now
    ))
}
