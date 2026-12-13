//
//  HistoryStore.swift
//  Metal_Detector_iOS
//

import Foundation
import Observation

/// Shared domain store backing both Home's Recent activity card and the History tab.
@Observable
final class HistoryStore {
    private(set) var records: [ActivityRecord] = []

    func recentRecords(limit: Int = 3) -> [ActivityRecord] {
        Array(records.prefix(limit))
    }

    func add(_ record: ActivityRecord) {
        records.insert(record, at: 0)
    }

    func remove(id: UUID) {
        records.removeAll { $0.id == id }
    }

    func clear() {
        records.removeAll()
    }
}
