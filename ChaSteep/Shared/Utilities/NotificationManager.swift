//
//  NotificationManager.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 07/07/2026.
//

import UserNotifications

enum NotificationManager {
    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .sound, .badge]
        ) { _, _ in
            // Silent — user can enable later in iOS Settings if denied
        }
    }
}

// Ensures notification banners show even while the app is in the foreground
import UIKit

class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        if UIApplication.shared.applicationState == .active {
            // App is in foreground — the in-app UI + haptic already cover this, suppress the banner
            completionHandler([])
        } else {
            // App is backgrounded — this is the only signal the user gets, show it
            completionHandler([.banner, .sound])
        }
    }
}
