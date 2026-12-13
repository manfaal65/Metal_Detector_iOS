//
//  LiveDetectorHeroCard.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Primary instrument card on the Home screen linking to `LiveDetectorView`.
struct LiveDetectorHeroCard: View {
    let action: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.s12) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(AppColors.detectorIconBg)
                    .frame(width: 52, height: 52)
                    .overlay {
                        Image("ic_instrument_detector")
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 24, height: 24)
                            .foregroundStyle(AppColors.detectorIconFg)
                    }

                VStack(alignment: .leading, spacing: 3) {
                    Text("Live Detector")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text("Real-time magnetic field in µT")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(AppColors.textSecondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                }

                Spacer(minLength: AppSpacing.s8)

                MiniGaugeView()
            }
            .padding(AppSpacing.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                    .fill(AppColors.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                    .strokeBorder(
                        AppColors.brandBlue.opacity(colorScheme == .dark ? 0.55 : 0.45),
                        lineWidth: 1.25
                    )
            )
            .contentShape(RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
