//
//  MDCard.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Primary surface card container (16 pt padding, 22 pt radius, 1 pt border).
struct MDCard<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(AppSpacing.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                    .fill(AppColors.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                    .strokeBorder(AppColors.border, lineWidth: 1)
            )
    }
}

/// Grouped list container (18 pt radius, surface fill, 1 pt border).
struct MDGroupedList<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.groupedList, style: .continuous)
                .fill(AppColors.surface)
        )
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.groupedList, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.groupedList, style: .continuous)
                .strokeBorder(AppColors.border, lineWidth: 1)
        )
    }
}

/// 1 pt hairline divider for `MDGroupedList` rows.
struct MDGroupedListDivider: View {
    var body: some View {
        Rectangle()
            .fill(AppColors.border)
            .frame(height: 1)
    }
}

extension View {
    /// Applies the standard 20 pt horizontal screen margin.
    func mdScreenMargin() -> some View {
        padding(.horizontal, AppSpacing.screenMargin)
    }

    /// Applies the adaptive full-bleed canvas background.
    func mdCanvasBackground() -> some View {
        background(AppColors.background.ignoresSafeArea())
    }
}
