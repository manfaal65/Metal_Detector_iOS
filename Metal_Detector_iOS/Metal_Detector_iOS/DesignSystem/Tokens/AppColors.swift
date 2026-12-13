//
//  AppColors.swift
//  Metal_Detector_iOS
//

import CoreFoundation
import SwiftUI
import UIKit

extension UIColor {
    /// Creates a `UIColor` from a 24-bit RGB hex literal (e.g., `0x1677FF`).
    convenience init(hex: UInt32, alpha: CGFloat = 1.0) {
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: alpha)
    }
}

extension Color {
    /// Creates a `Color` from a 24-bit RGB hex literal (e.g., `0x1677FF`).
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }

    /// Creates a dynamic color that automatically adapts between Light and Dark appearances.
    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
        })
    }
}

/// Relative magnetic response level. Signal colours are strictly reserved for intensity
/// and must always be paired with a text label.
enum SignalLevel: String, CaseIterable, Identifiable, Sendable {
    case low
    case medium
    case high
    case peak

    var id: String { rawValue }

    var label: String {
        switch self {
        case .low: "Low"
        case .medium: "Medium"
        case .high: "High"
        case .peak: "Peak"
        }
    }

    var accessibilityLabel: String {
        "Magnetic response: \(label)"
    }

    var dotColor: Color {
        switch self {
        case .low: AppColors.signalLow
        case .medium: AppColors.signalMedium
        case .high: AppColors.signalHigh
        case .peak: AppColors.signalPeak
        }
    }

    var badgeBackground: Color {
        switch self {
        case .low: Color.adaptive(light: 0xD4F2E4, dark: 0x0D2E27)
        case .medium: Color.adaptive(light: 0xF3ECD2, dark: 0x2D2A1B)
        case .high: Color.adaptive(light: 0xF2E7DF, dark: 0x31221D)
        case .peak: Color.adaptive(light: 0xF3E4E9, dark: 0x311A24)
        }
    }

    var badgeForeground: Color {
        switch self {
        case .low: Color.adaptive(light: 0x1F6D45, dark: 0x6DD3A3)
        case .medium: Color.adaptive(light: 0x675200, dark: 0xF5D75B)
        case .high: Color.adaptive(light: 0xAB3D0C, dark: 0xF8AF6B)
        case .peak: Color.adaptive(light: 0x952B2F, dark: 0xFE778D)
        }
    }
}

/// Canonical color tokens for Light and Dark themes.
enum AppColors {
    // MARK: - Neutrals
    static let background = Color.adaptive(light: 0xF7F8FC, dark: 0x0A121F)
    static let surface = Color.adaptive(light: 0xFFFFFF, dark: 0x161F30)
    static let surface2 = Color.adaptive(light: 0xEEF3F9, dark: 0x1C293B)
    static let border = Color.adaptive(light: 0xE3EAF2, dark: 0x28374A)
    static let textPrimary = Color.adaptive(light: 0x101727, dark: 0xF9FAFC)
    static let textSecondary = Color.adaptive(light: 0x5B677D, dark: 0xA7B2C5)

    // MARK: - Brand & Instrument Accents
    /// Brand blue reserved for strokes, gauge arcs, highlights, and slider active tracks.
    static let brandBlue = Color(hex: 0x1677FF)
    /// Accessible blue fill for primary buttons so white 17 pt text clears 4.5:1 WCAG AA.
    static let primaryFill = Color(hex: 0x1068F5)
    static let accentCyan = Color.adaptive(light: 0x06B6D4, dark: 0x22D3EE)
    static let accentPurple = Color(hex: 0x755CFF)

    // MARK: - Relative Magnetic Signal Colours
    static let signalLow = Color(hex: 0x22C55E)
    static let signalMedium = Color(hex: 0xEAB308)
    static let signalHigh = Color(hex: 0xF97316)
    static let signalPeak = Color(hex: 0xEF4444)

    // MARK: - Buttons & Interactive Controls
    static let outlineButtonText = Color.adaptive(light: 0x1068F5, dark: 0x6DA5FF)
    static let textButtonForeground = Color.adaptive(light: 0x1068F5, dark: 0x6DA5FF)
    static let destructiveFill = Color.adaptive(light: 0xF4E3E9, dark: 0x301A26)
    static let destructiveText = Color.adaptive(light: 0xA9201E, dark: 0xFA8E9E)
    static let disabledFill = Color.adaptive(light: 0x97BEF9, dark: 0x0C3374)
    static let disabledText = Color.adaptive(light: 0xFFFFFF, dark: 0x6C7FA7)

