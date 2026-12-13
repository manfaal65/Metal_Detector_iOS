//
//  MetalGuideBannerCard.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Full-width informational banner card linking to `MetalGuideView`.
struct MetalGuideBannerCard: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            MDCard {
                HStack(spacing: AppSpacing.s12) {
                    Image("ic_instrument_guide")
                        .renderingMode(.original)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 44, height: 44)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Metal Guide")
                            .mdTextStyle(.headline)
                        Text("What a magnetometer can and can't sense")
                            .font(.system(size: 13, weight: .regular))
                            .foregroundStyle(AppColors.textSecondary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }

                    Spacer(minLength: AppSpacing.s8)

                    Image("ic_chevron_right")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 14, height: 14)
                        .foregroundStyle(AppColors.textSecondary)
                }
            }
            .contentShape(RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
