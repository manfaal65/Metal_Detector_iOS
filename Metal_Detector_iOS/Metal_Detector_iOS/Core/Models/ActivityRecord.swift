//
//  ActivityRecord.swift
//  Metal_Detector_iOS
//

import Foundation

/// Categorizes recorded instrument scans and photo identification sessions.
enum ActivityKind: String, CaseIterable, Codable, Sendable {
    case detectorScan
    case compassSession
    case coinEstimate
    case stoneEstimate
}

/// 3-axis magnetic field measurement in microtesla (µT).
struct MagneticVector: Equatable, Hashable, Codable, Sendable {
    let x: Double
    let y: Double
    let z: Double

    static let zero = MagneticVector(x: 0, y: 0, z: 0)

    var magnitude: Double {
        (x * x + y * y + z * z).squareRoot()
    }
}

/// Persisted user activity entry displayed in Home's Recent activity and the History tab.
struct ActivityRecord: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    let kind: ActivityKind
    let title: String
    let subtitle: String
    let summaryValue: String
    let createdAt: Date

    init(
        id: UUID = UUID(),
        kind: ActivityKind,
        title: String,
        subtitle: String,
        summaryValue: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.subtitle = subtitle
        self.summaryValue = summaryValue
        self.createdAt = createdAt
    }
}
