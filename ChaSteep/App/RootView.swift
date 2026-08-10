//
//  Untitled.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 15/06/2026.
//

import SwiftUI
import SwiftData

struct RootView: View {
    @State private var selectedTab: Int = 0
    @State private var brewingViewModel = BrewingSessionViewModel()

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab, brewingViewModel: brewingViewModel)
                .tabItem {
                    Image(systemName: "house")
                    Text("Home")
                }
                .tag(0)

            BrewingFlowView(viewModel: brewingViewModel)
                .tabItem {
                    Image(systemName: "timer")
                    Text("Timer")
                }
                .tag(1)

            JournalView()
                .tabItem {
                    Image(systemName: "book")
                    Text("Journal")
                }
                .tag(2)

            CommunityView(
                brewingViewModel: brewingViewModel,
                selectedTab: $selectedTab
            )
                .tabItem {
                    Image(systemName: "person.2")
                    Text("Community")
                }
                .tag(3)
            
            TeaAtlasView()
                .tabItem {
                    Image(systemName: "map")
                    Text("Atlas")
                }
                .tag(4)
        }
        .tint(Color.deepLeaf)
        .onAppear {
                NotificationManager.requestPermission()
            }
    }
}

#Preview {
    RootView()
        .modelContainer(for: TeaSession.self, inMemory: true)
}
