//
//  MDToggle.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Custom toggle style matching the green ON / neutral OFF switch with a 44 pt hit target.
struct MDToggleStyle: ToggleStyle {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: AppSpacing.s12) {
            configuration.label
            Spacer(minLength: AppSpacing.s8)
            switchControl(isOn: configuration.isOn)
        }
        .frame(minHeight: AppSpacing.minTapTarget)
        .contentShape(Rectangle())
        .onTapGesture {
            toggle(configuration)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityValue(configuration.isOn ? "On" : "Off")
        .accessibilityAction {
            toggle(configuration)
        }
    }

    @ViewBuilder
    private func switchControl(isOn: Bool) -> some View {
        ZStack(alignment: isOn ? .trailing : .leading) {
            Capsule()
                .fill(isOn ? AppColors.toggleOnTrack : AppColors.toggleOffTrack)
                .frame(width: 52, height: 32)

            Circle()
                .fill(AppColors.controlThumb)
                .frame(width: 26, height: 26)
                .shadow(
                    color: Color.black.opacity(colorScheme == .light ? 0.14 : 0.25),
                    radius: 2,
                    x: 0,
                    y: 1
                )
                .padding(3)
        }
    }

    private func toggle(_ configuration: Configuration) {
        if reduceMotion {
            configuration.isOn.toggle()
        } else {
            withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                configuration.isOn.toggle()
            }
        }
    }
}

/// Standalone compact toggle switch (no trailing label spacer) with a 44 pt tap target.
struct MDInlineToggle: View {
    @Binding var isOn: Bool
    let accessibilityLabel: String

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button {
            if reduceMotion {
                isOn.toggle()
            } else {
                withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                    isOn.toggle()
                }
            }
        } label: {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(isOn ? AppColors.toggleOnTrack : AppColors.toggleOffTrack)
                    .frame(width: 52, height: 32)

                Circle()
                    .fill(AppColors.controlThumb)
                    .frame(width: 26, height: 26)
                    .shadow(
                        color: Color.black.opacity(colorScheme == .light ? 0.14 : 0.25),
                        radius: 2,
                        x: 0,
                        y: 1
                    )
                    .padding(3)
            }
            .frame(minWidth: AppSpacing.minTapTarget, minHeight: AppSpacing.minTapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(isOn ? "On" : "Off")
    }
}
