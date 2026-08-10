//
//  HomeView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 15/06/2026.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Query(sort: \TeaSession.dateCreated, order: .reverse)
    private var sessions: [TeaSession]

    var lastSession: TeaSession? { sessions.first }
    
    @Binding var selectedTab: Int
    var brewingViewModel: BrewingSessionViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // MARK: - Greeting
                    GreetingView()

                    // MARK: - Last Session Card
                    if let session = lastSession {
                        LastSessionCard(session: session) {
                            brewingViewModel.teaName = session.teaName
                            brewingViewModel.teaType = session.teaType
                            brewingViewModel.brewMethod = session.brewMethod
                            brewingViewModel.waterTemperatureCelsius = session.waterTemperatureCelsius
                            brewingViewModel.waterML = session.waterML
                            brewingViewModel.teaWeightG = session.teaWeightG
                            brewingViewModel.steeps = session.steeps.map {
                                SteepDraft(index: $0.index, durationSeconds: $0.durationSeconds)
                            }
                            brewingViewModel.isPreFilled = true  // ← prevent reset from wiping this
                            selectedTab = 1
                        }
                    }
                        else {
                        EmptySessionCard()
                    }

                    // MARK: - Quick Stats
                    QuickStatsRow(sessions: sessions)

                    // MARK: - Start New Brew
                    StartBrewButton {
                        brewingViewModel.reset()
                        selectedTab = 1
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
            .background(Color.warmSand)
            .scrollContentBackground(.hidden)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    ProfileAvatarButton()
                }
                ToolbarItem(placement: .principal) {
                    Text("ChaSteep")
                        .font(.chaH1)
                        .foregroundStyle(Color.deepLeaf)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    SettingsButton()
                }
            }
        }
    }
}

#Preview {
    HomeView(selectedTab: .constant(0), brewingViewModel: BrewingSessionViewModel())
        .modelContainer(for: TeaSession.self, inMemory: true)
}
