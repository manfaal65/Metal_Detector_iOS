//
//  MDBadge.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Relative magnetic response pill. Always pairs the signal color dot with its text label.
struct MDSignalBadge: View {
    let level: SignalLevel

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(level.dotColor)
                .frame(width: 7, height: 7)
            Text(level.label)
                .font(AppTypography.caption)
                .foregroundStyle(level.badgeForeground)
                .lineLimit(1)
        }
        .padding(.horizontal, AppSpacing.s12)
        .padding(.vertical, 6)
        .background(Capsule().fill(level.badgeBackground))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(level.accessibilityLabel)
    }
}

/// Informational status badge styles for non-signal states.
enum MDStatusBadgeStyle: Sendable {
    case estimate
    case stable
}

/// Capsule status pill for non-signal states such as `Estimate` and `Stable`.
struct MDStatusBadge: View {
    let title: String
    let style: MDStatusBadgeStyle

    var body: some View {
        Text(title)
            .font(AppTypography.caption)
            .foregroundStyle(foregroundColor)
            .lineLimit(1)
            .padding(.horizontal, AppSpacing.s12)
            .padding(.vertical, 6)
            .background(Capsule().fill(backgroundColor))
    }

    private var foregroundColor: Color {
        switch style {
        case .estimate: AppColors.estimateBadgeForeground
        case .stable: AppColors.stableBadgeForeground
        }
    }

    private var backgroundColor: Color {
        switch style {
        case .estimate: AppColors.estimateBadgeBackground
        case .stable: AppColors.stableBadgeBackground
        }
    }
}
