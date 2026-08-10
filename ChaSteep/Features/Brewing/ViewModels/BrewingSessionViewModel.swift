//
//  BrewingSessionViewMode.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 17/06/2026.
//

import SwiftUI
import SwiftData
import UserNotifications

@Observable
class BrewingSessionViewModel {
    
    // MARK: - Brewing Mode
    enum BrewingMode: String {
        case recipe = "Recipe"
        case live = "Live"
    }
    var brewingMode: BrewingMode = .recipe

    // MARK: - Live Steeping
    var liveStartDate: Date? = nil
    var isEnjoyingPhase: Bool = false

    var liveElapsedSeconds: Int {
        guard let start = liveStartDate else { return 0 }
        return Int(Date().timeIntervalSince(start).rounded(.down))
    }

    func startLiveSteep() {
        liveStartDate = Date()
        isEnjoyingPhase = false
        isTimerRunning = true
    }

    func endLiveSteep() {
        guard let start = liveStartDate else { return }
        let elapsed = max(1, Int(Date().timeIntervalSince(start).rounded()))
        let newIndex = steeps.count + 1
        steeps.append(SteepDraft(index: newIndex, durationSeconds: elapsed))
        currentSteepIndex = steeps.count - 1
        liveStartDate = nil
        isTimerRunning = false
        isEnjoyingPhase = true
    }
    
    var steepJustCompleted: Bool = false
    
    var isPreFilled: Bool = false
    
    func handleSteepCompletion() {
        cancelSteepNotification()
        steepJustCompleted = true
        isTimerRunning = false

        if isRitualMode {
            if currentSteepIndex < steeps.count - 1 {
                currentSteepIndex += 1
                startTimer()
            }
            steepJustCompleted = false
        }
    }
    
    private let notificationIdentifier = "chasteep.steepTimer"

    private func scheduleSteepNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Steep Ready"
        content.body = "\(teaName.isEmpty ? "Your tea" : teaName) — steep \(currentSteepIndex + 1) is ready."
        content.sound = .default

        let duration = TimeInterval(remainingSeconds)
        guard duration > 0 else { return }

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: duration, repeats: false)
        let request = UNNotificationRequest(
            identifier: notificationIdentifier,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationIdentifier])
        UNUserNotificationCenter.current().add(request)
    }

    private func cancelSteepNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationIdentifier])
    }
    
    // MARK: - Step 1: Equipment
    var selectedEquipment: TeaEquipment? = nil
    var recommendedVessel: String = ""
    
    // MARK: - Step 2: Tea Selection
    var teaName: String = ""
    var teaType: TeaType = .oolongTea
    var originCountry: String = ""
    var originRegion: String = ""
    
    // MARK: - Step 3: Brew Parameters
    var brewMethod: BrewMethod = .gongfu
    var waterTemperatureCelsius: Int = 95
    var waterML: Int = 120
    var teaWeightG: Double = 5.0
    var steeps: [SteepDraft] = [SteepDraft(index: 1, durationSeconds: 30)]
    
    // MARK: - Step 4: Timer
    var isRitualMode: Bool = false
    var currentSteepIndex: Int = 0
    
    var timerEndDate: Date? = nil
    var isTimerRunning: Bool = false
    var isPaused: Bool = false
    var pausedRemainingSeconds: Int? = nil
    
    var currentSteepDuration: Int {
        guard currentSteepIndex < steeps.count else { return 0 }
        return steeps[currentSteepIndex].durationSeconds
    }
    
    var remainingSeconds: Int {
        if let paused = pausedRemainingSeconds {
            return paused
        }
        guard let endDate = timerEndDate else { return currentSteepDuration }
        let remaining = Int(endDate.timeIntervalSinceNow.rounded(.up))
        return max(0, remaining)
    }
    
    var progress: Double {
        guard currentSteepDuration > 0 else { return 0 }
        return 1.0 - (Double(remainingSeconds) / Double(currentSteepDuration))
    }
    
    func startTimer() {
        let duration = currentSteepDuration
        timerEndDate = Date().addingTimeInterval(TimeInterval(duration))
        pausedRemainingSeconds = nil
        isTimerRunning = true
        isPaused = false
        scheduleSteepNotification()
    }
    
    func pauseTimer() {
        pausedRemainingSeconds = remainingSeconds
        isPaused = true
        isTimerRunning = false
        cancelSteepNotification()
    }
    
    func resumeTimer() {
        guard let remaining = pausedRemainingSeconds else { return }
        timerEndDate = Date().addingTimeInterval(TimeInterval(remaining))
        pausedRemainingSeconds = nil
        isPaused = false
        isTimerRunning = true
        scheduleSteepNotification()
    }
    
    func skipToNextSteep() {
        cancelSteepNotification()
        if currentSteepIndex < steeps.count - 1 {
            currentSteepIndex += 1
            startTimer()
        } else {
            isTimerRunning = false
            timerEndDate = nil
        }
    }
    
    // MARK: - Step 5: Post Session
    var rating: Int = 0
    var flavorMemory: [FlavorProfile] = FlavorTag.allCases.map {
        FlavorProfile(tag: $0, intensity: 0)
    }
    var flavorCaptured: Bool = false
    var photo: Data? = nil
    var notes: String = ""
    
    // MARK: - Validation
    var canProceedFromStep2: Bool {
        !teaName.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var ritualGuidanceText: String {
        let phrases = [
            "Warm the vessel",
            "Add the leaves",
            "Pour the water",
            "Observe the aroma",
            "Let it steep"
        ]
        let index = min(currentSteepIndex, phrases.count - 1)
        return phrases[index]
    }
    
    func reset() {
        guard !isPreFilled else {
                isPreFilled = false
                return
            }
        selectedEquipment = nil
        teaName = ""
        teaType = .oolongTea
        originCountry = ""
        originRegion = ""
        brewMethod = .gongfu
        waterTemperatureCelsius = 95
        waterML = 120
        teaWeightG = 5.0
        steeps = [SteepDraft(index: 1, durationSeconds: 30)]
        isRitualMode = false
        currentSteepIndex = 0
        timerEndDate = nil
        isTimerRunning = false
        isPaused = false
        pausedRemainingSeconds = nil
        steepJustCompleted = false
        rating = 0
        flavorMemory = FlavorTag.allCases.map { FlavorProfile(tag: $0, intensity: 0) }
        flavorCaptured = false
        photo = nil
        notes = ""
        recommendedVessel = ""
        brewingMode = .recipe
        liveStartDate = nil
        isEnjoyingPhase = false
        cancelSteepNotification()
    }
}

// Lightweight draft model for steeps during the flow
struct SteepDraft: Identifiable {
    let id = UUID()
    var index: Int
    var durationSeconds: Int
    var notes: String?

    var formattedDuration: String {
        let minutes = durationSeconds / 60
        let seconds = durationSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
