//
//  DetectorStatsCard.swift
//  Metal_Detector_iOS
//

import Foundation
import SwiftUI

/// Four-column telemetry summary card (`Min`, `Avg`, `Max`, `Peak Δ`).
struct DetectorStatsCard: View {
    let minValue: Double
    let avgValue: Double
    let maxValue: Double
    let peakDelta: Double

    var body: some View {
        MDCard {
            HStack(spacing: 0) {
                statColumn(title: "Min", value: String(format: "%.1f", minValue))
                divider
                statColumn(title: "Avg", value: String(format: "%.1f", avgValue))
                divider
                statColumn(title: "Max", value: String(format: "%.1f", maxValue))
                divider
                statColumn(title: "Peak Δ", value: String(format: "+%.1f", max(0, peakDelta)))
            }
        }
    }

    private func statColumn(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.s4) {
            Text(title)
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(AppColors.textSecondary)
            Text(value)
                .font(.system(size: 20, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(AppColors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppSpacing.s8)
    }

    private var divider: some View {
        Rectangle()
            .fill(AppColors.border)
            .frame(width: 1, height: 40)
    }
}
