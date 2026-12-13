//
//  CompassService.swift
//  Metal_Detector_iOS
//

import CoreLocation
import CoreMotion
import Foundation
import Observation

/// Calibration and interference status for the Compass instrument.
enum CompassCalibrationState: Sendable {
    case calibrated
    case unreliable
}

/// Abstraction for heading and 3-axis field updates.
protocol CompassProviding {
    var isRunning: Bool { get }
    var magneticHeading: Double { get }
    var trueHeading: Double { get }
    var vector: MagneticVector { get }
    var fieldMagnitude: Double { get }
    var calibrationState: CompassCalibrationState { get }
    var cardinalDirection: String { get }

    func start()
    func stop()
    func recalibrate()
}

/// Observable domain store managing CoreLocation heading and magnetometer XYZ state
/// with a smooth Simulator demo stream when hardware sensors are unavailable.
@Observable
final class CompassService: NSObject, CompassProviding, CLLocationManagerDelegate {
    private(set) var isRunning = false
    private(set) var magneticHeading: Double = 24
    private(set) var trueHeading: Double = 24
    private(set) var vector: MagneticVector = MagneticVector(x: 18.2, y: 12.6, z: -41.9)
    private(set) var headingAccuracy: Double = 5.0

    var fieldMagnitude: Double {
        vector.magnitude
    }

    var calibrationState: CompassCalibrationState {
        if headingAccuracy < 0 || fieldMagnitude >= 85.0 {
            return .unreliable
        }
        return .calibrated
    }

    var cardinalDirection: String {
        Self.cardinalDirection(for: magneticHeading)
    }

    private let locationManager = CLLocationManager()
    private let motionManager = CMMotionManager()
    private var demoTimer: Timer?
    private var demoPhase: Double = 0

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.headingFilter = 1
    }

    /// Convenience initializer for SwiftUI Previews matching the reference screens.
    init(
        previewHeading: Double,
        vector: MagneticVector,
        headingAccuracy: Double = 5.0
    ) {
        super.init()
        self.magneticHeading = previewHeading
        self.trueHeading = previewHeading
        self.vector = vector
        self.headingAccuracy = headingAccuracy
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true

        if CLLocationManager.headingAvailable() {
            locationManager.startUpdatingHeading()
        }

        if motionManager.isMagnetometerAvailable {
            motionManager.magnetometerUpdateInterval = 0.1
            motionManager.startMagnetometerUpdates(to: .main) { [weak self] data, _ in
                guard let field = data?.magneticField else { return }
                let vec = MagneticVector(x: field.x, y: field.y, z: field.z)
                Task { @MainActor [weak self] in
                    self?.vector = vec
                }
            }
        }

        if !CLLocationManager.headingAvailable() || !motionManager.isMagnetometerAvailable {
            demoTimer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.emitDemoTick()
                }
            }
        }
    }

    func stop() {
        isRunning = false
        locationManager.stopUpdatingHeading()
        if motionManager.isMagnetometerActive {
            motionManager.stopMagnetometerUpdates()
        }
        demoTimer?.invalidate()
        demoTimer = nil
    }

    func recalibrate() {
        if CLLocationManager.headingAvailable() {
            locationManager.stopUpdatingHeading()
            locationManager.startUpdatingHeading()
        } else {
            headingAccuracy = 5.0
            vector = MagneticVector(x: 18.2, y: 12.6, z: -41.9)
        }
    }

    // MARK: - CLLocationManagerDelegate

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        let mag = newHeading.magneticHeading
        let trueH = newHeading.trueHeading >= 0 ? newHeading.trueHeading : mag
        let acc = newHeading.headingAccuracy
        Task { @MainActor [weak self] in
            self?.magneticHeading = mag
            self?.trueHeading = trueH
            self?.headingAccuracy = acc
        }
    }

    // MARK: - Helpers

    private func emitDemoTick() {
        guard isRunning else { return }
        demoPhase += 0.08
        if !CLLocationManager.headingAvailable() {
            magneticHeading = (24.0 + sin(demoPhase) * 2.5 + 360.0).truncatingRemainder(dividingBy: 360.0)
            trueHeading = magneticHeading
        }
        if !motionManager.isMagnetometerAvailable {
            let x = 18.2 + sin(demoPhase * 1.1) * 0.4
            let y = 12.6 + cos(demoPhase * 0.9) * 0.3
            let z = -41.9 + sin(demoPhase * 0.7) * 0.4
            vector = MagneticVector(x: x, y: y, z: z)
        }
    }

    static func cardinalDirection(for degrees: Double) -> String {
        let normalized = (degrees.truncatingRemainder(dividingBy: 360) + 360)
            .truncatingRemainder(dividingBy: 360)
        let directions = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let index = Int((normalized + 22.5) / 45.0) % 8
        return directions[index]
    }
}
