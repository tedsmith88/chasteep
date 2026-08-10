//
//  BrewParametersView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 18/06/2026.
//

import SwiftUI

struct BrewParametersView: View {
    @Bindable var viewModel: BrewingSessionViewModel
    @Binding var path: NavigationPath

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                BrewingProgressIndicator(currentStep: 3)
                    .frame(maxWidth: .infinity)
                
                // Mode Picker
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader(title: "Brewing Style")
                    Picker("", selection: $viewModel.brewingMode) {
                        Text("Recipe").tag(BrewingSessionViewModel.BrewingMode.recipe)
                        Text("Live").tag(BrewingSessionViewModel.BrewingMode.live)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: viewModel.brewingMode) { _, newMode in
                        if newMode == .live {
                            viewModel.steeps = []
                        } else if viewModel.steeps.isEmpty {
                            viewModel.steeps = [SteepDraft(index: 1, durationSeconds: 30)]
                        }
                    }

                    if viewModel.brewingMode == .live {
                        Text("Steep durations will be recorded live as you brew — no need to set times in advance.")
                            .font(.chaBodySm)
                            .foregroundStyle(Color.fogGray)
                    }
                }

                // Section: Brew Method
                VStack(alignment: .leading, spacing: 16) {
                    SectionHeader(title: "Brew Method")
                    BrewMethodPicker(selected: $viewModel.brewMethod)
                }

                // Section: Base Parameters
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Base Parameters")

                    ParameterStepperRow(
                        label: "Water Temperature",
                        value: Binding(
                            get: { Double(viewModel.waterTemperatureCelsius) },
                            set: { viewModel.waterTemperatureCelsius = Int($0) }
                        ),
                        range: 60...100,
                        step: 5,
                        unit: "°C"
                    )

                    ParameterStepperRow(
                        label: "Water Volume",
                        value: Binding(
                            get: { Double(viewModel.waterML) },
                            set: { viewModel.waterML = Int($0) }
                        ),
                        range: 50...500,
                        step: 10,
                        unit: "ml"
                    )

                    ParameterStepperRow(
                        label: "Leaf Weight",
                        value: $viewModel.teaWeightG,
                        range: 1...20,
                        step: 0.5,
                        unit: "g"
                    )
                }

                // Section: Steeps
                if viewModel.brewingMode == .recipe {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            SectionHeader(title: "Steeps")
                            Spacer()
                            Button(action: addSteep) {
                                HStack(spacing: 4) {
                                    Image(systemName: "plus")
                                    Text("Add steep")
                                }
                                .font(.chaLabel)
                                .foregroundStyle(Color.deepLeaf)
                            }
                        }
                    }

                    VStack(spacing: 8) {
                        ForEach(viewModel.steeps) { steep in
                            SteepRow(
                                steep: steep,
                                onIncrement: { incrementSteep(steep) },
                                onDecrement: { decrementSteep(steep) },
                                onDelete: { deleteSteep(steep) }
                            )
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 100)
        }
        .background(Color.warmSand)
        .navigationTitle("Brew Parameters")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            ContinueButton(title: "Continue") {
                path.append(BrewingStep.activeTimer)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
            .background(Color.warmSand)
        }
    }

    // MARK: - Steep Logic
    private func addSteep() {
        let nextIndex = viewModel.steeps.count + 1
        viewModel.steeps.append(SteepDraft(index: nextIndex, durationSeconds: 30))
    }

    private func deleteSteep(_ steep: SteepDraft) {
        viewModel.steeps.removeAll { $0.id == steep.id }
        reindexSteeps()
    }

    private func incrementSteep(_ steep: SteepDraft) {
        guard let idx = viewModel.steeps.firstIndex(where: { $0.id == steep.id }) else { return }
        viewModel.steeps[idx].durationSeconds += 5
    }

    private func decrementSteep(_ steep: SteepDraft) {
        guard let idx = viewModel.steeps.firstIndex(where: { $0.id == steep.id }) else { return }
        viewModel.steeps[idx].durationSeconds = max(5, viewModel.steeps[idx].durationSeconds - 5)
    }

    private func reindexSteeps() {
        for i in viewModel.steeps.indices {
            viewModel.steeps[i].index = i + 1
        }
    }
}

#Preview {
    NavigationStack {
        BrewParametersView(
            viewModel: BrewingSessionViewModel(),
            path: .constant(NavigationPath())
        )
    }
}
