//
//  RootOrOnboarding.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 04/07/2026.
//

import SwiftUI

struct RootOrOnboarding: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false

    var body: some View {
        if hasCompletedOnboarding {
            RootView()
        } else {
            OnboardingView()
        }
    }
}

#Preview {
    RootOrOnboarding()
}
