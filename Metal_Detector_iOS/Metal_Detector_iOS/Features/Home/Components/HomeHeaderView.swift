//
//  HomeHeaderView.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Top brand header bar on the Home screen with `Pro` pill and Settings shortcut.
struct HomeHeaderView: View {
    let isPro: Bool
    let onProTap: () -> Void
    let onSettingsTap: () -> Void

    var body: some View {
        HStack(spacing: AppSpacing.s12) {
            HStack(spacing: AppSpacing.s12) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(AppColors.detectorIconBg)
                    .frame(width: 40, height: 40)
                    .overlay {
                        Image("ic_instrument_detector")
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                            .foregroundStyle(AppColors.detectorIconFg)
                    }

                VStack(alignment: .leading, spacing: 1) {
                    Text("Metal Detector")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text("& EMF Scanner")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(AppColors.textSecondary)
                }
            }

            Spacer(minLength: AppSpacing.s8)

            Button(action: onProTap) {
                HStack(spacing: 6) {
                    Image("ic_pro_crown")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 15, height: 15)
                    Text(isPro ? "Pro Active" : "Pro")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundStyle(AppColors.proBadgeFg)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(AppColors.proBadgeBg))
                .frame(minHeight: AppSpacing.minTapTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isPro ? "Pro subscription active" : "Upgrade to Pro")

            Button(action: onSettingsTap) {
                Image("ic_tab_settings")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 22)
                    .foregroundStyle(AppColors.outlineButtonText)
                    .frame(width: AppSpacing.minTapTarget, height: AppSpacing.minTapTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open Settings")
        }
    }
}
