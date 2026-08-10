//
//  ChaSteepApp.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 12/06/2026.
//

import SwiftUI
import SwiftData
import UserNotifications

@main
struct ChaSteepApp: App {
    let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(for:
                TeaSession.self,
                TeaEquipment.self,
                Steep.self,
                TeaOrigin.self,
                CommunityBrew.self
            )
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error)")
        }
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
    }

    var body: some Scene {
        WindowGroup {
            RootOrOnboarding()
        }
        .modelContainer(container)
    }
}
