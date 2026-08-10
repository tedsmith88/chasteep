//
//  EditProfileView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 04/07/2026.
//

import SwiftUI
import PhotosUI

struct EditProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var profileName: String
    @Binding var profileCity: String
    @Binding var profileImage: UIImage?

    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var tempName: String = ""
    @State private var tempCity: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        ZStack {
                            if let profileImage {
                                Image(uiImage: profileImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 100, height: 100)
                                    .clipShape(Circle())
                            } else {
                                Circle()
                                    .fill(Color.softClay)
                                    .frame(width: 100, height: 100)
                                    .overlay(
                                        Image(systemName: "camera.fill")
                                            .font(.system(size: 32))
                                            .foregroundStyle(Color.deepLeaf)
                                    )
                            }
                        }
                    }
                    .onChange(of: selectedPhotoItem) { _, newItem in
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self),
                               let image = UIImage(data: data) {
                                profileImage = image
                                saveProfileImage(image)
                            }
                        }
                    }

                    ChaSteepTextField(
                        placeholder: "Your name",
                        label: "Name",
                        text: $tempName
                    )

                    ChaSteepTextField(
                        placeholder: "e.g. Podgorica",
                        label: "City",
                        text: $tempCity
                    )
                }
                .padding(20)
            }
            .background(Color.warmSand)
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.fogGray)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        profileName = tempName.isEmpty ? "Tea Enthusiast" : tempName
                        profileCity = tempCity
                        dismiss()
                    }
                    .foregroundStyle(Color.deepLeaf)
                }
            }
            .onAppear {
                tempName = profileName
                tempCity = profileCity
            }
        }
    }

    private func saveProfileImage(_ image: UIImage) {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return }
        let path = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("profile_photo.jpg")
        try? data.write(to: path)
    }
}

#Preview {
    EditProfileView(
        profileName: .constant("Fedor"),
        profileCity: .constant("Podgorica"),
        profileImage: .constant(nil)
    )
}
