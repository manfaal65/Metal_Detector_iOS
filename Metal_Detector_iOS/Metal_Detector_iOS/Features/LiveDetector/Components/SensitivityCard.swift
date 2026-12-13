//
//  SensitivityCard.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Detector sensitivity adjustment card bound to `SettingsStore.sensitivity`.
struct SensitivityCard: View {
    @Binding var sensitivity: Double

    var body: some View {
        MDCard {
            VStack(spacing: AppSpacing.s8) {
                HStack {
                    Text("Sensitivity")
                        .mdTextStyle(.headline)
                    Spacer()
                    Text("\(Int((sensitivity * 100).rounded()))%")
                        .font(.system(size: 17, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(AppColors.outlineButtonText)
                }

                HStack(spacing: AppSpacing.s12) {
                    Text("Low")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(AppColors.textSecondary)

                    MDSlider(
                        value: $sensitivity,
                        in: 0...1,
                        step: 0.05,
                        accessibilityLabel: "Detector sensitivity"
                    )

                    Text("High")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(AppColors.textSecondary)
                }
            }
        }
    }
}
