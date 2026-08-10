//
//  TeaAtlasView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 01/07/2026.
//

import SwiftUI
import MapKit
import SwiftData

struct TeaAtlasView: View {
    @Query private var sessions: [TeaSession]

    @State private var position: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 20.0, longitude: 105.0),
            span: MKCoordinateSpan(latitudeDelta: 80, longitudeDelta: 100)
        )
    )
    @State private var selectedAnnotation: TeaAtlasAnnotation? = nil

    private var annotations: [TeaAtlasAnnotation] {
        var grouped: [String: TeaAtlasAnnotation] = [:]

        for session in sessions {
            guard let origin = session.origin else { continue }
            guard let coord = coordinateForOrigin(
                country: origin.country,
                region: origin.region
            ) else { continue }

            let key = "\(origin.country)|\(origin.region)"
            if var existing = grouped[key] {
                existing.teaNames.append(session.teaName)
                grouped[key] = existing
            } else {
                grouped[key] = TeaAtlasAnnotation(
                    id: key,
                    country: origin.country,
                    region: origin.region,
                    coordinate: coord,
                    teaNames: [session.teaName]
                )
            }
        }
        return Array(grouped.values)
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Map(position: $position) {
                    ForEach(annotations) { annotation in
                        Annotation(
                            "",
                            coordinate: annotation.coordinate
                        ) {
                            TeaAtlasPin(
                                annotation: annotation,
                                isSelected: selectedAnnotation?.id == annotation.id
                            )
                            .onTapGesture {
                                withAnimation(.spring()) {
                                    selectedAnnotation = annotation
                                }
                            }
                        }
                    }
                }
                .mapStyle(.standard(elevation: .flat))

                // Detail card
                if let selected = selectedAnnotation {
                    TeaAtlasDetailCard(annotation: selected) {
                        withAnimation {
                            selectedAnnotation = nil
                        }
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }

                // Empty state overlay
                if annotations.isEmpty {
                    AtlasEmptyState()
                }
            }
            .ignoresSafeArea(edges: .bottom)
            .navigationTitle("Tea Atlas")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Annotation Model
struct TeaAtlasAnnotation: Identifiable {
    let id: String
    let country: String
    let region: String
    var coordinate: CLLocationCoordinate2D
    var teaNames: [String]
}

// MARK: - Pin View
struct TeaAtlasPin: View {
    let annotation: TeaAtlasAnnotation
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(isSelected ? Color.teaAmber : Color.deepLeaf)
                    .frame(width: isSelected ? 44 : 36, height: isSelected ? 44 : 36)
                    .shadow(color: Color.deepLeaf.opacity(0.3), radius: 6, x: 0, y: 3)

                Image(systemName: "leaf.fill")
                    .font(.system(size: isSelected ? 18 : 14))
                    .foregroundStyle(Color.offWhite)
            }
            .animation(.spring(), value: isSelected)

            if isSelected {
                Text(annotation.region.isEmpty ? annotation.country : annotation.region)
                    .font(.chaLabel)
                    .foregroundStyle(Color.deepForest)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.offWhite)
                    .clipShape(Capsule())
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            }
        }
    }
}

// MARK: - Detail Card
struct TeaAtlasDetailCard: View {
    let annotation: TeaAtlasAnnotation
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(annotation.region.isEmpty ? annotation.country : annotation.region)
                        .font(.chaH2)
                        .foregroundStyle(Color.deepForest)
                    // Only show country if region is different
                    if !annotation.region.isEmpty {
                        Text(annotation.country)
                            .font(.chaBodySm)
                            .foregroundStyle(Color.fogGray)
                    }
                }
                Spacer()
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.fogGray)
                        .font(.system(size: 22))
                }
            }

            Divider()

            Text("Teas from this origin:")
                .font(.chaLabel)
                .foregroundStyle(Color.fogGray)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(Set(annotation.teaNames)), id: \.self) { name in
                        Text(name)
                            .font(.chaLabel)
                            .foregroundStyle(Color.deepLeaf)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.softClay)
                            .clipShape(Capsule())
                    }
                }
            }
        }
        .padding(20)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: Color.deepLeaf.opacity(0.12), radius: 16, x: 0, y: 4)
    }
}

// MARK: - Empty State
struct AtlasEmptyState: View {
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "map")
                .font(.system(size: 28))
                .foregroundStyle(Color.fogGray.opacity(0.6))
            Text("No origins logged yet")
                .font(.chaH2)
                .foregroundStyle(Color.fogGray)
            Text("Add an origin when brewing to see it here.")
                .font(.chaBodySm)
                .foregroundStyle(Color.fogGray.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .padding(20)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 40)
    }
}

#Preview {
    TeaAtlasView()
        .modelContainer(for: TeaSession.self, inMemory: true)
}
