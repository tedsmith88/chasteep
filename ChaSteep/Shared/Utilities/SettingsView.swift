//
//  SettingsView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 28/06/2026.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {

                    // App Info
                    VStack(alignment: .leading, spacing: 0) {
                        SettingsRow(icon: "info.circle", label: "Version", value: "1.0.0")
                        Divider().padding(.leading, 52)
                        SettingsRow(icon: "leaf", label: "Made with", value: "SwiftUI & 🫖")
                    }
                    .background(Color.offWhite)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // Coming Soon
                    VStack(alignment: .leading, spacing: 0) {
                        SettingsRow(icon: "bell", label: "Notifications", value: "Coming soon")
                        Divider().padding(.leading, 52)
                        SettingsRow(icon: "icloud", label: "Cloud Sync", value: "Coming soon")
                        Divider().padding(.leading, 52)
                        SettingsRow(icon: "app.badge", label: "Alternate Icon", value: "Coming soon")
                    }
                    .background(Color.offWhite)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    Text("ChaSteep v1.0 — Your ritual companion")
                        .font(.chaBodySm)
                        .foregroundStyle(Color.fogGray)
                        .multilineTextAlignment(.center)
                        .padding(.top, 8)
                }
                .padding(20)
            }
            .background(Color.warmSand)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.chaBody)
                        .foregroundStyle(Color.deepLeaf)
                }
            }
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Color.deepLeaf)
                .frame(width: 28)
            Text(label)
                .font(.chaBody)
                .foregroundStyle(Color.deepForest)
            Spacer()
            Text(value)
                .font(.chaBodySm)
                .foregroundStyle(Color.fogGray)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

#Preview {
    SettingsView()
}
