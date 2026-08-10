//
//  BrewingComponents.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 17/06/2026.
//

import SwiftUI

// MARK: - Brewing Step Enum
enum BrewingStep: Hashable {
    case teaSelection
    case brewParameters
    case activeTimer
    case postSession
}

func vesselIcon(for name: String) -> String {
    switch name.lowercased() {
    case let n where n.contains("gaiwan"):   return "cup.and.saucer.fill"
    case let n where n.contains("kyusu"):    return "mug.fill"
    case let n where n.contains("yixing"):   return "drop.fill"
    case let n where n.contains("glass"):    return "wineglass"
    default:                                  return "plus.circle"
    }
}

// MARK: - Progress Indicator
struct BrewingProgressIndicator: View {
    let currentStep: Int
    let totalSteps = 5

    var body: some View {
        HStack(spacing: 8) {
            ForEach(1...totalSteps, id: \.self) { step in
                Circle()
                    .fill(step == currentStep ? Color.deepLeaf : Color.fogGray.opacity(0.4))
                    .frame(width: step == currentStep ? 10 : 7, height: step == currentStep ? 10 : 7)
                    .animation(.easeInOut(duration: 0.2), value: currentStep)
            }
        }
    }
}

// MARK: - Continue Button
struct ContinueButton: View {
    let title: String
    var isDisabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                Image(systemName: "arrow.right")
            }
            .font(.chaH2)
            .foregroundStyle(Color.offWhite)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isDisabled ? Color.fogGray : Color.deepLeaf)
            .clipShape(Capsule())
            .shadow(color: Color.deepLeaf.opacity(isDisabled ? 0 : 0.15),
                    radius: 12, x: 0, y: 4)
        }
        .disabled(isDisabled)
    }
}

// MARK: - Equipment Card
struct EquipmentCard: View {
    let equipment: TeaEquipment
    let isSelected: Bool
    let isRecommended: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                Circle()
                    .fill(Color.softClay)
                    .frame(width: 52, height: 52)
                    .overlay(
                        Image(systemName: vesselIcon(for: equipment.name))
                            .foregroundStyle(Color.deepLeaf)
                            .font(.system(size: 20))
                    )

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(equipment.name)
                            .font(.chaH2)
                            .foregroundStyle(Color.deepForest)
                        Text("\(equipment.volumeML)ml")
                            .font(.chaLabel)
                            .foregroundStyle(Color.teaAmber)
                    }
                    if isRecommended {
                        Text("Recommended")
                            .font(.chaLabel)
                            .foregroundStyle(Color.offWhite)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.deepLeaf)
                            .clipShape(Capsule())
                    }
                    Text(equipment.desc)
                        .font(.chaBodySm)
                        .foregroundStyle(Color.fogGray)
                        .lineLimit(2)
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.teaAmber)
                        .font(.system(size: 22))
                } else {
                    Circle()
                        .stroke(Color.fogGray.opacity(0.4), lineWidth: 1.5)
                        .frame(width: 22, height: 22)
                }
            }
            .padding(16)
            .background(Color.offWhite)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isRecommended && !isSelected ? Color.teaAmber.opacity(0.4) : isSelected ? Color.deepLeaf : Color.clear, lineWidth: 2)
            )
            .shadow(color: Color.deepLeaf.opacity(0.06), radius: 8, x: 0, y: 4)
        }
    }
}

// MARK: - Section Header
struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.chaH2)
            .foregroundStyle(Color.deepForest)
    }
}

// MARK: - Custom Text Field
struct ChaSteepTextField: View {
    let placeholder: String
    let label: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.chaLabel)
                .foregroundStyle(Color.fogGray)

            TextField(placeholder, text: $text)
                .font(.chaBody)
                .foregroundStyle(Color.deepForest)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.offWhite)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .shadow(color: Color.deepLeaf.opacity(0.06),
                        radius: 6, x: 0, y: 2)
        }
    }
}

// MARK: - Tea Type Picker
struct TeaTypePicker: View {
    @Binding var selected: TeaType

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Tea Type")
                .font(.chaLabel)
                .foregroundStyle(Color.fogGray)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(TeaType.allCases, id: \.self) { type in
                        Button(action: { selected = type }) {
                            Text(type.rawValue)
                                .font(.chaLabel)
                                .foregroundStyle(
                                    selected == type ? Color.offWhite : Color.deepForest
                                )
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(
                                    selected == type ? Color.deepLeaf : Color.offWhite
                                )
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Brew Method Picker
struct BrewMethodPicker: View {
    @Binding var selected: BrewMethod

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(BrewMethod.allCases, id: \.self) { method in
                    Button(action: { selected = method }) {
                        Text(method.rawValue)
                            .font(.chaLabel)
                            .foregroundStyle(
                                selected == method ? Color.offWhite : Color.deepForest
                            )
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                selected == method ? Color.deepLeaf : Color.offWhite
                            )
                            .clipShape(Capsule())
                    }
                }
            }
        }
    }
}

// MARK: - Parameter Stepper Row
struct ParameterStepperRow: View {
    let label: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let unit: String

    var body: some View {
        HStack {
            Text(label)
                .font(.chaBody)
                .foregroundStyle(Color.deepForest)

            Spacer()

            HStack(spacing: 12) {
                Button(action: { value = max(range.lowerBound, value - step) }) {
                    Image(systemName: "minus.circle.fill")
                        .foregroundStyle(Color.deepLeaf)
                }

                Text(formattedValue)
                    .font(.chaBody)
                    .foregroundStyle(Color.teaAmber)
                    .frame(minWidth: 50)

                Button(action: { value = min(range.upperBound, value + step) }) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(Color.deepLeaf)
                }
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(Color.offWhite)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var formattedValue: String {
        if step.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(value))\(unit)"
        } else {
            return String(format: "%.1f%@", value, unit)
        }
    }
}

// MARK: - Steep Row
struct SteepRow: View {
    let steep: SteepDraft
    let onIncrement: () -> Void
    let onDecrement: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack {
            Text("Steep \(steep.index)")
                .font(.chaBody)
                .foregroundStyle(Color.deepForest)

            Spacer()

            HStack(spacing: 12) {
                Button(action: onDecrement) {
                    Image(systemName: "minus.circle.fill")
                        .foregroundStyle(Color.deepLeaf)
                }

                Text(steep.formattedDuration)
                    .font(.chaBody)
                    .foregroundStyle(Color.teaAmber)
                    .frame(minWidth: 44)

                Button(action: onIncrement) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(Color.deepLeaf)
                }

                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundStyle(Color.mutedRed)
                        .font(.system(size: 14))
                }
                .padding(.leading, 4)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(Color.offWhite)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
