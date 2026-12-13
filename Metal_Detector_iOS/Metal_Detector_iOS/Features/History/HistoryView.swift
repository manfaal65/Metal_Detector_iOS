//
//  HistoryView.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Full activity log and filterable history tab.
struct HistoryView: View {
    @Environment(HistoryStore.self) private var historyStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                Text("History")
                    .mdTextStyle(.largeTitle)

                MDCard {
                    VStack(alignment: .leading, spacing: AppSpacing.s8) {
                        Text("Recorded Scans & Estimates")
                            .mdTextStyle(.headline)
                        Text("Saved entries: \(historyStore.records.count)")
                            .mdTextStyle(.supporting)
                    }
                }
            }
            .padding(.vertical, AppSpacing.s16)
            .mdScreenMargin()
        }
        .mdCanvasBackground()
        .toolbar(.hidden, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        HistoryView()
    }
    .environment(HistoryStore())
}
