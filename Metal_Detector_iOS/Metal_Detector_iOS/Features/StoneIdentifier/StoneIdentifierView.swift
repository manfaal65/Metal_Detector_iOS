//
//  StoneIdentifierView.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Photo-based stone estimation screen.
struct StoneIdentifierView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                MDCard {
                    VStack(alignment: .leading, spacing: AppSpacing.s8) {
                        Text("Stone Identifier")
                            .mdTextStyle(.sectionTitle)
                        Text("Estimate stones and minerals from a photo will be implemented here.")
                            .mdTextStyle(.supporting)
                    }
                }
            }
            .padding(.vertical, AppSpacing.s16)
            .mdScreenMargin()
        }
        .mdCanvasBackground()
        .navigationTitle("Stone Identifier")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        StoneIdentifierView()
    }
}
