//
//  ProfileView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 28/06/2026.
//

import SwiftUI
import SwiftData
import PhotosUI

struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \TeaSession.dateCreated, order: .reverse)
    private var sessions: [TeaSession]
    
    @AppStorage("profileName") private var profileName: String = "Tea Enthusiast"
    @AppStorage("profileCity") private var profileCity: String = ""
    @State private var profileImage: UIImage? = nil
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var showEditProfile = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {

                    // MARK: - Avatar Header
                    VStack(spacing: 12) {
                        Button(action: { showEditProfile = true }) {
                            ZStack {
                                if let profileImage {
                                    Image(uiImage: profileImage)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 80, height: 80)
                                        .clipShape(Circle())
                                } else {
                                    Circle()
                                        .fill(Color.softClay)
                                        .frame(width: 80, height: 80)
                                        .overlay(
                                            Image(systemName: "person.fill")
                                                .font(.system(size: 36))
                                                .foregroundStyle(Color.deepLeaf)
                                        )
                                }

                                Circle()
                                    .fill(Color.deepLeaf)
                                    .frame(width: 24, height: 24)
                                    .overlay(
                                        Image(systemName: "pencil")
                                            .font(.system(size: 11))
                                            .foregroundStyle(Color.offWhite)
                                    )
                                    .offset(x: 28, y: 28)
                            }
                        }

                        Text(profileName)
                            .font(.chaH2)
                            .foregroundStyle(Color.deepForest)

                        if !profileCity.isEmpty {
                            HStack(spacing: 4) {
                                Image(systemName: "location.fill")
                                    .font(.system(size: 11))
                                Text(profileCity)
                            }
                            .font(.chaBodySm)
                            .foregroundStyle(Color.fogGray)
                        } else {
                            Text("Member since 2026")
                                .font(.chaBodySm)
                                .foregroundStyle(Color.fogGray)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(24)
                    .background(Color.offWhite)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .sheet(isPresented: $showEditProfile) {
                        EditProfileView(
                            profileName: $profileName,
                            profileCity: $profileCity,
                            profileImage: $profileImage
                        )
                    }
                    .onAppear { loadProfileImage() }

                    // MARK: - Core Stats Grid
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 10) {
                        ProfileStatCard(
                            value: "\(sessions.count)",
                            label: "Sessions",
                            icon: "cup.and.saucer.fill"
                        )
                        ProfileStatCard(
                            value: "\(totalSteeps)",
                            label: "Steeps",
                            icon: "drop.fill"
                        )
                        ProfileStatCard(
                            value: "\(ritualSessions)",
                            label: "Rituals",
                            icon: "moon.stars.fill"
                        )
                        ProfileStatCard(
                            value: totalSteepingTime,
                            label: "Steep Time",
                            icon: "timer"
                        )
                        ProfileStatCard(
                            value: averageRating,
                            label: "Avg Rating",
                            icon: "star.fill"
                        )
                        ProfileStatCard(
                            value: "\(currentStreak)d",
                            label: "Streak",
                            icon: "flame.fill"
                        )
                    }

                    // MARK: - Favorite Brew Method
                    if !sessions.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Brewing Style")
                                .font(.chaH2)
                                .foregroundStyle(Color.deepForest)

                            HStack {
                                Image(systemName: "leaf.fill")
                                    .foregroundStyle(Color.teaAmber)
                                Text("Favorite Method")
                                    .font(.chaBody)
                                    .foregroundStyle(Color.fogGray)
                                Spacer()
                                Text(favoriteMethod)
                                    .font(.chaBody)
                                    .foregroundStyle(Color.deepForest)
                            }

                            HStack {
                                Image(systemName: "cup.and.saucer.fill")
                                    .foregroundStyle(Color.teaAmber)
                                Text("Most Brewed")
                                    .font(.chaBody)
                                    .foregroundStyle(Color.fogGray)
                                Spacer()
                                Text(mostBrewedTea)
                                    .font(.chaBody)
                                    .foregroundStyle(Color.deepForest)
                            }

                            HStack {
                                Image(systemName: "thermometer")
                                    .foregroundStyle(Color.teaAmber)
                                Text("Avg Temperature")
                                    .font(.chaBody)
                                    .foregroundStyle(Color.fogGray)
                                Spacer()
                                Text(averageTemperature)
                                    .font(.chaBody)
                                    .foregroundStyle(Color.deepForest)
                            }
                        }
                        .padding(20)
                        .background(Color.offWhite)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    // MARK: - Tea Type Breakdown
                    if !sessions.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Tea Types")
                                .font(.chaH2)
                                .foregroundStyle(Color.deepForest)

                            ForEach(teaTypeBreakdown, id: \.type) { item in
                                VStack(spacing: 4) {
                                    HStack {
                                        Text(item.type.rawValue)
                                            .font(.chaBodySm)
                                            .foregroundStyle(Color.deepForest)
                                        Spacer()
                                        Text("\(item.count)")
                                            .font(.chaBodySm)
                                            .foregroundStyle(Color.fogGray)
                                    }
                                    GeometryReader { geo in
                                        ZStack(alignment: .leading) {
                                            RoundedRectangle(cornerRadius: 4)
                                                .fill(Color.softClay)
                                                .frame(height: 6)
                                            RoundedRectangle(cornerRadius: 4)
                                                .fill(Color.deepLeaf)
                                                .frame(
                                                    width: geo.size.width * CGFloat(item.count) / CGFloat(sessions.count),
                                                    height: 6
                                                )
                                        }
                                    }
                                    .frame(height: 6)
                                }
                            }
                        }
                        .padding(20)
                        .background(Color.offWhite)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    // MARK: - Best Streak
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Streaks")
                            .font(.chaH2)
                            .foregroundStyle(Color.deepForest)

                        HStack {
                            Image(systemName: "flame.fill")
                                .foregroundStyle(Color.teaAmber)
                            Text("Current Streak")
                                .font(.chaBody)
                                .foregroundStyle(Color.fogGray)
                            Spacer()
                            Text("\(currentStreak) \(currentStreak == 1 ? "day" : "days")")
                                .font(.chaBody)
                                .foregroundStyle(Color.deepForest)
                        }

                        HStack {
                            Image(systemName: "trophy.fill")
                                .foregroundStyle(Color.teaAmber)
                            Text("Best Streak")
                                .font(.chaBody)
                                .foregroundStyle(Color.fogGray)
                            Spacer()
                            Text("\(bestStreak) \(bestStreak == 1 ? "day" : "days")")
                                .font(.chaBody)
                                .foregroundStyle(Color.deepForest)
                        }
                    }
                    .padding(20)
                    .background(Color.offWhite)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // MARK: - Coming Soon
                    VStack(spacing: 8) {
                        Image(systemName: "person.2")
                            .font(.system(size: 28))
                            .foregroundStyle(Color.fogGray.opacity(0.5))
                        Text("Social features coming in v2")
                            .font(.chaBodySm)
                            .foregroundStyle(Color.fogGray)
                        Text("Share brews and discover new teas.")
                            .font(.chaBodySm)
                            .foregroundStyle(Color.fogGray.opacity(0.7))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .background(Color.offWhite)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(20)
            }
            .background(Color.warmSand)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.chaBody)
                        .foregroundStyle(Color.deepLeaf)
                }
            }
        }
    }

    // MARK: - Computed Stats

    private var totalSteeps: Int {
        sessions.reduce(0) { $0 + $1.steeps.count }
    }

    private var ritualSessions: Int {
        sessions.filter { $0.isRitualMode }.count
    }

    private var totalSteepingTime: String {
        let totalSeconds = sessions.reduce(0) { sum, session in
            sum + session.steeps.reduce(0) { $0 + $1.durationSeconds }
        }
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        if hours > 0 { return "\(hours)h \(minutes)m" }
        return "\(minutes)m"
    }

    private var averageRating: String {
        let rated = sessions.filter { $0.rating > 0 }
        guard !rated.isEmpty else { return "—" }
        let avg = Double(rated.reduce(0) { $0 + $1.rating }) / Double(rated.count)
        return String(format: "%.1f", avg)
    }

    private var averageTemperature: String {
        guard !sessions.isEmpty else { return "—" }
        let avg = sessions.reduce(0) { $0 + $1.waterTemperatureCelsius } / sessions.count
        return "\(avg)°C"
    }

    private var favoriteMethod: String {
        let methods = sessions.map { $0.brewMethod.rawValue }
        let counts = Dictionary(grouping: methods) { $0 }.mapValues { $0.count }
        return counts.max(by: { $0.value < $1.value })?.key ?? "—"
    }

    private var mostBrewedTea: String {
        let names = sessions.map { $0.teaName }
        let counts = Dictionary(grouping: names) { $0 }.mapValues { $0.count }
        return counts.max(by: { $0.value < $1.value })?.key ?? "—"
    }

    private var currentStreak: Int {
        var streak = 0
        var checkDate = Calendar.current.startOfDay(for: Date())
        let sessionDates = Set(sessions.map {
            Calendar.current.startOfDay(for: $0.dateCreated)
        })
        while sessionDates.contains(checkDate) {
            streak += 1
            checkDate = Calendar.current.date(byAdding: .day, value: -1, to: checkDate)!
        }
        return streak
    }

    private var bestStreak: Int {
        let sessionDates = sessions
            .map { Calendar.current.startOfDay(for: $0.dateCreated) }
            .sorted()

        guard !sessionDates.isEmpty else { return 0 }

        var best = 1
        var current = 1

        for i in 1..<sessionDates.count {
            let diff = Calendar.current.dateComponents(
                [.day],
                from: sessionDates[i - 1],
                to: sessionDates[i]
            ).day ?? 0

            if diff == 1 {
                current += 1
                best = max(best, current)
            } else if diff > 1 {
                current = 1
            }
        }
        return best
    }

    private struct TeaTypeCount {
        let type: TeaType
        let count: Int
    }

    private var teaTypeBreakdown: [TeaTypeCount] {
        let grouped = Dictionary(grouping: sessions) { $0.teaType }
        return grouped
            .map { TeaTypeCount(type: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }
    }
    
    private func loadProfileImage() {
        let path = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("profile_photo.jpg")
        if let data = try? Data(contentsOf: path), let image = UIImage(data: data) {
            profileImage = image
        }
    }
}

// MARK: - Stat Card
struct ProfileStatCard: View {
    let value: String
    let label: String
    var icon: String? = nil

    var body: some View {
        VStack(spacing: 6) {
            if let icon {
                Image(systemName: icon)
                    .foregroundStyle(Color.teaAmber)
                    .font(.system(size: 16))
            }
            Text(value)
                .font(.chaH2)
                .foregroundStyle(Color.deepLeaf)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.chaLabel)
                .foregroundStyle(Color.fogGray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(Color.offWhite)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: Color.deepLeaf.opacity(0.06), radius: 8, x: 0, y: 4)
    }
}

#Preview {
    ProfileView()
        .modelContainer(for: TeaSession.self, inMemory: true)
}
