//
//  CompassFieldCard.swift
//  Metal_Detector_iOS
//

import CoreFoundation
import Foundation
import SwiftUI

/// Displays total magnetic field magnitude (`0–100+ µT` bar) and 3-axis `X / Y / Z` values.
struct CompassFieldCard: View {
    let vector: MagneticVector
    let magnitude: Double
    let isUnreliable: Bool

    private var barFraction: Double {
        min(max(magnitude / 100.0, 0), 1)
    }

    var body: some View {
        MDCard {
            VStack(alignment: .leading, spacing: AppSpacing.s12) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Magnetic field")
                        .mdTextStyle(.headline)

                    Spacer()

                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(String(format: "%.1f", magnitude))
                            .font(.system(size: 20, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(AppColors.textPrimary)

                        Text("µT")
                            .font(.system(size: 13, weight: .regular))
                            .foregroundStyle(AppColors.textSecondary)
                    }
                }

                VStack(spacing: AppSpacing.s8) {
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(AppColors.surface2)
                                .frame(height: 8)

                            Capsule()
                                .fill(isUnreliable ? AppColors.signalHigh : AppColors.brandBlue)
                                .frame(width: max(geometry.size.width * barFraction, 8), height: 8)
                        }
                    }
                    .frame(height: 8)

                    HStack {
                        Text("0")
                        Spacer()
                        Text("25")
                        Spacer()
                        Text("50")
                        Spacer()
                        Text("75")
                        Spacer()
                        Text("100+")
                    }
                    .font(.system(size: 12, weight: .regular))
                    .monospacedDigit()
                    .foregroundStyle(AppColors.textSecondary)
                }

                Rectangle()
                    .fill(AppColors.border)
                    .frame(height: 1)

                HStack(spacing: 0) {
                    axisColumn(title: "X axis", value: vector.x)
                    axisDivider
                    axisColumn(title: "Y axis", value: vector.y)
                    axisDivider
                    axisColumn(title: "Z axis", value: vector.z)
                }
            }
        }
    }

    private func axisColumn(title: String, value: Double) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.s4) {
            Text(title)
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(AppColors.textSecondary)

            Text(formatAxis(value))
                .font(.system(size: 19, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(AppColors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppSpacing.s8)
    }

    private var axisDivider: some View {
        Rectangle()
            .fill(AppColors.border)
            .frame(width: 1, height: 38)
    }

    private func formatAxis(_ value: Double) -> String {
        if value < 0 {
            return String(format: "−%.1f", abs(value))
        }
        return String(format: "%.1f", value)
    }
}
