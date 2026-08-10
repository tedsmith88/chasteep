//
//  FlavorRoseChart.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 22/06/2026.
//

import SwiftUI
import Darwin

// MARK: - Shared Angle Helper
func angleForIndex(_ index: Int, total: Int) -> Double {
    let slice = (2 * Double.pi) / Double(total)
    return slice * Double(index) - Double.pi / 2
}

// MARK: - Main View
struct FlavorRoseChart: View {
    @Binding var profiles: [FlavorProfile]
    let maxIntensity: Double = 3.0
    let size: CGFloat = 280

    var body: some View {
        ZStack {
            ForEach(1...3, id: \.self) { ring in
                RoseGridRing(
                    profileCount: profiles.count,
                    fraction: Double(ring) / 3.0,
                    size: size
                )
                .stroke(Color.fogGray.opacity(0.2), lineWidth: 0.5)
            }

            ForEach(profiles.indices, id: \.self) { index in
                RoseAxisLine(index: index, total: profiles.count, size: size)
            }

            RoseFilledShape(profiles: profiles, maxIntensity: maxIntensity, size: size)
                .fill(Color.deepLeaf.opacity(0.35))

            RoseFilledShape(profiles: profiles, maxIntensity: maxIntensity, size: size)
                .stroke(Color.teaAmber, lineWidth: 1.5)

            ForEach(profiles.indices, id: \.self) { index in
                RoseAxisLabel(
                    profile: profiles[index],
                    index: index,
                    total: profiles.count,
                    size: size
                ) {
                    incrementIntensity(at: index)
                }
            }
        }
        .frame(width: size, height: size)
    }

    private func incrementIntensity(at index: Int) {
        let current = profiles[index].intensity
        profiles[index].intensity = current >= Int(maxIntensity) ? 0 : current + 1
    }
}

// MARK: - Grid Ring
struct RoseGridRing: Shape {
    let profileCount: Int
    let fraction: Double
    let size: CGFloat

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = (size / 2) * CGFloat(fraction) * 0.75
        var path = Path()
        for i in 0..<profileCount {
            let angle = angleForIndex(i, total: profileCount)
            let point = CGPoint(
                x: center.x + CGFloat(cos(angle)) * radius,
                y: center.y + CGFloat(sin(angle)) * radius
            )
            if i == 0 { path.move(to: point) }
            else { path.addLine(to: point) }
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - Axis Line
struct RoseAxisLine: View {
    let index: Int
    let total: Int
    let size: CGFloat

    var body: some View {
        let center = CGPoint(x: size / 2, y: size / 2)
        let radius = (size / 2) * 0.75
        let angle = angleForIndex(index, total: total)
        let end = CGPoint(
            x: center.x + CGFloat(cos(angle)) * radius,
            y: center.y + CGFloat(sin(angle)) * radius
        )
        Path { path in
            path.move(to: center)
            path.addLine(to: end)
        }
        .stroke(Color.fogGray.opacity(0.3), lineWidth: 0.3)
        .frame(width: size, height: size)
    }
}

// MARK: - Filled Shape
struct RoseFilledShape: Shape {
    let profiles: [FlavorProfile]
    let maxIntensity: Double
    let size: CGFloat

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let maxRadius = (size / 2) * 0.75
        let minimumRadius = maxRadius * 0.08  // small center circle baseline

        var path = Path()

        for (i, profile) in profiles.enumerated() {
            let fraction = Double(profile.intensity) / maxIntensity
            // Always use at least minimumRadius so shape is always a closed polygon
            let radius = minimumRadius + (maxRadius - minimumRadius) * CGFloat(fraction)
            let angle = angleForIndex(i, total: profiles.count)
            let point = CGPoint(
                x: center.x + CGFloat(cos(angle)) * radius,
                y: center.y + CGFloat(sin(angle)) * radius
            )
            if i == 0 { path.move(to: point) }
            else { path.addLine(to: point) }
        }
        path.closeSubpath()
        return path
    }
}
// MARK: - Axis Label
struct RoseAxisLabel: View {
    let profile: FlavorProfile
    let index: Int
    let total: Int
    let size: CGFloat
    let onTap: () -> Void

    var body: some View {
        let labelRadius = (size / 2) * 0.92
        let angle = angleForIndex(index, total: total)
        let x = size / 2 + CGFloat(cos(angle)) * labelRadius
        let y = size / 2 + CGFloat(sin(angle)) * labelRadius

        Button(action: onTap) {
            VStack(spacing: 2) {
                Text(shortLabel(profile.tag))
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(
                        profile.intensity > 0 ? Color.deepLeaf : Color.fogGray
                    )
                    .multilineTextAlignment(.center)
                HStack(spacing: 2) {
                    ForEach(1...3, id: \.self) { level in
                        Circle()
                            .fill(level <= profile.intensity
                                  ? Color.teaAmber
                                  : Color.fogGray.opacity(0.3))
                            .frame(width: 4, height: 4)
                    }
                }
            }
            .frame(width: 52)
        }
        .position(x: x, y: y)
    }

    private func shortLabel(_ tag: FlavorTag) -> String {
        switch tag {
        case .mineralMarine:     return "Mineral\n& Marine"
        case .vegetalHerbaceous: return "Vegetal\n& Herb."
        case .fruityBerry:       return "Fruity\n& Berry"
        case .driedFruit:        return "Dried\nFruit"
        case .floral:            return "Floral"
        case .sweetCreamy:       return "Sweet\n& Creamy"
        case .grainBakery:       return "Grain\n& Bakery"
        case .nutty:             return "Nutty"
        case .spicy:             return "Spicy"
        case .woody:             return "Woody"
        case .earthy:            return "Earthy"
        case .roastedSmoky:      return "Roasted\n& Smoky"
        }
    }
}

// MARK: - Preview
#Preview {
    FlavorRoseChart(
        profiles: .constant(
            FlavorTag.allCases.map {
                FlavorProfile(tag: $0, intensity: Int.random(in: 0...3))
            }
        )
    )
    .padding()
    .background(Color.warmSand)
}
