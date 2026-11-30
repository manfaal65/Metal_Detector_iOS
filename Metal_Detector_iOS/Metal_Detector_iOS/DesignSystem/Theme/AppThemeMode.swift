//
//  AppThemeMode.swift
//  Metal_Detector_iOS
//

import Foundation
import Observation
import SwiftUI

/// User-selectable appearance mode supporting equal-quality Light and Dark themes.
enum AppThemeMode: String, CaseIterable, Identifiable, Sendable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    var preferredColorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

/// Manages and persists the active theme mode across app launches.
@Observable
final class ThemeManager {
    private static let storageKey = "app_theme_mode"
    private let userDefaults: UserDefaults

    var mode: AppThemeMode {
        didSet {
            userDefaults.set(mode.rawValue, forKey: Self.storageKey)
        }
    }

    var preferredColorScheme: ColorScheme? {
        mode.preferredColorScheme
    }

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        if let rawValue = userDefaults.string(forKey: Self.storageKey),
           let savedMode = AppThemeMode(rawValue: rawValue) {
            self.mode = savedMode
        } else {
            self.mode = .system
        }
    }
}
