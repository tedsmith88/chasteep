//
//  ActiveTimerView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 19/06/2026.
//

import SwiftUI
import Combine
import UIKit

struct ActiveTimerView: View {
    @Bindable var viewModel: BrewingSessionViewModel
    @Binding var path: NavigationPath
    @State private var breathe = false

    @State private var showSteepNote = false
    @State private var currentSteepNote = ""
    
    @State private var tick = Date()
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        let _ = tick

        Group {
            if viewModel.isRitualMode {
                ritualModeBody
            } else if viewModel.brewingMode == .live {
                liveModeBody
            } else {
                normalModeBody
            }
        }
        .onAppear {
            if viewModel.brewingMode == .recipe {
                if !viewModel.isTimerRunning && viewModel.timerEndDate == nil {
                    viewModel.startTimer()
                }
            }
        }
        .onReceive(timer) { date in
            tick = date
            checkCompletion()
        }
        .toolbar(.hidden, for: .tabBar)
    }

    private var normalModeBody: some View {
        VStack(spacing: 32) {
            Text("Steep \(viewModel.currentSteepIndex + 1) of \(viewModel.steeps.count)")
                .font(.chaLabel)
                .foregroundStyle(Color.fogGray)
                .textCase(.uppercase)
                .tracking(1.2)

            ZStack {
                Circle()
                    .stroke(Color.softClay, lineWidth: 8)

                Circle()
                    .trim(from: 0, to: viewModel.progress)
                    .stroke(Color.teaAmber, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: viewModel.progress)

                VStack(spacing: 4) {
                    Text(formattedTime(viewModel.remainingSeconds))
                        .font(.chaDisplay)
                        .foregroundStyle(Color.deepForest)
                    Text(viewModel.teaName)
                        .font(.chaBody)
                        .foregroundStyle(Color.fogGray)
                }
            }
            .frame(width: 240, height: 240)
            .padding(.horizontal, 40)

            if viewModel.steepJustCompleted {
                VStack(spacing: 12) {
                    if showSteepNote {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Steep \(viewModel.currentSteepIndex + 1) notes")
                                .font(.chaLabel)
                                .foregroundStyle(Color.fogGray)
                            TextField("Any observations? (optional)", text: $currentSteepNote)
                                .font(.chaBody)
                                .foregroundStyle(Color.deepForest)
                                .padding(12)
                                .background(Color.offWhite)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .padding(.horizontal, 32)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }

                    Button(action: advanceToNextSteep) {
                        HStack {
                            Text(isLastSteep ? "Finish Brewing" : "Next Steep")
                            Image(systemName: "arrow.right")
                        }
                        .font(.chaH2)
                        .foregroundStyle(Color.offWhite)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 16)
                        .background(Color.teaAmber)
                        .clipShape(Capsule())
                    }
                }
            } else {
                HStack(spacing: 32) {
                    Button(action: togglePause) {
                        Circle()
                            .fill(Color.deepLeaf)
                            .frame(width: 72, height: 72)
                            .overlay(
                                Image(systemName: viewModel.isPaused ? "play.fill" : "pause.fill")
                                    .font(.system(size: 28))
                                    .foregroundStyle(Color.offWhite)
                            )
                    }

                    Button(action: { viewModel.skipToNextSteep() }) {
                        Circle()
                            .stroke(Color.fogGray.opacity(0.4), lineWidth: 1.5)
                            .frame(width: 56, height: 56)
                            .overlay(
                                Image(systemName: "forward.end.fill")
                                    .foregroundStyle(Color.fogGray)
                            )
                    }
                }
            }

            Spacer()

            Button(action: { viewModel.isRitualMode = true }) {
                HStack {
                    Image(systemName: "moon.stars")
                    Text("Switch to Ritual Mode")
                }
                .font(.chaBodySm)
                .foregroundStyle(Color.deepForest)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.offWhite)
                .clipShape(Capsule())
            }
            .padding(.bottom, 24)
        }
        .padding(.top, 40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.warmSand)
    }
    
    private var liveModeBody: some View {
        Group {
            if viewModel.isEnjoyingPhase {
                enjoyingPhaseBody
            } else {
                liveSteepingBody
            }
        }
    }

    private var liveSteepingBody: some View {
        VStack(spacing: 32) {
            Text("Steep \(viewModel.steeps.count + 1)")
                .font(.chaLabel)
                .foregroundStyle(Color.fogGray)
                .textCase(.uppercase)
                .tracking(1.2)

            ZStack {
                Circle()
                    .stroke(Color.softClay, lineWidth: 8)
                    .scaleEffect(breathe ? 1.03 : 1.0)
                    .opacity(breathe ? 0.6 : 1.0)
                    .animation(
                        .easeInOut(duration: 3).repeatForever(autoreverses: true),
                        value: breathe
                    )

                if viewModel.liveStartDate == nil {
                    Button(action: { viewModel.startLiveSteep() }) {
                        VStack(spacing: 8) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 32))
                            Text("Begin Steep")
                                .font(.chaH2)
                        }
                        .foregroundStyle(Color.deepLeaf)
                    }
                } else {
                    VStack(spacing: 4) {
                        Text(formattedTime(viewModel.liveElapsedSeconds))
                            .font(.chaDisplay)
                            .foregroundStyle(Color.deepForest)
                        Text(viewModel.teaName)
                            .font(.chaBody)
                            .foregroundStyle(Color.fogGray)
                    }
                }
            }
            .frame(width: 240, height: 240)
            .onAppear { breathe = true }

            if viewModel.liveStartDate != nil {
                Button(action: { viewModel.endLiveSteep() }) {
                    HStack {
                        Text("End Steep")
                        Image(systemName: "checkmark")
                    }
                    .font(.chaH2)
                    .foregroundStyle(Color.offWhite)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 16)
                    .background(Color.teaAmber)
                    .clipShape(Capsule())
                }
            }

            Spacer()
        }
        .padding(.top, 40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.warmSand)
    }

    private var enjoyingPhaseBody: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "cup.and.saucer.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color.teaAmber)

            VStack(spacing: 8) {
                Text("Enjoying")
                    .font(.chaDisplay)
                    .foregroundStyle(Color.deepForest)
                if let lastSteep = viewModel.steeps.last {
                    Text("Steep \(lastSteep.index) · \(lastSteep.formattedDuration)")
                        .font(.chaBody)
                        .foregroundStyle(Color.fogGray)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Notes for this steep")
                    .font(.chaLabel)
                    .foregroundStyle(Color.fogGray)
                TextField("Any observations? (optional)", text: $currentSteepNote)
                    .font(.chaBody)
                    .foregroundStyle(Color.deepForest)
                    .padding(12)
                    .background(Color.offWhite)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal, 32)

            Spacer()

            VStack(spacing: 12) {
                Button(action: startNextLiveSteep) {
                    HStack {
                        Text("Next Steep")
                        Image(systemName: "arrow.right")
                    }
                    .font(.chaH2)
                    .foregroundStyle(Color.offWhite)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.deepLeaf)
                    .clipShape(Capsule())
                }

                Button(action: finishLiveBrewing) {
                    Text("Finish Brewing")
                        .font(.chaBody)
                        .foregroundStyle(Color.fogGray)
                }
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.warmSand)
    }

    private func startNextLiveSteep() {
        if !currentSteepNote.isEmpty, let lastIndex = viewModel.steeps.indices.last {
            viewModel.steeps[lastIndex].notes = currentSteepNote
        }
        currentSteepNote = ""
        viewModel.isEnjoyingPhase = false
        // liveStartDate stays nil — user taps Begin Steep manually
    }

    private func finishLiveBrewing() {
        if !currentSteepNote.isEmpty, let lastIndex = viewModel.steeps.indices.last {
            viewModel.steeps[lastIndex].notes = currentSteepNote
        }
        currentSteepNote = ""
        path.append(BrewingStep.postSession)
    }
    
    private var ritualModeBody: some View {
        ZStack {
            Color.deepForest
                .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                Text(viewModel.ritualGuidanceText)
                    .font(.chaDisplay)
                    .foregroundStyle(Color.offWhite.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .scaleEffect(breathe ? 1.02 : 1.0)
                    .opacity(breathe ? 1.0 : 0.85)
                    .animation(
                        .easeInOut(duration: 4).repeatForever(autoreverses: true),
                        value: breathe
                    )

                Text(formattedTime(viewModel.remainingSeconds))
                    .font(.chaH1)
                    .foregroundStyle(Color.teaAmber)

                // Completion button in Ritual Mode
                if viewModel.steepJustCompleted {
                    Button(action: advanceToNextSteep) {
                        HStack {
                            Text(isLastSteep ? "Complete Ritual" : "Next Steep")
                            Image(systemName: "arrow.right")
                        }
                        .font(.chaH2)
                        .foregroundStyle(Color.deepForest)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.teaAmber)
                        .clipShape(Capsule())
                    }
                }

                Spacer()

                // Progress dots
                HStack(spacing: 12) {
                    ForEach(0..<viewModel.steeps.count, id: \.self) { index in
                        Circle()
                            .fill(index == viewModel.currentSteepIndex
                                  ? Color.teaAmber
                                  : Color.offWhite.opacity(0.3))
                            .frame(width: 8, height: 8)
                    }
                }

                // Switch back to Normal Mode
                Button(action: { viewModel.isRitualMode = false }) {
                    Text("Switch to Normal Mode")
                        .font(.chaBodySm)
                        .foregroundStyle(Color.offWhite.opacity(0.4))
                }
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 32)

            // Minimal pause control
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: togglePause) {
                        Image(systemName: viewModel.isPaused ? "play.fill" : "pause.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(Color.offWhite)
                            .padding(16)
                    }
                    .opacity(viewModel.steepJustCompleted ? 0 : 0.3)
                }
            }
            .padding(.trailing, 16)
            .padding(.bottom, 16)
        }
        .onAppear { breathe = true }
    }

    private func togglePause() {
        if viewModel.isPaused {
            viewModel.resumeTimer()
        } else {
            viewModel.pauseTimer()
        }
    }

    private func checkCompletion() {
        guard viewModel.brewingMode == .recipe else { return }
        if viewModel.isTimerRunning && viewModel.remainingSeconds <= 0 {
            viewModel.handleSteepCompletion()
            triggerHaptic()
            if !viewModel.isRitualMode {
                withAnimation(.spring()) { showSteepNote = true }
            }
        }
    }

    private func triggerHaptic() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    private func formattedTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }
    
    private var isLastSteep: Bool {
        viewModel.currentSteepIndex >= viewModel.steeps.count - 1
    }

    private func advanceToNextSteep() {
        // Save note to current steep before advancing
        if !currentSteepNote.isEmpty {
            let idx = viewModel.currentSteepIndex
            if idx < viewModel.steeps.count {
                viewModel.steeps[idx].notes = currentSteepNote
            }
        }
        currentSteepNote = ""
        showSteepNote = false

        if isLastSteep {
            path.append(BrewingStep.postSession)
        } else {
            viewModel.currentSteepIndex += 1
            viewModel.steepJustCompleted = false
            viewModel.startTimer()
        }
    }
}

#Preview {
    let vm = BrewingSessionViewModel()
    vm.teaName = "Da Hong Pao"
    vm.steeps = [SteepDraft(index: 1, durationSeconds: 45)]
    return NavigationStack {
        ActiveTimerView(viewModel: vm, path: .constant(NavigationPath()))
    }
}
