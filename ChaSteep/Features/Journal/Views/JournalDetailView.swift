//
//  JournalDetailView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 30/06/2026.
//
import SwiftUI
import SwiftData

struct JournalDetailView: View {
    @Bindable var session: TeaSession
    @Environment(\.modelContext) private var modelContext

    @State private var isEditing = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // MARK: - Header
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        if isEditing {
                            TextField("Tea Name", text: $session.teaName)
                                .font(.chaDisplay)
                                .foregroundStyle(Color.deepForest)
                        } else {
                            Text(session.teaName)
                                .font(.chaDisplay)
                                .foregroundStyle(Color.deepForest)
                        }
                        Spacer()
                        if session.isRitualMode {
                            HStack(spacing: 4) {
                                Image(systemName: "moon.stars.fill")
                                Text("Ritual")
                            }
                            .font(.chaLabel)
                            .foregroundStyle(Color.teaAmber)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.teaAmber.opacity(0.15))
                            .clipShape(Capsule())
                        }
                    }

                    if isEditing {
                        Menu {
                            ForEach(TeaType.allCases, id: \.self) { type in
                                Button(type.rawValue) { session.teaType = type }
                            }
                        } label: {
                            HStack {
                                Text(session.teaType.rawValue)
                                Image(systemName: "chevron.down").font(.system(size: 10))
                            }
                            .font(.chaBodySm)
                            .foregroundStyle(Color.teaAmber)
                        }
                    } else {
                        Text(session.teaType.rawValue)
                            .font(.chaBodySm)
                            .foregroundStyle(Color.fogGray)
                    }

                    Text(session.dateCreated.formatted(.dateTime.day().month(.wide).year()))
                        .font(.chaBodySm)
                        .foregroundStyle(Color.fogGray)

                    // Rating
                    HStack(spacing: 6) {
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: star <= session.rating ? "star.fill" : "star")
                                .font(.system(size: isEditing ? 22 : 16))
                                .foregroundStyle(star <= session.rating ? Color.teaAmber : Color.fogGray.opacity(0.3))
                                .onTapGesture {
                                    if isEditing { session.rating = star }
                                }
                        }
                        Spacer()
                    }
                    .padding(.top, 4)
                }
                .padding(20)
                .background(Color.offWhite)
                .clipShape(RoundedRectangle(cornerRadius: 20))

                // MARK: - Brew Parameters
                VStack(alignment: .leading, spacing: 12) {
                    Text("Brew Parameters")
                        .font(.chaH2)
                        .foregroundStyle(Color.deepForest)

                    if isEditing {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Method").font(.chaLabel).foregroundStyle(Color.fogGray)
                            BrewMethodPicker(selected: $session.brewMethod)
                        }

                        ParameterStepperRow(
                            label: "Water Temperature",
                            value: Binding(
                                get: { Double(session.waterTemperatureCelsius) },
                                set: { session.waterTemperatureCelsius = Int($0) }
                            ),
                            range: 60...100, step: 5, unit: "°C"
                        )
                        ParameterStepperRow(
                            label: "Water Volume",
                            value: Binding(
                                get: { Double(session.waterML) },
                                set: { session.waterML = Int($0) }
                            ),
                            range: 50...500, step: 10, unit: "ml"
                        )
                        ParameterStepperRow(
                            label: "Leaf Weight",
                            value: $session.teaWeightG,
                            range: 1...20, step: 0.5, unit: "g"
                        )
                    } else {
                        DetailRow(label: "Method", value: session.brewMethod.rawValue)
                        DetailRow(label: "Temperature", value: "\(session.waterTemperatureCelsius)°C")
                        DetailRow(label: "Water", value: "\(session.waterML)ml")
                        DetailRow(label: "Leaf Weight", value: String(format: "%.1fg", session.teaWeightG))
                    }

                    if let equipment = session.equipment {
                        DetailRow(label: "Vessel", value: "\(equipment.name) · \(equipment.volumeML)ml")
                    }

                    // Origin
                    if isEditing {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Origin Country").font(.chaLabel).foregroundStyle(Color.fogGray)
                            Menu {
                                Button("None") {
                                    if session.origin == nil {
                                        session.origin = TeaOrigin(country: "")
                                    }
                                    session.origin?.country = ""
                                    session.origin?.region = ""
                                }
                                ForEach(TeaOriginData.countryNames, id: \.self) { country in
                                    Button(country) {
                                        if session.origin == nil {
                                            session.origin = TeaOrigin(country: country)
                                        } else {
                                            session.origin?.country = country
                                        }
                                        session.origin?.region = ""
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(session.origin?.country.isEmpty == false ? session.origin!.country : "Select country")
                                        .foregroundStyle((session.origin?.country.isEmpty ?? true) ? Color.fogGray : Color.deepForest)
                                    Spacer()
                                    Image(systemName: "chevron.down").font(.system(size: 12)).foregroundStyle(Color.fogGray)
                                }
                                .font(.chaBody)
                                .padding(.horizontal, 16).padding(.vertical, 12)
                                .background(Color.warmSand)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }

                        if let country = session.origin?.country, !country.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Region").font(.chaLabel).foregroundStyle(Color.fogGray)
                                Menu {
                                    Button("General / Unspecified") { session.origin?.region = "" }
                                    ForEach(TeaOriginData.regions(for: country), id: \.self) { region in
                                        Button(region) { session.origin?.region = region }
                                    }
                                } label: {
                                    HStack {
                                        Text(session.origin?.region.isEmpty == false ? session.origin!.region : "General / Unspecified")
                                            .foregroundStyle((session.origin?.region.isEmpty ?? true) ? Color.fogGray : Color.deepForest)
                                        Spacer()
                                        Image(systemName: "chevron.down").font(.system(size: 12)).foregroundStyle(Color.fogGray)
                                    }
                                    .font(.chaBody)
                                    .padding(.horizontal, 16).padding(.vertical, 12)
                                    .background(Color.warmSand)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }
                    } else if let origin = session.origin {
                        DetailRow(label: "Origin", value: [origin.country, origin.region]
                            .filter { !$0.isEmpty }
                            .joined(separator: ", "))
                    }
                }
                .padding(20)
                .background(Color.offWhite)
                .clipShape(RoundedRectangle(cornerRadius: 20))

                // MARK: - Steeps
                if !session.steeps.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Steeps")
                            .font(.chaH2)
                            .foregroundStyle(Color.deepForest)

                        ForEach(session.steeps.sorted(by: { $0.index < $1.index })) { steep in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("Steep \(steep.index)")
                                        .font(.chaBody)
                                        .foregroundStyle(Color.deepForest)
                                    Spacer()
                                    if isEditing {
                                        HStack(spacing: 10) {
                                            Button(action: { steep.durationSeconds = max(5, steep.durationSeconds - 5) }) {
                                                Image(systemName: "minus.circle.fill").foregroundStyle(Color.deepLeaf)
                                            }
                                            Text(formattedDuration(steep.durationSeconds))
                                                .font(.chaBody)
                                                .foregroundStyle(Color.teaAmber)
                                                .frame(minWidth: 44)
                                            Button(action: { steep.durationSeconds += 5 }) {
                                                Image(systemName: "plus.circle.fill").foregroundStyle(Color.deepLeaf)
                                            }
                                        }
                                    } else {
                                        Text(formattedDuration(steep.durationSeconds))
                                            .font(.chaBody)
                                            .foregroundStyle(Color.teaAmber)
                                    }
                                }

                                if isEditing {
                                    TextField("Notes (optional)", text: Binding(
                                        get: { steep.notes },
                                        set: { steep.notes = $0 }
                                    ))
                                    .font(.chaBodySm)
                                    .foregroundStyle(Color.deepForest)
                                    .padding(8)
                                    .background(Color.warmSand)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                } else if !steep.notes.isEmpty {
                                    Text(steep.notes)
                                        .font(.chaBodySm)
                                        .foregroundStyle(Color.fogGray)
                                }
                            }
                            .padding(.vertical, 6)

                            if steep.index < session.steeps.count {
                                Divider()
                            }
                        }
                    }
                    .padding(20)
                    .background(Color.offWhite)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }

                // MARK: - Flavor Rose
                if session.flavorCaptured && !session.flavorMemory.isEmpty {
                    VStack(spacing: 12) {
                        Text("Flavor Profile")
                            .font(.chaH2)
                            .foregroundStyle(Color.deepForest)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        if isEditing {
                            FlavorRoseChart(profiles: $session.flavorMemory)
                            Text("Tap a flavor to adjust intensity")
                                .font(.chaLabel)
                                .foregroundStyle(Color.fogGray)
                        } else {
                            FlavorRoseChart(profiles: .constant(session.flavorMemory))
                        }
                    }
                    .padding(20)
                    .background(Color.offWhite)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                } else if !session.flavorCaptured {
                    HStack {
                        Image(systemName: "nosign")
                            .foregroundStyle(Color.fogGray)
                        Text("No flavor data recorded")
                            .font(.chaBodySm)
                            .foregroundStyle(Color.fogGray)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .background(Color.offWhite)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }

                // MARK: - Notes
                VStack(alignment: .leading, spacing: 8) {
                    Text("Notes")
                        .font(.chaH2)
                        .foregroundStyle(Color.deepForest)

                    if isEditing {
                        TextEditor(text: $session.notes)
                            .font(.chaBody)
                            .foregroundStyle(Color.deepForest)
                            .frame(minHeight: 80)
                            .padding(8)
                            .background(Color.warmSand)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    } else if !session.notes.isEmpty {
                        Text(session.notes)
                            .font(.chaBody)
                            .foregroundStyle(Color.deepForest)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        Text("No notes added")
                            .font(.chaBodySm)
                            .foregroundStyle(Color.fogGray)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .background(Color.offWhite)
                .clipShape(RoundedRectangle(cornerRadius: 20))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .padding(.bottom, 32)
        }
        .background(Color.warmSand)
        .navigationTitle(session.teaName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(isEditing ? "Done" : "Edit") {
                    if isEditing {
                        try? modelContext.save()
                    }
                    withAnimation { isEditing.toggle() }
                }
                .font(.chaBody)
                .foregroundStyle(Color.deepLeaf)
            }
        }
    }

    private func formattedDuration(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }
}

// MARK: - Detail Row
struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.chaBody)
                .foregroundStyle(Color.fogGray)
            Spacer()
            Text(value)
                .font(.chaBody)
                .foregroundStyle(Color.deepForest)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        JournalDetailView(session: {
            let s = TeaSession(
                teaName: "Da Hong Pao",
                teaType: .oolongTea,
                brewMethod: .gongfu,
                waterTemperatureCelsius: 95,
                waterML: 120,
                teaWeightG: 5.0,
                isRitualMode: true
            )
            s.rating = 4
            s.flavorCaptured = true
            s.flavorMemory = [
                FlavorProfile(tag: .floral, intensity: 3),
                FlavorProfile(tag: .woody, intensity: 2)
            ]
            s.notes = "Excellent roasty finish."
            return s
        }())
    }
    .modelContainer(for: TeaSession.self, inMemory: true)
}
