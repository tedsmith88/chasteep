//
//  TeawareSetupView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 17/06/2026.
//

import SwiftUI
import SwiftData

struct TeawareSetupView: View {
    @Bindable var viewModel: BrewingSessionViewModel
    @Binding var path: NavigationPath

    @Query private var savedEquipment: [TeaEquipment]
    
    @State private var showAddVessel = false

    private var allEquipment: [TeaEquipment] {
        let presets = TeaEquipment.presetEquipment
        return presets + savedEquipment.filter { !$0.isPreset }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Progress indicator
                BrewingProgressIndicator(currentStep: 1)

                // Subtitle
                Text("Select your brewing vessel for this session.")
                    .font(.chaBody)
                    .foregroundStyle(Color.fogGray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)

                // Equipment list
                VStack(spacing: 12) {
                    ForEach(allEquipment) { equipment in
                        EquipmentCard(
                            equipment: equipment,
                            isSelected: viewModel.selectedEquipment?.id == equipment.id,
                            isRecommended: equipment.name == viewModel.recommendedVessel
                        ) {
                            viewModel.selectedEquipment = equipment
                        }
                    }
                }
                .padding(.horizontal, 20)

                // Add new vessel
                // In body, update the button:
                Button(action: { showAddVessel = true }) {
                    HStack {
                        Image(systemName: "plus")
                        Text("ADD NEW VESSEL")
                    }
                    .font(.chaLabel)
                    .foregroundStyle(Color.deepForest)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .overlay(
                        Capsule()
                            .stroke(Color.deepForest, lineWidth: 1)
                    )
                }
                .sheet(isPresented: $showAddVessel) {
                    AddVesselView()
                }
                .padding(.top, 8)
            }
            .padding(.top, 16)
            .padding(.bottom, 100)
        }
        .background(Color.warmSand)
        .navigationTitle("Select Teaware")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
        }
        .safeAreaInset(edge: .bottom) {
            ContinueButton(title: "Continue") {
                path.append(BrewingStep.teaSelection)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
            .background(Color.warmSand)
            .onAppear {
                viewModel.reset()
            }
        }
    }
}

#Preview {
    NavigationStack {
        TeawareSetupView(
            viewModel: BrewingSessionViewModel(),
            path: .constant(NavigationPath())
        )
    }
    .modelContainer(for: TeaEquipment.self, inMemory: true)
}
