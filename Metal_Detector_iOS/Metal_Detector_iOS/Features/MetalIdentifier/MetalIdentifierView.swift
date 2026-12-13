//
//  MetalIdentifierView.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Magnetic response classifier screen matching the Metal Identifier design references.
struct MetalIdentifierView: View {
    @Environment(MagnetometerService.self) private var magnetometerService
    @Environment(SettingsStore.self) private var settingsStore
    @Environment(HistoryStore.self) private var historyStore
    @Environment(\.dismiss) private var dismiss

    @State private var didSaveSnapshot = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: AppSpacing.s16) {
                disclaimerBanner

                MetalResponseCard(
                    tier: magnetometerService.responseTier,
                    deltaMicroTesla: magnetometerService.deltaMicroTesla
                )

                SignalStabilityCard(
                    stabilityPercent: magnetometerService.stabilityPercent
                )

                IdentifierTelemetryCard(
                    currentMicroTesla: magnetometerService.currentMicroTesla,
                    baselineMicroTesla: magnetometerService.baselineMicroTesla,
                    deltaMicroTesla: magnetometerService.deltaMicroTesla
                )
            }
            .padding(.top, AppSpacing.s8)
            .padding(.bottom, AppSpacing.s20)
            .mdScreenMargin()
        }
        .mdCanvasBackground()
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .mdEnableInteractivePop()
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image("ic_chevron_right")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 18, height: 18)
                        .rotationEffect(.degrees(180))
                        .foregroundStyle(AppColors.outlineButtonText)
                        .frame(width: AppSpacing.minTapTarget, height: AppSpacing.minTapTarget)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Back")
            }

            ToolbarItem(placement: .principal) {
                Text("Metal Identifier")
                    .mdTextStyle(.headline)
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    rescan()
                } label: {
                    MDAssetIcon(
                        assetName: "ic_refresh",
                        fallbackSystemName: "arrow.clockwise",
                        size: 18,
                        weight: .semibold
                    )
                    .foregroundStyle(AppColors.outlineButtonText)
                    .frame(width: AppSpacing.minTapTarget, height: AppSpacing.minTapTarget)
                    .contentShape(Rectangle())
                }
                .accessibilityLabel("Scan again")
            }
        }
        .safeAreaInset(edge: .bottom) {
            bottomActionBar
        }
        .onAppear {
            if magnetometerService.sessionState == .idle {
                magnetometerService.startSession(sensitivity: settingsStore.sensitivity)
            }
        }
        .onDisappear {
            magnetometerService.stop()
        }
    }

    // MARK: - Subviews

    private var disclaimerBanner: some View {
        HStack(alignment: .top, spacing: AppSpacing.s12) {
            Image("ic_info")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 18, height: 18)
                .foregroundStyle(AppColors.outlineButtonText)
                .padding(.top, 1)

            Text("Measures magnetic response only. It can't tell gold, silver, copper or aluminium apart.")
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(AppColors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, AppSpacing.s16)
        .padding(.vertical, AppSpacing.s12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.button, style: .continuous)
                .fill(AppColors.infoBannerBg)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.button, style: .continuous)
                .strokeBorder(AppColors.infoBannerBorder, lineWidth: 1)
        )
    }

    private var bottomActionBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(AppColors.border)
                .frame(height: 1)

            HStack(spacing: AppSpacing.s12) {
                Button {
                    let record = magnetometerService.createIdentifierRecord()
                    historyStore.add(record)
                    didSaveSnapshot = true
                } label: {
                    HStack(spacing: AppSpacing.s8) {
                        MDAssetIcon(
                            assetName: "ic_bookmark",
                            fallbackSystemName: "bookmark",
                            size: 16,
                            weight: .semibold
                        )
                        Text(didSaveSnapshot ? "Saved" : "Save")
                    }
                }
                .buttonStyle(.md(.secondary, fullWidth: false))

                Button {
                    rescan()
                } label: {
                    HStack(spacing: AppSpacing.s8) {
                        MDAssetIcon(
                            assetName: "ic_refresh",
                            fallbackSystemName: "arrow.clockwise",
                            size: 16,
                            weight: .semibold
                        )
                        Text("Scan Again")
                    }
                }
                .buttonStyle(.md(.primary))
            }
            .padding(.horizontal, AppSpacing.screenMargin)
            .padding(.vertical, AppSpacing.s12)
            .background(AppColors.background)
        }
    }

    private func rescan() {
        didSaveSnapshot = false
        magnetometerService.recalibrateBaseline()
        magnetometerService.startSession(sensitivity: settingsStore.sensitivity)
    }
}

#Preview("Medium Response - Dark") {
    NavigationStack {
        MetalIdentifierView()
    }
    .environment(
        MagnetometerService(
            previewReading: 67.1,
            baseline: 46.2,
            min: 46.2,
            avg: 58.4,
            max: 67.1,
            peakDelta: 20.9,
            durationSeconds: 12,
            samples: [46.2, 67.1],
            stabilityPercent: 93
        )
    )
    .environment(SettingsStore())
    .environment(HistoryStore())
    .preferredColorScheme(.dark)
}

#Preview("Low Response - Light") {
    NavigationStack {
        MetalIdentifierView()
    }
    .environment(
        MagnetometerService(
            previewReading: 56.6,
            baseline: 46.2,
            min: 46.2,
            avg: 51.0,
            max: 56.6,
            peakDelta: 10.4,
            durationSeconds: 8,
            samples: [46.2, 56.6],
            stabilityPercent: 92
        )
    )
    .environment(SettingsStore())
    .environment(HistoryStore())
    .preferredColorScheme(.light)
}

#Preview("Steady - Dark") {
    NavigationStack {
        MetalIdentifierView()
    }
    .environment(
        MagnetometerService(
            previewReading: 47.4,
            baseline: 46.2,
            min: 46.2,
            avg: 46.9,
            max: 47.4,
            peakDelta: 1.2,
            durationSeconds: 6,
            samples: [46.2, 47.4],
            stabilityPercent: 97
        )
    )
    .environment(SettingsStore())
    .environment(HistoryStore())
    .preferredColorScheme(.dark)
}
