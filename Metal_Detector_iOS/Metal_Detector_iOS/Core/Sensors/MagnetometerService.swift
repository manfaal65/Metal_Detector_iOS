//
//  MagnetometerService.swift
//  Metal_Detector_iOS
//

import CoreMotion
import Foundation
import Observation

/// Session lifecycle for the Live Detector instrument.
enum DetectorSessionState: Sendable {
    case idle
    case scanning
    case paused
}

/// Magnetic response classification for the Metal Identifier tool.
enum MetalResponseTier: Sendable {
    case none
    case low
    case medium
    case high

    var title: String {
        switch self {
        case .none: "No significant response"
        case .low: "Low magnetic response"
        case .medium: "Medium magnetic response"
        case .high: "High magnetic response"
        }
    }

    var subtitle: String {
        switch self {
        case .none: "Magnetic field is steady"
        case .low, .medium, .high: "Magnetic field detected"
        }
    }

    var explanation: String {
        switch self {
        case .none:
            "No nearby magnetic material was sensed. Non-magnetic metals such as gold, silver, copper and aluminium produce no measurable response."
        case .low:
            "A small disturbance. This can come from a small steel part, a magnet, or a nearby electronic device."
        case .medium:
            "A clear disturbance, often caused by iron or steel. This scan can't tell you which material it is."
        case .high:
            "A strong magnetic disturbance from nearby ferrous metal, a magnet, or electrical equipment."
        }
    }

    var litBarCount: Int {
        switch self {
        case .none: 0
        case .low: 1
        case .medium: 2
        case .high: 3
        }
    }

    var shortLabel: String {
        switch self {
        case .none: "Steady"
        case .low: "Low"
        case .medium: "Medium"
        case .high: "High"
        }
    }
}

/// Abstraction for magnetometer sensor streaming so feature views stay testable.
protocol MagnetometerProviding {
    var sessionState: DetectorSessionState { get }
    var isRunning: Bool { get }
    var currentMicroTesla: Double { get }
    var baselineMicroTesla: Double { get }
    var minMicroTesla: Double { get }
    var avgMicroTesla: Double { get }
    var maxMicroTesla: Double { get }
    var peakMicroTesla: Double { get }
    var peakDeltaMicroTesla: Double { get }
    var vector: MagneticVector { get }
    var elapsedSeconds: Int { get }
    var waveformSamples: [Double] { get }
    var isStable: Bool { get }
    var signalLevel: SignalLevel { get }

    func start()
    func stop()
    func resetPeak()
}

/// Observable domain store managing live CoreMotion magnetometer updates
/// with an automatic smooth Simulator demo stream when hardware is unavailable.
@Observable
final class MagnetometerService: MagnetometerProviding {
    private static let waveformCapacity = 60 // 30s at 2 Hz

    private(set) var sessionState: DetectorSessionState = .idle
    var isRunning: Bool { sessionState == .scanning }

    private(set) var currentMicroTesla: Double = 46.2
    private(set) var baselineMicroTesla: Double = 46.2
    private(set) var minMicroTesla: Double = 46.2
    private(set) var avgMicroTesla: Double = 46.2
    private(set) var maxMicroTesla: Double = 46.2
    private(set) var peakMicroTesla: Double = 46.2
    private(set) var peakDeltaMicroTesla: Double = 0
    private(set) var vector: MagneticVector = .zero
    private(set) var elapsedSeconds: Int = 0
    private(set) var waveformSamples: [Double] = Array(repeating: 46.2, count: waveformCapacity)
    private(set) var isStable: Bool = true
    private(set) var stabilityPercent: Int = 97
    private(set) var sensitivity: Double = 0.6

    var deltaMicroTesla: Double {
        currentMicroTesla - baselineMicroTesla
    }

    var responseTier: MetalResponseTier {
        let absDelta = abs(deltaMicroTesla)
        if absDelta < 4.0 {
            return .none
        } else if absDelta < 15.0 {
            return .low
        } else if absDelta < 35.0 {
            return .medium
        } else {
            return .high
        }
    }

