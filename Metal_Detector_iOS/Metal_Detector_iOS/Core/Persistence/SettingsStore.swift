//
//  SettingsStore.swift
//  Metal_Detector_iOS
//

import Foundation
import Observation

/// Persisted user preferences for audio, haptics, and detector sensitivity.
@Observable
final class SettingsStore {
    private enum Keys {
        static let audioEnabled = "settings_audio_enabled"
        static let hapticsEnabled = "settings_haptics_enabled"
        static let sensitivity = "settings_sensitivity"
    }

    private let userDefaults: UserDefaults

    var audioEnabled: Bool {
        didSet {
            userDefaults.set(audioEnabled, forKey: Keys.audioEnabled)
        }
    }

    var hapticsEnabled: Bool {
        didSet {
            userDefaults.set(hapticsEnabled, forKey: Keys.hapticsEnabled)
        }
    }

    var sensitivity: Double {
        didSet {
            userDefaults.set(sensitivity, forKey: Keys.sensitivity)
        }
    }

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.audioEnabled = userDefaults.object(forKey: Keys.audioEnabled) as? Bool ?? true
        self.hapticsEnabled = userDefaults.object(forKey: Keys.hapticsEnabled) as? Bool ?? true
        self.sensitivity = userDefaults.object(forKey: Keys.sensitivity) as? Double ?? 0.5
    }
}
