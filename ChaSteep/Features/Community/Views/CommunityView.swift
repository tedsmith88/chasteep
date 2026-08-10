//
//  HomeView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 15/06/2026.
//

import SwiftUI

struct CommunityView: View {
    var brewingViewModel: BrewingSessionViewModel
    @Binding var selectedTab: Int
    
    @State private var selectedMethodFilter: BrewMethod? = nil
    
    @State private var selectedSubTab: Int = 0
    
    private var filteredTemplates: [CommunityBrew] {
        guard let filter = selectedMethodFilter else {
            return CommunityBrew.templates
        }
        return CommunityBrew.templates.filter { $0.brewMethod == filter }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Sub-tab switcher
                Picker("", selection: $selectedSubTab) {
                    Text("Brews").tag(0)
                    Text("Articles").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 4)

                if selectedSubTab == 0 {
                    brewsContent
                } else {
                    ArticlesListView()
                }
            }
            .background(Color.warmSand)
            .navigationTitle("Community")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var brewsContent: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Featured Card
                FeaturedBrewCard(
                    brew: CommunityBrew.templates[0],
                    onUse: { useBrew(CommunityBrew.templates[0]) }
                )

                // Filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(label: "All", isSelected: selectedMethodFilter == nil) {
                            selectedMethodFilter = nil
                        }
                        ForEach([BrewMethod.gongfu, .japanese, .western, .turkish], id: \.self) { method in
                            FilterChip(label: method.rawValue, isSelected: selectedMethodFilter == method) {
                                selectedMethodFilter = method
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }

                // Template cards
                if filteredTemplates.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "tray")
                            .font(.system(size: 32))
                            .foregroundStyle(Color.fogGray.opacity(0.5))
                        Text("No brews match this filter")
                            .font(.chaBodySm)
                            .foregroundStyle(Color.fogGray)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(40)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredTemplates) { brew in
                            CommunityBrewCard(brew: brew) {
                                useBrew(brew)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 32)
                }
            }
            .padding(.top, 8)
        }
    }

    private func useBrew(_ brew: CommunityBrew) {
        brewingViewModel.teaName = brew.teaName
        brewingViewModel.teaType = brew.teaType
        brewingViewModel.brewMethod = brew.brewMethod
        brewingViewModel.waterTemperatureCelsius = brew.waterTemperatureCelsius
        brewingViewModel.waterML = brew.waterML
        brewingViewModel.teaWeightG = brew.teaWeightG
        brewingViewModel.steeps = brew.steepDrafts
        brewingViewModel.isPreFilled = true
        brewingViewModel.recommendedVessel = brew.recommendedVessel
        selectedTab = 1
    }
}

// MARK: - Featured Card
struct FeaturedBrewCard: View {
    let brew: CommunityBrew
    let onUse: () -> Void

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.deepLeaf)
                .frame(height: 220)

            VStack(alignment: .leading, spacing: 8) {
                Text("FEATURED RECIPE")
                    .font(.chaLabel)
                    .foregroundStyle(Color.teaAmber)
                    .tracking(1.2)

                Text(brew.teaName)
                    .font(.chaDisplay)
                    .foregroundStyle(Color.offWhite)

                Text("\(brew.brewMethod.rawValue) · \(brew.waterTemperatureCelsius)°C")
                    .font(.chaBodySm)
                    .foregroundStyle(Color.offWhite.opacity(0.7))

                Button(action: onUse) {
                    HStack(spacing: 6) {
                        Image(systemName: "drop.fill")
                        Text("Start Brewing")
                    }
                    .font(.chaLabel)
                    .foregroundStyle(Color.deepLeaf)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.offWhite)
                    .clipShape(Capsule())
                }
                .padding(.top, 4)
            }
            .padding(24)
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Template Card
struct CommunityBrewCard: View {
    let brew: CommunityBrew
    let onUse: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(brew.teaName)
                    .font(.chaH2)
                    .foregroundStyle(Color.deepForest)

                Text("\(brew.brewMethod.rawValue) · \(brew.teaType.rawValue)")
                    .font(.chaBodySm)
                    .foregroundStyle(Color.fogGray)

                HStack(spacing: 12) {
                    Label("\(brew.waterTemperatureCelsius)°C", systemImage: "thermometer")
                    Label("\(brew.waterML)ml", systemImage: "drop")
                    Label(String(format: "%.1fg", brew.teaWeightG), systemImage: "scalemass")
                }
                .font(.system(size: 11))
                .foregroundStyle(Color.fogGray)
            }

            Spacer()

            Button(action: onUse) {
                Text("Use")
                    .font(.chaLabel)
                    .foregroundStyle(Color.deepLeaf)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .overlay(
                        Capsule()
                            .stroke(Color.deepLeaf, lineWidth: 1)
                    )
            }
        }
        .padding(16)
        .background(Color.offWhite)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.deepLeaf.opacity(0.06), radius: 8, x: 0, y: 4)
    }
}

#Preview {
    CommunityView(
        brewingViewModel: BrewingSessionViewModel(),
        selectedTab: .constant(3)
    )
}
