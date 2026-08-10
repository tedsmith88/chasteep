//
//  PostSessionView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 22/06/2026.
//

import SwiftUI
import SwiftData
import WidgetKit

struct PostSessionView: View {
    @Bindable var viewModel: BrewingSessionViewModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Binding var path: NavigationPath

    @State private var showSkipAlert = false
    @State private var isSaved = false

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                if isSaved {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Color.deepLeaf)
                        Text("Session saved")
                            .font(.chaBody)
                            .foregroundStyle(Color.deepLeaf)
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 16)
                    .background(Color.deepLeaf.opacity(0.1))
                    .clipShape(Capsule())
                    .transition(.opacity)
                }
                // Header
                VStack(spacing: 4) {
                    Text("How did it taste?")
                        .font(.chaH1)
                        .foregroundStyle(Color.deepForest)
                    Text("\(viewModel.teaName) · \(Date().formatted(.dateTime.day().month().year()))")
                        .font(.chaBodySm)
                        .foregroundStyle(Color.fogGray)
                }
                .padding(.top, 8)

                // Flavor Rose
                FlavorRoseChart(profiles: $viewModel.flavorMemory)
                    .padding(.vertical, 8)

                // Rating
                RatingRow(rating: $viewModel.rating)

                // Notes
                VStack(alignment: .leading, spacing: 6) {
                    Text("Notes")
                        .font(.chaLabel)
                        .foregroundStyle(Color.fogGray)
                    TextEditor(text: $viewModel.notes)
                        .font(.chaBody)
                        .foregroundStyle(Color.deepForest)
                        .frame(minHeight: 80)
                        .padding(12)
                        .background(Color.offWhite)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal, 20)

                // Save Button
                Button(action: saveSession) {
                    HStack {
                        Text("Save Session")
                        Image(systemName: "checkmark")
                    }
                    .font(.chaH2)
                    .foregroundStyle(Color.offWhite)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.deepLeaf)
                    .clipShape(Capsule())
                }
                .padding(.horizontal, 20)

                // Skip flavor button
                Button(action: { showSkipAlert = true }) {
                    Text("Save without flavor data")
                        .font(.chaBodySm)
                        .foregroundStyle(Color.fogGray)
                }
                .padding(.bottom, 32)
            }
        }
        .background(Color.warmSand)
        .navigationTitle("Session Complete")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .alert("Skip flavor capture?", isPresented: $showSkipAlert) {
            Button("Save without flavor", role: .destructive) {
                viewModel.flavorCaptured = false
                saveSession()
            }
            Button("Go back", role: .cancel) {}
        } message: {
            Text("Your session will be saved without flavor memory data.")
        }
    }

    private func saveSession() {
        let allZero = viewModel.flavorMemory.allSatisfy { $0.intensity == 0 }
        if allZero && !showSkipAlert {
            showSkipAlert = true
            return
        }

        let session = TeaSession(
            teaName: viewModel.teaName,
            teaType: viewModel.teaType,
            brewMethod: viewModel.brewMethod,
            waterTemperatureCelsius: viewModel.waterTemperatureCelsius,
            waterML: viewModel.waterML,
            teaWeightG: viewModel.teaWeightG,
            isRitualMode: viewModel.isRitualMode
        )

        session.rating = viewModel.rating
        session.notes = viewModel.notes
        session.flavorMemory = viewModel.flavorMemory.filter { $0.intensity > 0 }
        session.flavorCaptured = viewModel.flavorCaptured || !session.flavorMemory.isEmpty

        if let equipment = viewModel.selectedEquipment {
            session.equipment = equipment
        }

        session.steeps = viewModel.steeps.enumerated().map { index, draft in
            Steep(index: draft.index, durationSeconds: draft.durationSeconds, notes: draft.notes ?? "")
        }

        if !viewModel.originCountry.isEmpty {
            session.origin = TeaOrigin(
                country: viewModel.originCountry,
                region: viewModel.originRegion
            )
        }

        modelContext.insert(session)

        do {
            try modelContext.save()
            updateWidgetData()
            isSaved = true
            viewModel.reset()
            Task {
                try? await Task.sleep(for: .seconds(1.5))
                await MainActor.run {
                    path = NavigationPath()
                }
            }
        } catch {
            print("Failed to save session: \(error)")
        }
    }
    private func updateWidgetData() {
        let descriptor = FetchDescriptor<TeaSession>(sortBy: [SortDescriptor(\.dateCreated, order: .reverse)])
        guard let allSessions = try? modelContext.fetch(descriptor) else { return }

        var streak = 0
        var checkDate = Calendar.current.startOfDay(for: Date())
        let sessionDates = Set(allSessions.map { Calendar.current.startOfDay(for: $0.dateCreated) })
        while sessionDates.contains(checkDate) {
            streak += 1
            checkDate = Calendar.current.date(byAdding: .day, value: -1, to: checkDate)!
        }

        let widgetData = ChaSteepWidgetData(
            currentStreak: streak,
            totalSessions: allSessions.count,
            lastTeaName: allSessions.first?.teaName ?? "",
            lastBrewedDate: allSessions.first?.dateCreated
        )
        WidgetDataStore.save(widgetData)

        WidgetCenter.shared.reloadAllTimelines()
    }
}

// MARK: - Rating Row
struct RatingRow: View {
    @Binding var rating: Int

    var body: some View {
        HStack(spacing: 12) {
            ForEach(1...5, id: \.self) { star in
                Button(action: { rating = star }) {
                    Image(systemName: star <= rating ? "star.fill" : "star")
                        .font(.system(size: 28))
                        .foregroundStyle(star <= rating ? Color.teaAmber : Color.fogGray.opacity(0.4))
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        PostSessionView(viewModel: BrewingSessionViewModel(), path: .constant(NavigationPath()))
    }
    .modelContainer(for: TeaSession.self, inMemory: true)
}
