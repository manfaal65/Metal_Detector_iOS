//
//  LiveDetectorView.swift
//  Metal_Detector_iOS
//

import Foundation
import SwiftUI
import UIKit

/// Real-time magnetic field detector screen matching `DesignRef/Background@2x.png`.
struct LiveDetectorView: View {
    @Environment(MagnetometerService.self) private var magnetometerService
    @Environment(SettingsStore.self) private var settingsStore
    @Environment(HistoryStore.self) private var historyStore
    @Environment(\.dismiss) private var dismiss

    @State private var showInfoSheet = false

    var body: some View {
        @Bindable var bindableSettings = settingsStore

        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                statusRow

                MagnetometerGaugeCard(
                    reading: magnetometerService.currentMicroTesla,
                    delta: magnetometerService.deltaMicroTesla,
                    signalLevel: magnetometerService.signalLevel,
                    isStable: magnetometerService.isStable
                )

                DetectorStatsCard(
                    minValue: magnetometerService.minMicroTesla,
                    avgValue: magnetometerService.avgMicroTesla,
                    maxValue: magnetometerService.maxMicroTesla,
                    peakDelta: magnetometerService.peakDeltaMicroTesla
                )

                LiveWaveformCard(samples: magnetometerService.waveformSamples)

                SensitivityCard(sensitivity: $bindableSettings.sensitivity)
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
                Text("Live Detector")
                    .mdTextStyle(.headline)
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showInfoSheet = true
                } label: {
                    Image("ic_info")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(AppColors.outlineButtonText)
                        .frame(width: AppSpacing.minTapTarget, height: AppSpacing.minTapTarget)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Detector info and calibration")
            }
        }
        .safeAreaInset(edge: .bottom) {
            bottomControlBar
        }
        .sheet(isPresented: $showInfoSheet) {
            calibrationSheet
        }
        .onAppear {
            if magnetometerService.sessionState == .idle {
                magnetometerService.startSession(sensitivity: settingsStore.sensitivity)
            }
        }
        .onChange(of: settingsStore.sensitivity) { _, newValue in
            magnetometerService.updateSensitivity(newValue)
        }
        .onDisappear {
            magnetometerService.stop()
        }
    }

    // MARK: - Subviews

    private var statusRow: some View {
        HStack {
            HStack(spacing: 6) {
                Circle()
                    .fill(statusDotColor)
                    .frame(width: 7, height: 7)
                Text(statusText)
                    .font(AppTypography.caption)
                    .monospacedDigit()
                    .foregroundStyle(statusTextColor)
            }
            .padding(.horizontal, AppSpacing.s12)
            .padding(.vertical, 6)
            .background(Capsule().fill(statusBgColor))

            Spacer()

            Text(String(format: "Baseline %.1f µT", magnetometerService.baselineMicroTesla))
                .font(.system(size: 13, weight: .regular))
                .monospacedDigit()
                .foregroundStyle(AppColors.textSecondary)
        }
    }

    private var bottomControlBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(AppColors.border)
                .frame(height: 1)

            HStack(spacing: AppSpacing.s12) {
                Button {
                    switch magnetometerService.sessionState {
                    case .scanning:
                        magnetometerService.pause()
                    case .paused:
                        magnetometerService.resume()
                    case .idle:
                        magnetometerService.startSession(sensitivity: settingsStore.sensitivity)
                    }
                } label: {
                    HStack(spacing: AppSpacing.s8) {
                        primaryActionIcon
                        Text(primaryActionTitle)
                    }
                }
                .buttonStyle(.md(.secondary))

                Button {
                    if let record = magnetometerService.stopAndCreateRecord() {
                        historyStore.add(record)
                    }
                } label: {
                    HStack(spacing: AppSpacing.s8) {
                        Image("ic_stop")
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 15, height: 15)
                        Text("Stop")
                    }
                }
                .buttonStyle(.md(.destructive))
                .disabled(magnetometerService.sessionState == .idle)
            }
            .padding(.horizontal, AppSpacing.screenMargin)
            .padding(.vertical, AppSpacing.s12)
            .background(AppColors.background)
        }
    }

    private var calibrationSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                MDCard {
                    VStack(alignment: .leading, spacing: AppSpacing.s8) {
                        Text("Ambient Baseline")
                            .mdTextStyle(.headline)
                        Text("Earth's natural magnetic field is typically 25–65 µT. Recalibrate away from electronics or ferrous objects to set a clean zero-delta reference.")
                            .mdTextStyle(.supporting)
                    }
                }

                Button("Recalibrate Baseline") {
                    magnetometerService.recalibrateBaseline()
                    showInfoSheet = false
                }
                .buttonStyle(.md(.primary))

                Spacer()
            }
            .padding(.top, AppSpacing.s16)
            .mdScreenMargin()
            .mdCanvasBackground()
            .navigationTitle("Calibration")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        showInfoSheet = false
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }

    // MARK: - Helpers

    @ViewBuilder
    private var primaryActionIcon: some View {
        if magnetometerService.sessionState == .scanning {
            Image("ic_pause")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 15, height: 15)
        } else if UIImage(named: "ic_play") != nil {
            Image("ic_play")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 15, height: 15)
        } else {
            Image(systemName: "play.fill")
                .font(.system(size: 14, weight: .semibold))
        }
    }

    private var primaryActionTitle: String {
        switch magnetometerService.sessionState {
        case .scanning: "Pause"
        case .paused: "Resume"
        case .idle: "Start"
        }
    }

    private var statusText: String {
        switch magnetometerService.sessionState {
        case .scanning: "Scanning · \(magnetometerService.formattedDuration)"
        case .paused: "Paused · \(magnetometerService.formattedDuration)"
        case .idle: "Ready · 00:00"
        }
    }

    private var statusDotColor: Color {
        switch magnetometerService.sessionState {
        case .scanning: SignalLevel.low.dotColor
        case .paused: SignalLevel.medium.dotColor
        case .idle: AppColors.textSecondary
        }
    }

    private var statusTextColor: Color {
        switch magnetometerService.sessionState {
        case .scanning: SignalLevel.low.badgeForeground
        case .paused: SignalLevel.medium.badgeForeground
        case .idle: AppColors.stableBadgeForeground
        }
    }

    private var statusBgColor: Color {
        switch magnetometerService.sessionState {
        case .scanning: SignalLevel.low.badgeBackground
        case .paused: SignalLevel.medium.badgeBackground
        case .idle: AppColors.stableBadgeBackground
        }
    }
}

private extension LiveDetectorView {
    static func previewService() -> MagnetometerService {
        MagnetometerService(
            previewReading: 68.4,
            baseline: 46.2,
            min: 41.2,
            avg: 52.7,
            max: 71.9,
            peakDelta: 25.7,
            durationSeconds: 42,
            samples: [
                44, 46, 45, 44, 48, 53, 55, 51, 47, 46,
                50, 57, 63, 64, 60, 54, 51, 56, 65, 69, 68.4
            ]
        )
    }
}

#Preview("Dark") {
    NavigationStack {
        LiveDetectorView()
    }
    .environment(LiveDetectorView.previewService())
    .environment(SettingsStore())
    .environment(HistoryStore())
    .preferredColorScheme(.dark)
}

#Preview("Light") {
    NavigationStack {
        LiveDetectorView()
    }
    .environment(LiveDetectorView.previewService())
    .environment(SettingsStore())
    .environment(HistoryStore())
    .preferredColorScheme(.light)
}
