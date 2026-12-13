//
//  CoinIdentifierView.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Photo-based coin estimation screen.
struct CoinIdentifierView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                MDCard {
                    VStack(alignment: .leading, spacing: AppSpacing.s8) {
                        Text("Coin Identifier")
                            .mdTextStyle(.sectionTitle)
                        Text("Estimate coins from a photo will be implemented here.")
                            .mdTextStyle(.supporting)
                    }
                }
            }
            .padding(.vertical, AppSpacing.s16)
            .mdScreenMargin()
        }
        .mdCanvasBackground()
        .navigationTitle("Coin Identifier")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        CoinIdentifierView()
    }
}
