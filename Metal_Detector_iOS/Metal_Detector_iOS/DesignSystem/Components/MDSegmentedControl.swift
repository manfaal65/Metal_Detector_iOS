//
//  MDSegmentedControl.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Adaptive segmented control with 44 pt minimum height and smooth pill selection.
struct MDSegmentedControl<Option: Hashable & Identifiable>: View {
    let options: [Option]
    @Binding var selection: Option
    let title: (Option) -> String

    @Namespace private var selectionNamespace
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: AppSpacing.s4) {
            ForEach(options) { option in
                let isSelected = option == selection
                Button {
                    if reduceMotion {
                        selection = option
                    } else {
                        withAnimation(.spring(response: 0.26, dampingFraction: 0.85)) {
                            selection = option
                        }
                    }
                } label: {
                    Text(title(option))
                        .font(AppTypography.caption)
                        .foregroundStyle(isSelected ? AppColors.textPrimary : AppColors.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background {
                            if isSelected {
                                RoundedRectangle(cornerRadius: AppRadius.segmentedItem, style: .continuous)
                                    .fill(AppColors.segmentedActive)
                                    .shadow(
                                        color: colorScheme == .light ? Color.black.opacity(0.06) : .clear,
                                        radius: 2,
                                        x: 0,
                                        y: 1
                                    )
                                    .matchedGeometryEffect(id: "md_segment_pill", in: selectionNamespace)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(AppSpacing.s4)
        .frame(minHeight: AppSpacing.minTapTarget)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.segmentedTrack, style: .continuous)
                .fill(AppColors.segmentedTrack)
        )
    }
}
