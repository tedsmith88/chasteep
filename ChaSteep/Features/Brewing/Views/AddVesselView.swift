//
//  AddVesselView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 01/07/2026.
//

import SwiftUI
import SwiftData

struct AddVesselView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var volumeML: Int = 150
    @State private var desc: String = ""

    var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    // Name
                    ChaSteepTextField(
                        placeholder: "e.g. My Yixing Pot",
                        label: "Vessel Name",
                        text: $name
                    )

                    // Volume
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Volume")
                            .font(.chaLabel)
                            .foregroundStyle(Color.fogGray)

                        ParameterStepperRow(
                            label: "Volume",
                            value: Binding(
                                get: { Double(volumeML) },
                                set: { volumeML = Int($0) }
                            ),
                            range: 50...1000,
                            step: 10,
                            unit: "ml"
                        )
                    }

                    // Description
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Description (optional)")
                            .font(.chaLabel)
                            .foregroundStyle(Color.fogGray)

                        TextEditor(text: $desc)
                            .font(.chaBody)
                            .foregroundStyle(Color.deepForest)
                            .frame(minHeight: 80)
                            .padding(12)
                            .background(Color.offWhite)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    // Preview card
                    if !name.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Preview")
                                .font(.chaLabel)
                                .foregroundStyle(Color.fogGray)

                            EquipmentCard(
                                equipment: TeaEquipment(
                                    name: name,
                                    volumeML: volumeML,
                                    desc: desc.isEmpty ? "Custom vessel" : desc
                                ),
                                isSelected: false,
                                isRecommended: false,
                                onTap: {}
                            )
                        }
                    }
                }
                .padding(20)
                .padding(.bottom, 100)
            }
            .background(Color.warmSand)
            .navigationTitle("Add Vessel")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .font(.chaBody)
                        .foregroundStyle(Color.fogGray)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") { saveVessel() }
                        .font(.chaBody)
                        .foregroundStyle(canSave ? Color.deepLeaf : Color.fogGray)
                        .disabled(!canSave)
                }
            }
            .safeAreaInset(edge: .bottom) {
                ContinueButton(title: "Save Vessel", isDisabled: !canSave) {
                    saveVessel()
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
                .background(Color.warmSand)
            }
        }
    }

    private func saveVessel() {
        let vessel = TeaEquipment(
            name: name,
            volumeML: volumeML,
            desc: desc.isEmpty ? "Custom vessel" : desc,
            isPreset: false
        )
        modelContext.insert(vessel)
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    AddVesselView()
        .modelContainer(for: TeaEquipment.self, inMemory: true)
}
