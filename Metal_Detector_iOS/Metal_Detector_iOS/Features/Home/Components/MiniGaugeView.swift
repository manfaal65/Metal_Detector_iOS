//
//  MiniGaugeView.swift
//  Metal_Detector_iOS
//

import CoreFoundation
import SwiftUI

/// Compact 4-zone vector gauge displayed inside the Home `Live Detector` hero card.
struct MiniGaugeView: View {
    var needleProgress: Double = 0.62

    var body: some View {
        Canvas { context, size in
            let lineWidth: CGFloat = 5.5
            let radius = min(size.width / 2 - lineWidth / 2, size.height - lineWidth)
            let center = CGPoint(x: size.width / 2, y: size.height - 4)

            let segments: [(start: Double, end: Double, color: Color)] = [
                (180, 255, AppColors.signalLow),
                (255, 295, AppColors.signalMedium),
                (295, 330, AppColors.signalHigh),
                (330, 360, AppColors.signalPeak)
            ]

            for segment in segments {
                var path = Path()
                path.addArc(
                    center: center,
                    radius: radius,
                    startAngle: .degrees(segment.start),
                    endAngle: .degrees(segment.end),
                    clockwise: false
                )
                context.stroke(
                    path,
                    with: .color(segment.color),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .butt)
                )
            }

            // Needle angled across the arc according to needleProgress (0...1).
            let clamped = min(max(needleProgress, 0), 1)
            let angleDegrees = 180.0 + clamped * 180.0
            let radians = angleDegrees * .pi / 180.0
            let needleLength = radius * 0.68
            let tip = CGPoint(
                x: center.x + CGFloat(cos(radians)) * needleLength,
                y: center.y + CGFloat(sin(radians)) * needleLength
            )
            let base = CGPoint(x: center.x, y: center.y - 1)

            var needle = Path()
            needle.move(to: base)
            needle.addLine(to: tip)
            context.stroke(
                needle,
                with: .color(AppColors.textPrimary),
                style: StrokeStyle(lineWidth: 2.5, lineCap: .round)
            )
        }
        .frame(width: 70, height: 40)
        .accessibilityHidden(true)
    }
}
