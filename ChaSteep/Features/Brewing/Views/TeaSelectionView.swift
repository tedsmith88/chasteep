//
//  TeaSelectionView.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 17/06/2026.
//

import SwiftUI

struct TeaSelectionView: View {
    @Bindable var viewModel: BrewingSessionViewModel
    @Binding var path: NavigationPath

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Progress
                BrewingProgressIndicator(currentStep: 2)
                    .frame(maxWidth: .infinity)

                // Section: Tea Details
                VStack(alignment: .leading, spacing: 16) {
                    SectionHeader(title: "Tea Details")

                    // Tea Name
                    ChaSteepTextField(
                        placeholder: "e.g. Da Hong Pao",
                        label: "Tea Name",
                        text: $viewModel.teaName
                    )

                    // Tea Type Picker
                    TeaTypePicker(selected: $viewModel.teaType)
                }

                // Section: Origin (Optional)
                VStack(alignment: .leading, spacing: 16) {
                    SectionHeader(title: "Origin (Optional)")

                    // Country Picker
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Country")
                            .font(.chaLabel)
                            .foregroundStyle(Color.fogGray)

                        Menu {
                            Button("None") {
                                viewModel.originCountry = ""
                                viewModel.originRegion = ""
                            }
                            ForEach(TeaOriginData.countryNames, id: \.self) { country in
                                Button(country) {
                                    viewModel.originCountry = country
                                    viewModel.originRegion = ""
                                }
                            }
                        } label: {
                            HStack {
                                Text(viewModel.originCountry.isEmpty ? "Select country" : viewModel.originCountry)
                                    .foregroundStyle(viewModel.originCountry.isEmpty ? Color.fogGray : Color.deepForest)
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .foregroundStyle(Color.fogGray)
                                    .font(.system(size: 12))
                            }
                            .font(.chaBody)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.offWhite)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }

                    // Region Picker
                    if !viewModel.originCountry.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Region")
                                .font(.chaLabel)
                                .foregroundStyle(Color.fogGray)

                            Menu {
                                Button("General / Unspecified") {
                                    viewModel.originRegion = ""
                                }
                                ForEach(TeaOriginData.regions(for: viewModel.originCountry), id: \.self) { region in
                                    Button(region) {
                                        viewModel.originRegion = region
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(viewModel.originRegion.isEmpty ? "General / Unspecified" : viewModel.originRegion)
                                        .foregroundStyle(viewModel.originRegion.isEmpty ? Color.fogGray : Color.deepForest)
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .foregroundStyle(Color.fogGray)
                                        .font(.system(size: 12))
                                }
                                .font(.chaBody)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(Color.offWhite)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 100)
        }
        .background(Color.warmSand)
        .navigationTitle("Select Tea")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            ContinueButton(title: "Continue", isDisabled: !viewModel.canProceedFromStep2) {
                path.append(BrewingStep.brewParameters)
            }
            .disabled(!viewModel.canProceedFromStep2)
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
            .background(Color.warmSand)
        }
    }
}

#Preview {
    NavigationStack {
        TeaSelectionView(
            viewModel: BrewingSessionViewModel(),
            path: .constant(NavigationPath())
        )
    }
}
