//
//  ArticlesListView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 04/07/2026.
//

import SwiftUI

struct ArticlesListView: View {
    @State private var selectedArticle: Article? = nil

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(Article.all) { article in
                    ArticleCard(article: article)
                        .onTapGesture {
                            selectedArticle = article
                        }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .navigationDestination(isPresented: Binding(
            get: { selectedArticle != nil },
            set: { if !$0 { selectedArticle = nil } }
        )) {
            if let article = selectedArticle {
                ArticleDetailView(article: article)
            }
        }
    }
}

// MARK: - Article Card
struct ArticleCard: View {
    let article: Article

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(article.heroImageName)
                .resizable()
                .scaledToFill()
                .frame(height: 160)
                .clipped()

            VStack(alignment: .leading, spacing: 6) {
                Text(article.title)
                    .font(.chaH2)
                    .foregroundStyle(Color.deepForest)

                Text(article.subtitle)
                    .font(.chaBodySm)
                    .foregroundStyle(Color.fogGray)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    Text(article.date.formatted(.dateTime.day().month(.wide)))
                    Text("·")
                    Text("\(article.readTimeMinutes) min read")
                }
                .font(.chaLabel)
                .foregroundStyle(Color.teaAmber)
                .padding(.top, 4)
            }
            .padding(16)
        }
        .background(Color.offWhite)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: Color.deepLeaf.opacity(0.08), radius: 10, x: 0, y: 4)
    }
}

#Preview {
    NavigationStack {
        ArticlesListView()
    }
}
