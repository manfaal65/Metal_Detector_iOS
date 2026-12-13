//
//  CompassView.swift
//  Metal_Detector_iOS
//

import Foundation
import SwiftUI

/// Compass heading and 3-axis magnetic field screen matching the Compass references.
struct CompassView: View {
    @Environment(CompassService.self) private var compassService
    @Environment(\.dismiss) private var dismiss

    @State private var showCalibrationInfo = false

    private var isUnreliable: Bool {
        compassService.calibrationState == .unreliable
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: AppSpacing.s16) {
                headingHeader

                if isUnreliable {
                    interferenceBanner
                }

                CompassDialView(heading: compassService.magneticHeading)
                    .padding(.vertical, AppSpacing.s8)

                CompassFieldCard(
                    vector: compassService.vector,
                    magnitude: compassService.fieldMagnitude,
                    isUnreliable: isUnreliable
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
                Text("Compass")
                    .mdTextStyle(.headline)
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showCalibrationInfo = true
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
                .accessibilityLabel("Compass calibration info")
            }
        }
        .safeAreaInset(edge: .bottom) {
            bottomBar
        }
        .sheet(isPresented: $showCalibrationInfo) {
            calibrationGuideSheet
        }
        .onAppear {
            compassService.start()
        }
        .onDisappear {
            compassService.stop()
        }
    }

    // MARK: - Subviews

    private var headingHeader: some View {
        HStack(alignment: .center) {
            HStack(alignment: .firstTextBaseline, spacing: AppSpacing.s8) {
                Text("\(Int(compassService.magneticHeading.rounded()))°")
                    .font(.system(size: 48, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(AppColors.textPrimary)

                Text(compassService.cardinalDirection)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(AppColors.textSecondary)
            }

            Spacer()

            if isUnreliable {
                Text("Unreliable")
                    .font(AppTypography.caption)
                    .foregroundStyle(SignalLevel.high.badgeForeground)
                    .padding(.horizontal, AppSpacing.s12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(SignalLevel.high.badgeBackground))
            } else {
                HStack(spacing: 6) {
                    Circle()
                        .fill(SignalLevel.low.dotColor)
                        .frame(width: 7, height: 7)
                    Text("Calibrated")
                        .font(AppTypography.caption)
                        .foregroundStyle(SignalLevel.low.badgeForeground)
                }
                .padding(.horizontal, AppSpacing.s12)
                .padding(.vertical, 6)
                .background(Capsule().fill(SignalLevel.low.badgeBackground))
            }
        }
    }

    private var interferenceBanner: some View {
        HStack(alignment: .top, spacing: AppSpacing.s12) {
            MDAssetIcon(
                assetName: "ic_warning",
                fallbackSystemName: "exclamationmark.triangle",
                size: 18,
                weight: .semibold
            )
            .foregroundStyle(AppColors.signalHigh)
            .padding(.top, 1)

            (
                Text("Magnetic interference. ")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)
                +
                Text("Move away from metal, magnets and electronics, then recalibrate.")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(AppColors.textSecondary)
            )
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, AppSpacing.s16)
        .padding(.vertical, AppSpacing.s12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.button, style: .continuous)
                .fill(AppColors.interferenceBannerBg)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.button, style: .continuous)
                .strokeBorder(AppColors.interferenceBannerBorder, lineWidth: 1)
        )
    }

    private var bottomBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(AppColors.border)
                .frame(height: 1)

            Button {
                compassService.recalibrate()
            } label: {
                HStack(spacing: AppSpacing.s8) {
                    MDAssetIcon(
                        assetName: "ic_crosshair",
                        fallbackSystemName: "scope",
                        size: 17,
                        weight: .semibold
                    )
                    Text(isUnreliable ? "Calibrate Compass" : "Recalibrate")
                }
            }
            .buttonStyle(.md(isUnreliable ? .primary : .secondary))
            .padding(.horizontal, AppSpacing.screenMargin)
            .padding(.vertical, AppSpacing.s12)
            .background(AppColors.background)
        }
    }

    private var calibrationGuideSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                MDCard {
                    VStack(alignment: .leading, spacing: AppSpacing.s8) {
                        Text("Compass Calibration")
                            .mdTextStyle(.headline)
                        Text("Earth's natural field is normally 25–65 µT. Strong magnets, steel, or electronics distort heading accuracy. Move to a clear area and tilt your iPhone in a figure-8 motion.")
                            .mdTextStyle(.supporting)
                    }
                }

                Button("Recalibrate Now") {
                    compassService.recalibrate()
                    showCalibrationInfo = false
                }
                .buttonStyle(.md(.primary))

                Spacer()
            }
            .padding(.top, AppSpacing.s16)
            .mdScreenMargin()
            .mdCanvasBackground()
            .navigationTitle("Compass Info")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        showCalibrationInfo = false
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview("Calibrated - Dark") {
    NavigationStack {
        CompassView()
    }
    .environment(
        CompassService(
            previewHeading: 24,
            vector: MagneticVector(x: 18.2, y: 12.6, z: -41.9),
            headingAccuracy: 5.0
        )
    )
    .preferredColorScheme(.dark)
}

#Preview("Unreliable - Dark") {
    NavigationStack {
        CompassView()
    }
    .environment(
        CompassService(
            previewHeading: 24,
            vector: MagneticVector(x: 61.4, y: -88.2, z: -97.3),
            headingAccuracy: -1
        )
    )
    .preferredColorScheme(.dark)
}

#Preview("Calibrated - Light") {
    NavigationStack {
        CompassView()
    }
    .environment(
        CompassService(
            previewHeading: 24,
            vector: MagneticVector(x: 18.2, y: 12.6, z: -41.9),
            headingAccuracy: 5.0
        )
    )
    .preferredColorScheme(.light)
}
