//
//  HomeView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 15/06/2026.
//

import SwiftUI
import SwiftData

struct JournalView: View {
    @Query(sort: \TeaSession.dateCreated, order: .reverse)
    private var sessions: [TeaSession]

    @Environment(\.modelContext) private var modelContext

    @State private var selectedFilter: TeaType? = nil
    @State private var searchText: String = ""
    @State private var selectedSession: TeaSession? = nil

    private var filteredSessions: [TeaSession] {
        sessions.filter { session in
            let matchesType = selectedFilter == nil || session.teaType == selectedFilter
            let matchesSearch = searchText.isEmpty ||
                session.teaName.localizedCaseInsensitiveContains(searchText)
            return matchesType && matchesSearch
        }
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {

                // Filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(
                            label: "All",
                            isSelected: selectedFilter == nil
                        ) {
                            selectedFilter = nil
                        }
                        ForEach(TeaType.allCases, id: \.self) { type in
                            FilterChip(
                                label: type.rawValue,
                                isSelected: selectedFilter == type
                            ) {
                                selectedFilter = type
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }

                // Session list
                if filteredSessions.isEmpty {
                    JournalEmptyState()
                } else {
                    List {
                        ForEach(filteredSessions) { session in
                            JournalSessionCard(session: session)
                                .listRowBackground(Color.warmSand)
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))
                                .onTapGesture {
                                    selectedSession = session
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        deleteSession(session)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                        Color.clear
                            .frame(height: 20)
                            .listRowBackground(Color.warmSand)
                            .listRowSeparator(.hidden)
                    }
                    .listStyle(.plain)
                    .background(Color.warmSand)
                    .scrollContentBackground(.hidden)
                    .navigationDestination(isPresented: Binding(
                        get: { selectedSession != nil },
                        set: { if !$0 { selectedSession = nil } }
                    )) {
                        if let session = selectedSession {
                            JournalDetailView(session: session)
                        }
                    }
                }
            }
            .background(Color.warmSand)
            .navigationTitle("Journal")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Search teas...")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Text("\(filteredSessions.count) \(filteredSessions.count == 1 ? "session" : "sessions")")
                        .font(.chaBodySm)
                        .foregroundStyle(Color.fogGray)
                        .fixedSize()
                }
            }
        }
    }

    private func deleteSession(_ session: TeaSession) {
        modelContext.delete(session)
        try? modelContext.save()
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    let label: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(label)
                .font(.chaLabel)
                .foregroundStyle(isSelected ? Color.offWhite : Color.deepForest)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.deepLeaf : Color.offWhite)
                .clipShape(Capsule())
        }
    }
}

// MARK: - Session Card
struct JournalSessionCard: View {
    let session: TeaSession

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // Date column
            VStack(spacing: 2) {
                Text(dayString(session.dateCreated))
                    .font(.chaH1)
                    .foregroundStyle(Color.deepLeaf)
                Text(monthString(session.dateCreated))
                    .font(.chaLabel)
                    .foregroundStyle(Color.fogGray)
            }
            .frame(width: 44)

            // Content
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(session.teaName)
                        .font(.chaH2)
                        .foregroundStyle(Color.deepForest)
                    Spacer()
                    if session.isRitualMode {
                        Image(systemName: "moon.stars.fill")
                            .font(.system(size: 13))
                            .foregroundStyle(Color.teaAmber)
                    }
                }

                Text("\(session.brewMethod.rawValue) · \(session.waterTemperatureCelsius)°C · \(session.steeps.count) steep\(session.steeps.count == 1 ? "" : "s")")
                    .font(.chaBodySm)
                    .foregroundStyle(Color.fogGray)

                // Flavor tags
                if session.flavorCaptured && !session.flavorMemory.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(session.flavorMemory.filter { $0.intensity > 0 }, id: \.tag) { profile in
                                Text(profile.tag.rawValue)
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundStyle(Color.deepLeaf)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Color.softClay)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }

                // Rating
                if session.rating > 0 {
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: star <= session.rating ? "star.fill" : "star")
                                .font(.system(size: 11))
                                .foregroundStyle(star <= session.rating ? Color.teaAmber : Color.fogGray.opacity(0.3))
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(Color.offWhite)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.deepLeaf.opacity(0.06), radius: 8, x: 0, y: 4)
    }

    private func dayString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }

    private func monthString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        return formatter.string(from: date).uppercased()
    }
}

// MARK: - Empty State
struct JournalEmptyState: View {
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "book.closed")
                .font(.system(size: 48))
                .foregroundStyle(Color.fogGray.opacity(0.5))
            Text("No sessions yet")
                .font(.chaH2)
                .foregroundStyle(Color.fogGray)
            Text("Complete your first brew to see it here")
                .font(.chaBodySm)
                .foregroundStyle(Color.fogGray.opacity(0.7))
                .multilineTextAlignment(.center)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(40)
    }
}

#Preview {
    JournalView()
        .modelContainer(for: TeaSession.self, inMemory: true)
}
