//
//  IdentifierTelemetryCard.swift
//  Metal_Detector_iOS
//

import Foundation
import SwiftUI

/// Three-column `Current | Baseline | Delta` telemetry card for Metal Identifier.
struct IdentifierTelemetryCard: View {
    let currentMicroTesla: Double
    let baselineMicroTesla: Double
    let deltaMicroTesla: Double

    private var deltaText: String {
        if abs(deltaMicroTesla) < 4.0 {
            return String(format: "%.1f", abs(deltaMicroTesla))
        }
        let sign = deltaMicroTesla >= 0 ? "+" : ""
        return String(format: "%@%.1f", sign, deltaMicroTesla)
    }

    var body: some View {
        MDCard {
            HStack(spacing: 0) {
                telemetryColumn(
                    title: "Current",
                    value: String(format: "%.1f", currentMicroTesla),
                    valueColor: AppColors.outlineButtonText
                )

                divider

                telemetryColumn(
                    title: "Baseline",
                    value: String(format: "%.1f", baselineMicroTesla),
                    valueColor: AppColors.textPrimary
                )

                divider

                telemetryColumn(
                    title: "Delta",
                    value: deltaText,
                    valueColor: AppColors.textPrimary
                )
            }
        }
    }

    private func telemetryColumn(title: String, value: String, valueColor: Color) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.s4) {
            Text(title)
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(AppColors.textSecondary)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.system(size: 20, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(valueColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text("µT")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(AppColors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppSpacing.s8)
    }

    private var divider: some View {
        Rectangle()
            .fill(AppColors.border)
            .frame(width: 1, height: 42)
    }
}
