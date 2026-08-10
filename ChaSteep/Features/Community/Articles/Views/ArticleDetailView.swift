//
//  ArticleDetailView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 04/07/2026.
//

import SwiftUI
import MapKit

struct ArticleDetailView: View {
    let article: Article
    @State private var showBrewSheet = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // Hero image
                Image(article.heroImageName)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 260)
                    .clipped()
                    .overlay(
                        LinearGradient(
                            colors: [Color.black.opacity(0.35), Color.clear],
                            startPoint: .bottom,
                            endPoint: .center
                        )
                    )

                VStack(alignment: .leading, spacing: 20) {
                    // Title block
                    VStack(alignment: .leading, spacing: 8) {
                        Text(article.title)
                            .font(.chaDisplay)
                            .foregroundStyle(Color.deepForest)

                        Text(article.subtitle)
                            .font(.chaBody)
                            .foregroundStyle(Color.fogGray)

                        HStack(spacing: 8) {
                            Text(article.date.formatted(.dateTime.day().month(.wide).year()))
                            Text("·")
                            Text("\(article.readTimeMinutes) min read")
                        }
                        .font(.chaLabel)
                        .foregroundStyle(Color.teaAmber)
                        .padding(.top, 4)
                    }

                    Divider()

                    // Content blocks
                    ForEach(Array(article.blocks.enumerated()), id: \.offset) { _, block in
                        ArticleBlockView(block: block)
                    }

                    // Linked brew CTA
                    if article.linkedBrewTitle != nil {
                        Button(action: { showBrewSheet = true }) {
                            HStack {
                                Image(systemName: "leaf.fill")
                                    .foregroundStyle(Color.teaAmber)
                                Text("Try the related brew")
                                    .font(.chaH2)
                                    .foregroundStyle(Color.offWhite)
                                Spacer()
                                Image(systemName: "arrow.right")
                                    .foregroundStyle(Color.offWhite)
                            }
                            .padding(20)
                            .background(Color.deepLeaf)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .padding(.top, 12)
                    }
                }
                .padding(20)
            }
        }
        .background(Color.warmSand)
        .navigationBarTitleDisplayMode(.inline)
        .ignoresSafeArea(edges: .top)
        .sheet(isPresented: $showBrewSheet) {
            if let brew = CommunityBrew.templates.first(where: { $0.title == article.linkedBrewTitle }) {
                LinkedBrewPreview(brew: brew)
            }
        }
    }
}

// MARK: - Block Renderer
struct ArticleBlockView: View {
    let block: ArticleBlock

    var body: some View {
        switch block {
        case .heading(let text):
            Text(text)
                .font(.chaH1)
                .foregroundStyle(Color.deepForest)
                .padding(.top, 8)

        case .paragraph(let text):
            Text(text)
                .font(.chaBody)
                .foregroundStyle(Color.deepForest)
                .lineSpacing(4)

        case .image(let name, let caption):
            VStack(spacing: 6) {
                Image(name)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .clipped()

                if let caption {
                    Text(caption)
                        .font(.chaBodySm)
                        .foregroundStyle(Color.fogGray)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
            }

        case .quote(let text, let attribution):
            VStack(alignment: .leading, spacing: 8) {
                Text(text)
                    .font(.chaH2)
                    .foregroundStyle(Color.deepLeaf)
                    .italic()

                if let attribution {
                    Text("— \(attribution)")
                        .font(.chaBodySm)
                        .foregroundStyle(Color.fogGray)
                }
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .background(Color.softClay.opacity(0.4))
            .overlay(
                Rectangle()
                    .fill(Color.teaAmber)
                    .frame(width: 3),
                alignment: .leading
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))

        case .mapLocation(let name, let coordinate):
            VStack(alignment: .leading, spacing: 8) {
                Text("Origin Location")
                    .font(.chaLabel)
                    .foregroundStyle(Color.fogGray)

                Map(position: .constant(.region(
                    MKCoordinateRegion(
                        center: coordinate,
                        span: MKCoordinateSpan(latitudeDelta: 8, longitudeDelta: 8)
                    )
                ))) {
                    Annotation(name, coordinate: coordinate) {
                        Circle()
                            .fill(Color.deepLeaf)
                            .frame(width: 20, height: 20)
                            .overlay(
                                Image(systemName: "leaf.fill")
                                    .font(.system(size: 10))
                                    .foregroundStyle(Color.offWhite)
                            )
                    }
                }
                .frame(height: 180)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .disabled(true)
            }
        }
    }
}

// MARK: - Linked Brew Preview Sheet
struct LinkedBrewPreview: View {
    let brew: CommunityBrew
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text(brew.teaName)
                    .font(.chaDisplay)
                    .foregroundStyle(Color.deepForest)

                Text(brew.desc)
                    .font(.chaBody)
                    .foregroundStyle(Color.fogGray)
                    .multilineTextAlignment(.center)

                VStack(spacing: 8) {
                    DetailRow(label: "Method", value: brew.brewMethod.rawValue)
                    DetailRow(label: "Temperature", value: "\(brew.waterTemperatureCelsius)°C")
                    DetailRow(label: "Water", value: "\(brew.waterML)ml")
                    DetailRow(label: "Leaf Weight", value: String(format: "%.1fg", brew.teaWeightG))
                }
                .padding(16)
                .background(Color.offWhite)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                Spacer()
            }
            .padding(20)
            .background(Color.warmSand)
            .navigationTitle("Related Brew")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(Color.deepLeaf)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        ArticleDetailView(article: Article.puerhArticle)
    }
}
