//
//  MetalResponseCard.swift
//  Metal_Detector_iOS
//

import CoreFoundation
import Foundation
import SwiftUI

/// Primary Metal Identifier result card displaying response tier, signal change, and 3-stage bar.
struct MetalResponseCard: View {
    let tier: MetalResponseTier
    let deltaMicroTesla: Double

    private var accentColor: Color {
        switch tier {
        case .none: AppColors.detectorIconFg
        case .low: AppColors.signalLow
        case .medium: AppColors.signalMedium
        case .high: AppColors.signalHigh
        }
    }

    private var circleBackground: Color {
        switch tier {
        case .none: AppColors.detectorIconBg
        case .low: SignalLevel.low.badgeBackground
        case .medium: SignalLevel.medium.badgeBackground
        case .high: SignalLevel.high.badgeBackground
        }
    }

    private var cardBorderColor: Color {
        switch tier {
        case .none: AppColors.border
        case .low: AppColors.signalLow.opacity(0.45)
        case .medium: AppColors.signalMedium.opacity(0.45)
        case .high: AppColors.signalHigh.opacity(0.55)
        }
    }

    private var deltaPillText: String {
        if tier == .none {
            return String(format: "Signal change %.1f µT", abs(deltaMicroTesla))
        }
        let sign = deltaMicroTesla >= 0 ? "+" : ""
        return String(format: "Signal change %@%.1f µT", sign, deltaMicroTesla)
    }

    var body: some View {
        VStack(spacing: AppSpacing.s16) {
            Circle()
                .fill(circleBackground)
                .frame(width: 64, height: 64)
                .overlay {
                    if tier == .none {
                        MDAssetIcon(
                            assetName: "ic_search",
                            fallbackSystemName: "magnifyingglass",
                            size: 24,
                            weight: .semibold
                        )
                        .foregroundStyle(accentColor)
                    } else {
                        signalBarsIcon(litCount: tier.litBarCount, color: accentColor)
                    }
                }

            VStack(spacing: AppSpacing.s4) {
                Text(tier.title)
                    .mdTextStyle(.sectionTitle)
                    .multilineTextAlignment(.center)

                Text(tier.subtitle)
                    .font(.system(size: 15, weight: .regular))
                    .foregroundStyle(AppColors.textSecondary)
            }

            Text(deltaPillText)
                .font(AppTypography.caption)
                .monospacedDigit()
                .foregroundStyle(AppColors.textSecondary)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(Capsule().fill(AppColors.surface2))

            VStack(spacing: AppSpacing.s8) {
                HStack(spacing: AppSpacing.s8) {
                    ForEach(0..<3, id: \.self) { index in
                        Capsule()
                            .fill(index < tier.litBarCount ? accentColor : AppColors.surface2)
                            .frame(height: 6)
                    }
                }

                HStack {
                    Text("Low")
                    Spacer()
                    Text("Medium")
                    Spacer()
                    Text("High")
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(AppColors.textSecondary)
            }

            Rectangle()
                .fill(AppColors.border)
                .frame(height: 1)

            Text(tier.explanation)
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(AppColors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(AppSpacing.cardPadding)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                .fill(AppColors.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                .strokeBorder(cardBorderColor, lineWidth: 1.2)
        )
    }

    private func signalBarsIcon(litCount: Int, color: Color) -> some View {
        HStack(alignment: .bottom, spacing: 4) {
            ForEach(0..<3, id: \.self) { index in
                Capsule()
                    .fill(index < litCount ? color : color.opacity(0.28))
                    .frame(width: 4, height: CGFloat(8 + index * 6))
            }
        }
    }
}
