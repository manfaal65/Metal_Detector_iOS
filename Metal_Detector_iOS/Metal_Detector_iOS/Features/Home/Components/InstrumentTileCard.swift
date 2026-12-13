//
//  InstrumentTileCard.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Compact 2-column instrument card used in the Home grid.
struct InstrumentTileCard: View {
    let title: String
    let subtitle: String
    let assetName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            MDCard {
                VStack(alignment: .leading, spacing: 0) {
                    Image(assetName)
                        .renderingMode(.original)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)

                    Spacer(minLength: AppSpacing.s16)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(title)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.9)

                        Text(subtitle)
                            .font(.system(size: 13, weight: .regular))
                            .foregroundStyle(AppColors.textSecondary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
            }
            .contentShape(RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
