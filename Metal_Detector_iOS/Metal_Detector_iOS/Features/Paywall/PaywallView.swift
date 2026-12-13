//
//  PaywallView.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Pro subscription upgrade sheet.
struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.s16) {
                    Text("Metal Detector Pro")
                        .mdTextStyle(.largeTitle)

                    MDCard {
                        VStack(alignment: .leading, spacing: AppSpacing.s12) {
                            Text("Unlock All Instruments")
                                .mdTextStyle(.headline)
                            Text("StoreKit 2 plans and entitlement perks will be implemented here.")
                                .mdTextStyle(.supporting)
                        }
                    }

                    Button("Continue") {
                        dismiss()
                    }
                    .buttonStyle(.md(.primary))
                }
                .padding(.vertical, AppSpacing.s16)
                .mdScreenMargin()
            }
            .mdCanvasBackground()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    PaywallView()
}
