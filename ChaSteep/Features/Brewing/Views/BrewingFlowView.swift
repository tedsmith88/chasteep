//
//  BrewingFlowView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 17/06/2026.
//

import SwiftUI
import SwiftData

struct BrewingFlowView: View {
    var viewModel: BrewingSessionViewModel
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            TeawareSetupView(viewModel: viewModel, path: $path)
                .navigationBarBackButtonHidden(true)
                .navigationDestination(for: BrewingStep.self) { step in
                    switch step {
                    case .teaSelection:
                        TeaSelectionView(viewModel: viewModel, path: $path)
                    case .brewParameters:
                        BrewParametersView(viewModel: viewModel, path: $path)
                    case .activeTimer:
                        ActiveTimerView(viewModel: viewModel, path: $path)
                    case .postSession:
                        PostSessionView(viewModel: viewModel, path: $path)
                    }
                }
        }
    }
}

#Preview {
    BrewingFlowView(viewModel: BrewingSessionViewModel())
        .modelContainer(for: TeaSession.self, inMemory: true)
}
