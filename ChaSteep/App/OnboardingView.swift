//
//  OnboardingView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 04/07/2026.
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @State private var currentPage: Int = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "leaf.fill",
            title: "Welcome to ChaSteep",
            subtitle: "A calm space for your tea ritual. Slow down, brew mindfully, and remember every cup."
        ),
        OnboardingPage(
            icon: "timer",
            title: "Brew, Journal, Discover",
            subtitle: "Guide your steeps with a ritual timer, capture flavor memories, and explore where your tea comes from."
        ),
        OnboardingPage(
            icon: "cup.and.saucer.fill",
            title: "Begin Your Journey",
            subtitle: "Every session becomes part of your story. Let's brew your first cup."
        )
    ]

    var body: some View {
        ZStack {
            Color.warmSand.ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    ForEach(pages.indices, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Progress dots
                HStack(spacing: 8) {
                    ForEach(pages.indices, id: \.self) { index in
                        Circle()
                            .fill(index == currentPage ? Color.deepLeaf : Color.fogGray.opacity(0.3))
                            .frame(width: index == currentPage ? 10 : 7, height: index == currentPage ? 10 : 7)
                            .animation(.easeInOut(duration: 0.2), value: currentPage)
                    }
                }
                .padding(.bottom, 32)

                // CTA
                Button(action: advance) {
                    HStack {
                        Text(currentPage == pages.count - 1 ? "Start Brewing" : "Continue")
                        Image(systemName: "arrow.right")
                    }
                    .font(.chaH2)
                    .foregroundStyle(Color.offWhite)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.deepLeaf)
                    .clipShape(Capsule())
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 20)

                if currentPage < pages.count - 1 {
                    Button(action: { hasCompletedOnboarding = true }) {
                        Text("Skip")
                            .font(.chaBodySm)
                            .foregroundStyle(Color.fogGray)
                    }
                    .padding(.bottom, 24)
                } else {
                    Color.clear.frame(height: 24 + 17) // keeps layout stable
                }
            }
        }
    }

    private func advance() {
        if currentPage < pages.count - 1 {
            withAnimation { currentPage += 1 }
        } else {
            hasCompletedOnboarding = true
        }
    }
}

// MARK: - Page Model
struct OnboardingPage {
    let icon: String
    let title: String
    let subtitle: String
}

// MARK: - Page View
struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Circle()
                .fill(Color.deepLeaf)
                .frame(width: 100, height: 100)
                .overlay(
                    Image(systemName: page.icon)
                        .font(.system(size: 40))
                        .foregroundStyle(Color.teaAmber)
                )

            VStack(spacing: 12) {
                Text(page.title)
                    .font(.chaDisplay)
                    .foregroundStyle(Color.deepForest)
                    .multilineTextAlignment(.center)

                Text(page.subtitle)
                    .font(.chaBody)
                    .foregroundStyle(Color.fogGray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Spacer()
            Spacer()
        }
    }
}

#Preview {
    OnboardingView()
}