    // MARK: - Status Badges
    static let estimateBadgeBackground = Color.adaptive(light: 0xD2E2FE, dark: 0x0C2345)
    static let estimateBadgeForeground = Color.adaptive(light: 0x0363C1, dark: 0x6EACFF)
    static let stableBadgeBackground = Color.adaptive(light: 0xE7EAF0, dark: 0x1E2738)
    static let stableBadgeForeground = Color.adaptive(light: 0x555B67, dark: 0xB8C0D4)

    // MARK: - Segmented Control, Toggle & Slider
    static let segmentedTrack = Color.adaptive(light: 0xE7EAEF, dark: 0x1E2738)
    static let segmentedActive = Color.adaptive(light: 0xFFFFFF, dark: 0x161F30)
    static let toggleOnTrack = Color(hex: 0x22C55E)
    static let toggleOffTrack = Color.adaptive(light: 0xCAD3E2, dark: 0x3B4B62)
    static let sliderActiveTrack = brandBlue
    static let sliderInactiveTrack = Color.adaptive(light: 0xC9D3E3, dark: 0x3A4C64)
    static let controlThumb = Color(hex: 0xFFFFFF)

    // MARK: - Home Instrument Icon Tiles & Pro Pill
    static let detectorIconBg = Color.adaptive(light: 0xDCEAFF, dark: 0x1B2E4B)
    static let detectorIconFg = Color.adaptive(light: 0x1677FF, dark: 0x6DA5FF)
    static let magnetIconBg = Color.adaptive(light: 0xECE7FF, dark: 0x272447)
    static let magnetIconFg = Color.adaptive(light: 0x6D4AFF, dark: 0x9B87FF)
    static let compassIconBg = Color.adaptive(light: 0xDCF3F7, dark: 0x153441)
    static let compassIconFg = Color.adaptive(light: 0x0891B2, dark: 0x22D3EE)
    static let coinIconBg = Color.adaptive(light: 0xF6EDD6, dark: 0x342E1B)
    static let coinIconFg = Color.adaptive(light: 0xA16207, dark: 0xFACC15)
    static let stoneIconBg = Color.adaptive(light: 0xF8E4D8, dark: 0x36241D)
    static let stoneIconFg = Color.adaptive(light: 0xC2410C, dark: 0xFB923C)
    static let guideIconBg = Color.adaptive(light: 0xDCF3E7, dark: 0x14342B)
    static let guideIconFg = Color.adaptive(light: 0x15803D, dark: 0x22C55E)

    static let proBadgeBg = Color.adaptive(light: 0xF5EBD0, dark: 0x2D2819)
    static let proBadgeFg = Color.adaptive(light: 0x9A6B00, dark: 0xF5C418)

    // MARK: - Recent Activity Solid Badges
    static let activityDetectorBg = Color(hex: 0x1677FF)
    static let activityCoinBg = Color(hex: 0xB4730A)
    static let activityCompassBg = Color(hex: 0x0891B2)
    static let activityStoneBg = Color(hex: 0xC2410C)

    // MARK: - Live Detector Gauge Muted Tracks
    static let gaugeMutedLow = Color.adaptive(light: 0xD7F3E3, dark: 0x173A2B)
    static let gaugeMutedMedium = Color.adaptive(light: 0xF5EBD0, dark: 0x4A3F1A)
    static let gaugeMutedHigh = Color.adaptive(light: 0xF8E4D8, dark: 0x55301B)
    static let gaugeMutedPeak = Color.adaptive(light: 0xF4DCE0, dark: 0x52212B)

    // MARK: - Metal Identifier & Compass Banners
    static let infoBannerBg = Color.adaptive(light: 0xE8F1FE, dark: 0x111E33)
    static let infoBannerBorder = Color.adaptive(light: 0xC6DDFC, dark: 0x1F3557)
    static let interferenceBannerBg = Color.adaptive(light: 0xFDF0E7, dark: 0x261B16)
    static let interferenceBannerBorder = Color.adaptive(light: 0xF7CEB2, dark: 0x573722)
    static let compassNeedleSouth = Color.adaptive(light: 0x94A3B8, dark: 0x475569)
}
