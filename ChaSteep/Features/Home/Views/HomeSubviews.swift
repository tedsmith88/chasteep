//
//  Untitled.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 16/06/2026.
//

import SwiftUI
import SwiftData

// MARK: - Greeting
struct GreetingView: View {
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    private var dateString: String {
        Date().formatted(.dateTime.weekday(.wide).month(.wide).day())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(greeting), Fedor")
                .font(.chaDisplay)
                .foregroundStyle(Color.deepLeaf)
            Text(dateString)
                .font(.chaBodySm)
                .foregroundStyle(Color.fogGray)
        }
    }
}

struct SettingsButton: View {
    @State private var showSettings = false

    var body: some View {
        Button(action: { showSettings = true }) {
            Image(systemName: "gearshape")
                .foregroundStyle(Color.deepLeaf)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
    }
}

struct ProfileAvatarButton: View {
    @State private var showProfile = false
    @State private var profileImage: UIImage? = nil

    var body: some View {
        Button(action: { showProfile = true }) {
            if let profileImage {
                Image(uiImage: profileImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 32, height: 32)
                    .clipShape(Circle())
            } else {
                Circle()
                    .fill(Color.softClay)
                    .frame(width: 32, height: 32)
                    .overlay(
                        Image(systemName: "person.fill")
                            .foregroundStyle(Color.deepLeaf)
                            .font(.system(size: 14))
                    )
            }
        }
        .sheet(isPresented: $showProfile, onDismiss: loadProfileImage) {
            ProfileView()
                .modelContainer(for: TeaSession.self)
        }
        .onAppear { loadProfileImage() }
    }

    private func loadProfileImage() {
        let path = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("profile_photo.jpg")
        if let data = try? Data(contentsOf: path), let image = UIImage(data: data) {
            profileImage = image
        }
    }
}

// MARK: - Empty Session Card
struct EmptySessionCard: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "cup.and.saucer")
                .font(.system(size: 32))
                .foregroundStyle(Color.fogGray)
            Text("No sessions yet")
                .font(.chaH2)
                .foregroundStyle(Color.fogGray)
            Text("Start your first brew to begin your journal")
                .font(.chaBodySm)
                .foregroundStyle(Color.fogGray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color.offWhite)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

// MARK: - Last Session Card
struct LastSessionCard: View {
    let session: TeaSession
    let onBrewAgain: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.teaName)
                        .font(.chaH2)
                        .foregroundStyle(Color.deepForest)
                    Text("\(session.brewMethod.rawValue) · \(session.waterTemperatureCelsius)°C")
                        .font(.chaBodySm)
                        .foregroundStyle(Color.fogGray)
                }
                Spacer()
                // Rating stars
                HStack(spacing: 2) {
                    ForEach(1...5, id: \.self) { star in
                        Image(systemName: star <= session.rating ? "star.fill" : "star")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.teaAmber)
                    }
                }
            }

            // Flavor tags
            if session.flavorCaptured && !session.flavorMemory.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(session.flavorMemory, id: \.tag) { profile in
                            if profile.intensity > 0 {
                                Text(profile.tag.rawValue)
                                    .font(.chaLabel)
                                    .foregroundStyle(Color.deepLeaf)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Color.softClay)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
            }

            // Brew Again button
            Button(action: onBrewAgain) {
                    HStack {
                        Image(systemName: "arrow.counterclockwise")
                        Text("Brew Again")
                    }
                    .font(.chaLabel)
                    .foregroundStyle(Color.offWhite)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.deepLeaf)
                    .clipShape(Capsule())
                }
        }
        .padding(16)
        .background(Color.offWhite)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: Color.deepLeaf.opacity(0.08), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Quick Stats Row
struct QuickStatsRow: View {
    let sessions: [TeaSession]

    private var mostBrewedTea: String {
        let names = sessions.map { $0.teaName }
        let counts = Dictionary(grouping: names) { $0 }.mapValues { $0.count }
        return counts.max(by: { $0.value < $1.value })?.key ?? "—"
    }

    private var currentStreak: Int {
        // Simplified streak — counts consecutive days with sessions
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

    var body: some View {
        HStack(spacing: 10) {
            StatCard(value: "\(sessions.count)", label: "Sessions")
            StatCard(value: mostBrewedTea, label: "Most Brewed")
            StatCard(value: "\(currentStreak)", label: "Streak", icon: "flame.fill")
        }
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let value: String
    let label: String
    var icon: String? = nil

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                if let icon {
                    Image(systemName: icon)
                        .foregroundStyle(Color.teaAmber)
                        .font(.system(size: 14))
                }
                Text(value)
                    .font(.chaH1)
                    .foregroundStyle(Color.deepLeaf)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Text(label)
                .font(.chaLabel)
                .foregroundStyle(Color.fogGray)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(Color.offWhite)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: Color.deepLeaf.opacity(0.08), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Start Brew Button
struct StartBrewButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: "leaf.fill")
                    .foregroundStyle(Color.teaAmber)
                Text("Start New Brew")
                    .font(.chaH2)
                    .foregroundStyle(Color.offWhite)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.deepLeaf)
            .clipShape(Capsule())
            .shadow(color: Color.deepLeaf.opacity(0.15), radius: 12, x: 0, y: 4)
        }
    }
}
