//
//  SignalStabilityCard.swift
//  Metal_Detector_iOS
//

import CoreFoundation
import SwiftUI

/// Displays signal stability percentage, progress bar, and guidance text.
struct SignalStabilityCard: View {
    let stabilityPercent: Int

    private var isTrustworthy: Bool {
        stabilityPercent >= 75
    }

    private var progressFraction: Double {
        Double(min(max(stabilityPercent, 0), 100)) / 100.0
    }

    var body: some View {
        MDCard {
            VStack(alignment: .leading, spacing: AppSpacing.s12) {
                HStack {
                    Text("Signal stability")
                        .mdTextStyle(.headline)

                    Spacer()

                    Text("\(stabilityPercent)%")
                        .font(AppTypography.caption)
                        .monospacedDigit()
                        .foregroundStyle(isTrustworthy ? SignalLevel.low.badgeForeground : SignalLevel.medium.badgeForeground)
                        .padding(.horizontal, AppSpacing.s12)
                        .padding(.vertical, 5)
                        .background(
                            Capsule().fill(
                                isTrustworthy ? SignalLevel.low.badgeBackground : SignalLevel.medium.badgeBackground
                            )
                        )
                }

                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(AppColors.surface2)
                            .frame(height: 8)

                        Capsule()
                            .fill(isTrustworthy ? AppColors.signalLow : AppColors.signalMedium)
                            .frame(width: max(geometry.size.width * progressFraction, 8), height: 8)
                    }
                }
                .frame(height: 8)

                Text(
                    isTrustworthy
                    ? "Stable. Readings are consistent enough to trust this result."
                    : "Varying. Hold the device steady for a more reliable reading."
                )
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(AppColors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
