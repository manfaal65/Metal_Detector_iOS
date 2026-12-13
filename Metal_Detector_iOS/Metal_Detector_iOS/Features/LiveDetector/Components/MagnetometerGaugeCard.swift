//
//  MagnetometerGaugeCard.swift
//  Metal_Detector_iOS
//

import CoreFoundation
import Foundation
import SwiftUI

/// Semi-circular 0–120 µT magnetic field gauge with animated needle and status pills.
struct MagnetometerGaugeCard: View {
    let reading: Double
    let delta: Double
    let signalLevel: SignalLevel
    let isStable: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let maxScale: Double = 120.0

    private var clampedReading: Double {
        min(max(reading, 0), maxScale)
    }

    private var deltaText: String {
        let sign = delta >= 0 ? "+" : ""
        return String(format: "%@%.1f µT", sign, delta)
    }

    var body: some View {
        MDCard {
            VStack(spacing: AppSpacing.s12) {
                ZStack(alignment: .bottom) {
                    gaugeDial
                        .frame(height: 172)

                    needleOverlay
                        .frame(height: 172)
                }

                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(String(format: "%.1f", reading))
                        .mdTextStyle(.reading)

                    Text("µT")
                        .font(.system(size: 22, weight: .regular))
                        .foregroundStyle(AppColors.textSecondary)
                }

                HStack(spacing: 10) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(signalLevel.dotColor)
                            .frame(width: 7, height: 7)
                        Text("\(signalLevel.label) · \(deltaText)")
                            .font(AppTypography.caption)
                            .monospacedDigit()
                            .foregroundStyle(signalLevel.badgeForeground)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, AppSpacing.s12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(signalLevel.badgeBackground))
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(signalLevel.accessibilityLabel), change \(deltaText)")

                    HStack(spacing: 6) {
                        Circle()
                            .fill(AppColors.textSecondary)
                            .frame(width: 6, height: 6)
                        Text(isStable ? "Stable" : "Varying")
                            .font(AppTypography.caption)
                            .foregroundStyle(AppColors.stableBadgeForeground)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, AppSpacing.s12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(AppColors.stableBadgeBackground))
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Gauge Dial & Ticks

    private var gaugeDial: some View {
        Canvas { context, size in
            let arcStroke: CGFloat = 11
            let paddingTop: CGFloat = 14
            let pivotBottomOffset: CGFloat = 18
            let radius = min(size.width / 2 - 22, size.height - paddingTop - pivotBottomOffset)
            let center = CGPoint(x: size.width / 2, y: size.height - pivotBottomOffset)

            let zones: [(startFrac: Double, endFrac: Double, active: Color, muted: Color)] = [
                (0.0, 60.0 / 120.0, AppColors.signalLow, AppColors.gaugeMutedLow),
                (60.0 / 120.0, 80.0 / 120.0, AppColors.signalMedium, AppColors.gaugeMutedMedium),
                (80.0 / 120.0, 100.0 / 120.0, AppColors.signalHigh, AppColors.gaugeMutedHigh),
                (100.0 / 120.0, 1.0, AppColors.signalPeak, AppColors.gaugeMutedPeak)
            ]

            // Draw full muted zones first.
            for zone in zones {
                let startDeg = 180.0 + zone.startFrac * 180.0
                let endDeg = 180.0 + zone.endFrac * 180.0
                var path = Path()
                path.addArc(
                    center: center,
                    radius: radius,
                    startAngle: .degrees(startDeg),
                    endAngle: .degrees(endDeg),
                    clockwise: false
                )
                context.stroke(
                    path,
                    with: .color(zone.muted),
                    style: StrokeStyle(lineWidth: arcStroke, lineCap: .butt)
                )
            }

            // Overlay active zones up to the current reading.
            let activeFrac = clampedReading / maxScale
            for zone in zones where activeFrac > zone.startFrac {
                let clampedEnd = min(activeFrac, zone.endFrac)
                let startDeg = 180.0 + zone.startFrac * 180.0
                let endDeg = 180.0 + clampedEnd * 180.0
                var path = Path()
                path.addArc(
                    center: center,
                    radius: radius,
                    startAngle: .degrees(startDeg),
                    endAngle: .degrees(endDeg),
                    clockwise: false
                )
                context.stroke(
                    path,
                    with: .color(zone.active),
                    style: StrokeStyle(lineWidth: arcStroke, lineCap: .butt)
                )
            }

            // Radial ticks every 5 µT (major every 20 µT).
            let tickOuterRadius = radius - arcStroke / 2 - 8
            for step in stride(from: 0, through: 120, by: 5) {
                let isMajor = step % 20 == 0
                let frac = Double(step) / maxScale
                let angleRad = (180.0 + frac * 180.0) * .pi / 180.0
                let tickLength: CGFloat = isMajor ? 11 : 6
                let innerR = tickOuterRadius - tickLength

                let p1 = CGPoint(
                    x: center.x + CGFloat(cos(angleRad)) * tickOuterRadius,
                    y: center.y + CGFloat(sin(angleRad)) * tickOuterRadius
                )
                let p2 = CGPoint(
                    x: center.x + CGFloat(cos(angleRad)) * innerR,
                    y: center.y + CGFloat(sin(angleRad)) * innerR
                )

                var tickPath = Path()
                tickPath.move(to: p1)
                tickPath.addLine(to: p2)
                context.stroke(
                    tickPath,
                    with: .color(AppColors.textSecondary.opacity(isMajor ? 0.9 : 0.55)),
                    style: StrokeStyle(lineWidth: isMajor ? 2 : 1.25, lineCap: .round)
                )

                if isMajor {
                    let labelRadius = innerR - 14
                    let labelPoint = CGPoint(
                        x: center.x + CGFloat(cos(angleRad)) * labelRadius,
                        y: center.y + CGFloat(sin(angleRad)) * labelRadius
                    )
                    let text = Text("\(step)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(AppColors.textSecondary)
                    context.draw(text, at: labelPoint, anchor: .center)
                }
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: - Animated Needle

    private var needleOverlay: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let pivotBottomOffset: CGFloat = 18
            let paddingTop: CGFloat = 14
            let radius = min(size.width / 2 - 22, size.height - paddingTop - pivotBottomOffset)
            let center = CGPoint(x: size.width / 2, y: size.height - pivotBottomOffset)
            let needleLength = radius - 22
            let angleDegrees = -90.0 + (clampedReading / maxScale) * 180.0

            ZStack {
                Capsule()
                    .fill(AppColors.textPrimary)
                    .frame(width: 3, height: max(needleLength, 32))
                    .offset(y: -max(needleLength, 32) / 2)
                    .rotationEffect(.degrees(angleDegrees))
                    .animation(
                        reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 0.8),
                        value: angleDegrees
                    )

                Circle()
                    .fill(AppColors.surface)
                    .frame(width: 18, height: 18)
                    .overlay(
                        Circle()
                            .strokeBorder(AppColors.textPrimary, lineWidth: 3)
                    )
            }
            .position(center)
        }
        .accessibilityHidden(true)
    }
}
