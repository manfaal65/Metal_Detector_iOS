//
//  FeedbackEngine.swift
//  Metal_Detector_iOS
//

import Foundation

/// Coordinates audio tone pitch and tactile haptics for live magnetic responses.
final class FeedbackEngine {
    func triggerHaptic(for level: SignalLevel) {
        // CoreHaptics / UIImpactFeedbackGenerator implementation goes here.
        _ = level
    }

    func updateAudioTone(intensity: Double, enabled: Bool) {
        // AVAudioEngine tone synthesis implementation goes here.
        _ = (intensity, enabled)
    }
}
