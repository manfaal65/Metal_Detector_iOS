//
//  MetalGuideView.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Educational guide explaining magnetometer capabilities and limitations.
struct MetalGuideView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                MDCard {
                    VStack(alignment: .leading, spacing: AppSpacing.s8) {
                        Text("Metal Guide")
                            .mdTextStyle(.sectionTitle)
                        Text("Guidance on what an iOS magnetometer can and can't sense will be implemented here.")
                            .mdTextStyle(.supporting)
                    }
                }
            }
            .padding(.vertical, AppSpacing.s16)
            .mdScreenMargin()
        }
        .mdCanvasBackground()
        .navigationTitle("Metal Guide")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        MetalGuideView()
    }
}
