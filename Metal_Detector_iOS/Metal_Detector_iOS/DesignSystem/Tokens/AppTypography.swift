//
//  AppTypography.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Semantic text styles aligned with the SF Pro instrument scale.
enum MDTextStyle: Sendable {
    case reading
    case readingUnit
    case largeTitle
    case sectionTitle
    case headline
    case supporting
    case caption
    case overline
}

/// SF Pro font tokens for readings, hierarchy, and controls.
enum AppTypography {
    static let reading = Font.system(size: 48, weight: .semibold, design: .default).monospacedDigit()
    static let readingUnit = Font.system(size: 20, weight: .regular)
    static let largeTitle = Font.system(size: 34, weight: .bold)
    static let sectionTitle = Font.system(size: 22, weight: .bold)
    static let headline = Font.system(size: 17, weight: .semibold)
    static let supporting = Font.system(size: 15, weight: .regular)
    static let caption = Font.system(size: 13, weight: .semibold)
    static let overline = Font.system(size: 11, weight: .semibold)
}

private struct MDTextStyleModifier: ViewModifier {
    let style: MDTextStyle
    let color: Color?

    func body(content: Content) -> some View {
        switch style {
        case .reading:
            content
                .font(AppTypography.reading)
                .monospacedDigit()
                .foregroundStyle(color ?? AppColors.textPrimary)
        case .readingUnit:
            content
                .font(AppTypography.readingUnit)
                .foregroundStyle(color ?? AppColors.textSecondary)
        case .largeTitle:
            content
                .font(AppTypography.largeTitle)
                .foregroundStyle(color ?? AppColors.textPrimary)
        case .sectionTitle:
            content
                .font(AppTypography.sectionTitle)
                .foregroundStyle(color ?? AppColors.textPrimary)
        case .headline:
            content
                .font(AppTypography.headline)
                .foregroundStyle(color ?? AppColors.textPrimary)
        case .supporting:
            content
                .font(AppTypography.supporting)
                .foregroundStyle(color ?? AppColors.textSecondary)
        case .caption:
            content
                .font(AppTypography.caption)
                .foregroundStyle(color ?? AppColors.textPrimary)
        case .overline:
            content
                .font(AppTypography.overline)
                .textCase(.uppercase)
                .tracking(0.8)
                .foregroundStyle(color ?? AppColors.textSecondary)
        }
    }
}

extension View {
    /// Applies a canonical Metal Detector typography token and optional color override.
    func mdTextStyle(_ style: MDTextStyle, color: Color? = nil) -> some View {
        modifier(MDTextStyleModifier(style: style, color: color))
    }
}