    var formattedDuration: String {
        String(format: "%02d:%02d", elapsedSeconds / 60, elapsedSeconds % 60)
    }

    var signalLevel: SignalLevel {
        let scale = 1.4 - sensitivity * 0.8
        let delta = max(0, deltaMicroTesla)
        if delta < 12 * scale {
            return .low
        } else if delta < 32 * scale {
            return .medium
        } else if delta < 55 * scale {
            return .high
        } else {
            return .peak
        }
    }

    private let motionManager = CMMotionManager()
    private var sampleSum: Double = 0
    private var sampleCount: Int = 0
    private var recentDeltas: [Double] = []
    private var simPhase: Double = 0
    private var sensorTimer: Timer?
    private var elapsedTimer: Timer?
    private var waveformTimer: Timer?

    init() {}

    /// Convenience initializer for SwiftUI Previews matching the reference spec.
    init(
        previewReading: Double,
        baseline: Double,
        min: Double,
        avg: Double,
        max: Double,
        peakDelta: Double,
        durationSeconds: Int,
        samples: [Double],
        stabilityPercent: Int = 93,
        sensitivity: Double = 0.6,
        state: DetectorSessionState = .scanning
    ) {
        self.currentMicroTesla = previewReading
        self.baselineMicroTesla = baseline
        self.minMicroTesla = min
        self.avgMicroTesla = avg
        self.maxMicroTesla = max
        self.peakMicroTesla = max
        self.peakDeltaMicroTesla = peakDelta
        self.elapsedSeconds = durationSeconds
        self.waveformSamples = samples
        self.stabilityPercent = stabilityPercent
        self.sensitivity = sensitivity
        self.sessionState = state
        self.isStable = stabilityPercent >= 75
    }

    func start() {
        startSession(sensitivity: sensitivity)
    }

    func startSession(sensitivity: Double) {
        invalidateTimersAndMotion()
        self.sensitivity = min(max(sensitivity, 0), 1)
        elapsedSeconds = 0
        sampleSum = 0
        sampleCount = 0
        recentDeltas = []
        simPhase = 0
        minMicroTesla = currentMicroTesla
        avgMicroTesla = currentMicroTesla
        maxMicroTesla = currentMicroTesla
        peakMicroTesla = currentMicroTesla
        peakDeltaMicroTesla = 0
        waveformSamples = Array(repeating: currentMicroTesla, count: Self.waveformCapacity)
        isStable = true
        sessionState = .scanning
        beginStreaming()
    }

    func pause() {
        guard sessionState == .scanning else { return }
        invalidateTimersAndMotion()
        sessionState = .paused
    }

    func resume() {
        guard sessionState == .paused else { return }
        sessionState = .scanning
        beginStreaming()
    }

    func stop() {
        invalidateTimersAndMotion()
        sessionState = .idle
    }

    func stopAndCreateRecord() -> ActivityRecord? {
        let hadActivity = elapsedSeconds > 0 || sampleCount > 0
        let durationText = formattedDuration
        let peakValue = maxMicroTesla
        stop()
        guard hadActivity else { return nil }

        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm"
        let timeString = timeFormatter.string(from: Date())

        return ActivityRecord(
            kind: .detectorScan,
            title: "Detector scan",
            subtitle: "Today, \(timeString) · \(durationText)",
            summaryValue: String(format: "Peak %.1f µT", peakValue)
        )
    }

    func resetPeak() {
        peakMicroTesla = currentMicroTesla
        maxMicroTesla = currentMicroTesla
        peakDeltaMicroTesla = max(0, deltaMicroTesla)
    }

    func recalibrateBaseline() {
        baselineMicroTesla = currentMicroTesla
        minMicroTesla = currentMicroTesla
        avgMicroTesla = currentMicroTesla
        maxMicroTesla = currentMicroTesla
        peakMicroTesla = currentMicroTesla
        peakDeltaMicroTesla = 0
        sampleSum = currentMicroTesla
        sampleCount = 1
        recentDeltas = []
        isStable = true
        stabilityPercent = 97
    }

