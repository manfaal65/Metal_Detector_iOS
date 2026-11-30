//
//  AppSpacing.swift
//  Metal_Detector_iOS
//

import CoreFoundation

/// 4 pt spacing grid and standard control dimensions.
enum AppSpacing {
    // MARK: - 4 pt Grid
    static let s4: CGFloat = 4
    static let s8: CGFloat = 8
    static let s12: CGFloat = 12
    static let s16: CGFloat = 16
    static let s20: CGFloat = 20
    static let s24: CGFloat = 24
    static let s32: CGFloat = 32
    static let s40: CGFloat = 40

    // MARK: - Semantic Layout & Control Sizes
    static let screenMargin: CGFloat = 20
    static let cardPadding: CGFloat = 16
    static let buttonHeight: CGFloat = 54
    static let minTapTarget: CGFloat = 44
}

/// Standardized corner radii across cards, grouped lists, and controls.
enum AppRadius {
    static let card: CGFloat = 22
    static let groupedList: CGFloat = 18
    static let button: CGFloat = 16
    static let segmentedTrack: CGFloat = 12
    static let segmentedItem: CGFloat = 9
}
