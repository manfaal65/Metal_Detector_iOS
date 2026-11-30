//
//  MDSlider.swift
//  Metal_Detector_iOS
//

import CoreFoundation
import Foundation
import SwiftUI

/// Custom instrument slider using brand blue `#1677FF` active track and a 44 pt touch target.
struct MDSlider: View {
    @Binding var value: Double
    let bounds: ClosedRange<Double>
    let step: Double?
    let accessibilityLabel: String

    @Environment(\.colorScheme) private var colorScheme

    private let thumbDiameter: CGFloat = 28
    private let trackHeight: CGFloat = 4

    init(
        value: Binding<Double>,
        in bounds: ClosedRange<Double> = 0...1,
        step: Double? = nil,
        accessibilityLabel: String = "Slider"
    ) {
        self._value = value
        self.bounds = bounds
        self.step = step
        self.accessibilityLabel = accessibilityLabel
    }

    private var normalizedValue: Double {
        let span = bounds.upperBound - bounds.lowerBound
        guard span > 0 else { return 0 }
        return min(max((value - bounds.lowerBound) / span, 0), 1)
    }

    var body: some View {
        GeometryReader { geometry in
            let usableWidth = max(geometry.size.width - thumbDiameter, 1)
            let thumbOffset = normalizedValue * usableWidth

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(AppColors.sliderInactiveTrack)
                    .frame(height: trackHeight)

                Capsule()
                    .fill(AppColors.sliderActiveTrack)
                    .frame(width: max(thumbOffset + thumbDiameter / 2, trackHeight), height: trackHeight)

                Circle()
                    .fill(AppColors.controlThumb)
                    .frame(width: thumbDiameter, height: thumbDiameter)
                    .overlay {
                        if colorScheme == .light {
                            Circle()
                                .strokeBorder(AppColors.border, lineWidth: 1)
                        }
                    }
                    .shadow(
                        color: Color.black.opacity(colorScheme == .light ? 0.14 : 0.28),
                        radius: 3,
                        x: 0,
                        y: 1
                    )
                    .offset(x: thumbOffset)
            }
            .frame(height: AppSpacing.minTapTarget)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        let fraction = min(max((drag.location.x - thumbDiameter / 2) / usableWidth, 0), 1)
                        let raw = bounds.lowerBound + fraction * (bounds.upperBound - bounds.lowerBound)
                        value = snappedValue(raw)
                    }
            )
        }
        .frame(height: AppSpacing.minTapTarget)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(String(format: "%.1f", value))
        .accessibilityAdjustableAction { direction in
            let increment = step ?? (bounds.upperBound - bounds.lowerBound) / 10.0
            switch direction {
            case .increment:
                value = snappedValue(value + increment)
            case .decrement:
                value = snappedValue(value - increment)
            @unknown default:
                break
            }
        }
    }

    private func snappedValue(_ candidate: Double) -> Double {
        let clamped = min(max(candidate, bounds.lowerBound), bounds.upperBound)
        guard let step, step > 0 else { return clamped }
        let steps = ((clamped - bounds.lowerBound) / step).rounded()
        let stepped = bounds.lowerBound + steps * step
        return min(max(stepped, bounds.lowerBound), bounds.upperBound)
    }
}
