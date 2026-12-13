//
//  PhotoIdentifierService.swift
//  Metal_Detector_iOS
//

import Foundation
import Observation

/// Photo-based identification domains.
enum PhotoIdentificationCategory: String, Sendable {
    case coin
    case stone
}

/// Result returned by photo identification workflows.
struct IdentificationEstimate: Identifiable, Equatable, Sendable {
    let id: UUID
    let category: PhotoIdentificationCategory
    let name: String
    let confidencePercent: Int
    let notes: String

    init(
        id: UUID = UUID(),
        category: PhotoIdentificationCategory,
        name: String,
        confidencePercent: Int,
        notes: String
    ) {
        self.id = id
        self.category = category
        self.name = name
        self.confidencePercent = confidencePercent
        self.notes = notes
    }
}

/// Abstraction for Coin and Stone photo analysis.
protocol PhotoIdentifying {
    var isAnalyzing: Bool { get }
    func analyze(imageData: Data, category: PhotoIdentificationCategory) async throws -> IdentificationEstimate
}

/// Observable domain service handling photo-based Coin & Stone estimation.
@Observable
final class PhotoIdentifierService: PhotoIdentifying {
    private(set) var isAnalyzing = false

    func analyze(imageData: Data, category: PhotoIdentificationCategory) async throws -> IdentificationEstimate {
        isAnalyzing = true
        defer { isAnalyzing = false }
        return IdentificationEstimate(
            category: category,
            name: category == .coin ? "Pending Model Integration" : "Pending Mineral Analysis",
            confidencePercent: 0,
            notes: "Photo captured (\(imageData.count) bytes)."
        )
    }
}