    /// Creates a History record for the current Metal Identifier reading.
    func createIdentifierRecord() -> ActivityRecord {
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm"
        let timeString = timeFormatter.string(from: Date())
        let sign = deltaMicroTesla >= 0 ? "+" : ""
        let summary = deltaMicroTesla >= 4.0 || deltaMicroTesla <= -4.0
            ? String(format: "%@%@%.1f µT", responseTier.shortLabel, " \(sign)", deltaMicroTesla)
            : String(format: "%.1f µT", currentMicroTesla)

        return ActivityRecord(
            kind: .detectorScan,
            title: "Metal response",
            subtitle: "Today, \(timeString) · \(responseTier.shortLabel)",
            summaryValue: summary
        )
    }

    func updateSensitivity(_ value: Double) {
        sensitivity = min(max(value, 0), 1)
    }

    // MARK: - Private Streaming

    private func beginStreaming() {
        if motionManager.isMagnetometerAvailable {
            motionManager.magnetometerUpdateInterval = 0.1
            motionManager.startMagnetometerUpdates(to: .main) { [weak self] data, _ in
                guard let field = data?.magneticField else { return }
                let vec = MagneticVector(x: field.x, y: field.y, z: field.z)
                Task { @MainActor [weak self] in
                    self?.ingest(vector: vec)
                }
            }
        } else {
            sensorTimer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.emitSimulatedSample()
                }
            }
        }

        elapsedTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.sessionState == .scanning else { return }
                self.elapsedSeconds += 1
            }
        }

        waveformTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.sessionState == .scanning else { return }
                self.appendWaveformSample(self.currentMicroTesla)
            }
        }
    }

    private func invalidateTimersAndMotion() {
        if motionManager.isMagnetometerActive {
            motionManager.stopMagnetometerUpdates()
        }
        sensorTimer?.invalidate()
        sensorTimer = nil
        elapsedTimer?.invalidate()
        elapsedTimer = nil
        waveformTimer?.invalidate()
        waveformTimer = nil
    }

    private func emitSimulatedSample() {
        guard sessionState == .scanning else { return }
        simPhase += 0.18
        let wave = sin(simPhase) * 11.5 + sin(simPhase * 2.3) * 4.5 + 8.0
        let reading = max(25.0, min(115.0, baselineMicroTesla + wave))
        let component = reading / 3.0.squareRoot()
        ingest(vector: MagneticVector(x: component, y: component, z: component))
    }

    private func ingest(vector: MagneticVector) {
        guard sessionState == .scanning else { return }
        self.vector = vector
        let magnitude = vector.magnitude
        currentMicroTesla = magnitude

        if sampleCount == 0 {
            minMicroTesla = magnitude
            maxMicroTesla = magnitude
            peakMicroTesla = magnitude
        } else {
            minMicroTesla = min(minMicroTesla, magnitude)
            maxMicroTesla = max(maxMicroTesla, magnitude)
            peakMicroTesla = max(peakMicroTesla, magnitude)
        }

        sampleSum += magnitude
        sampleCount += 1
        avgMicroTesla = sampleSum / Double(sampleCount)

        let delta = magnitude - baselineMicroTesla
        peakDeltaMicroTesla = max(peakDeltaMicroTesla, delta)

        recentDeltas.append(magnitude)
        if recentDeltas.count > 10 {
            recentDeltas.removeFirst()
        }
        if let lo = recentDeltas.min(), let hi = recentDeltas.max() {
            let spread = hi - lo
            isStable = spread < 6.0
            stabilityPercent = max(25, min(99, Int((100.0 - spread * 3.5).rounded())))
        }
    }

    private func appendWaveformSample(_ value: Double) {
        waveformSamples.append(value)
        if waveformSamples.count > Self.waveformCapacity {
            waveformSamples.removeFirst(waveformSamples.count - Self.waveformCapacity)
        }
    }
}
