//
//  CompassDialView.swift
//  Metal_Detector_iOS
//

import CoreFoundation
import SwiftUI

/// 360° rotating compass dial with degree ticks, cardinal markers, and dual-tone needle.
struct CompassDialView: View {
    let heading: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let dialSize: CGFloat = 248

    var body: some View {
        ZStack {
            // Rotating rose (ticks, degree labels, cardinals, and North/South needle).
            ZStack {
                dialCanvas
                cardinalLabels
                needleShape
            }
            .rotationEffect(.degrees(-heading))
            .animation(
                reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.82),
                value: heading
            )

            // Fixed top heading index triangle.
            VStack {
                TrianglePointer()
                    .fill(AppColors.textPrimary)
                    .frame(width: 12, height: 9)
                    .offset(y: -5)
                Spacer()
            }

            // Center pivot ring.
            Circle()
                .fill(AppColors.surface)
                .frame(width: 14, height: 14)
                .overlay(
                    Circle()
                        .strokeBorder(AppColors.textPrimary, lineWidth: 2.5)
                )
        }
        .frame(width: dialSize, height: dialSize)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Compass dial pointing \(Int(heading.rounded())) degrees")
    }

    // MARK: - Dial Canvas

    private var dialCanvas: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let outerRadius = min(size.width, size.height) / 2 - 4

            // Outer ring.
            let ringRect = CGRect(
                x: center.x - outerRadius,
                y: center.y - outerRadius,
                width: outerRadius * 2,
                height: outerRadius * 2
            )
            context.stroke(
                Path(ellipseIn: ringRect),
                with: .color(AppColors.border),
                lineWidth: 1.2
            )

            // 72 ticks (every 5°; major ticks every 30°).
            for degree in stride(from: 0, to: 360, by: 5) {
                let isMajor = degree % 30 == 0
                let angleRad = (Double(degree) - 90.0) * .pi / 180.0
                let tickLen: CGFloat = isMajor ? 12 : 7
                let innerR = outerRadius - tickLen

                let p1 = CGPoint(
                    x: center.x + CGFloat(cos(angleRad)) * outerRadius,
                    y: center.y + CGFloat(sin(angleRad)) * outerRadius
                )
                let p2 = CGPoint(
                    x: center.x + CGFloat(cos(angleRad)) * innerR,
                    y: center.y + CGFloat(sin(angleRad)) * innerR
                )

                var tick = Path()
                tick.move(to: p1)
                tick.addLine(to: p2)
                context.stroke(
                    tick,
                    with: .color(isMajor ? AppColors.textPrimary : AppColors.textSecondary.opacity(0.6)),
                    style: StrokeStyle(lineWidth: isMajor ? 2 : 1.2, lineCap: .round)
                )

                if isMajor && degree % 90 != 0 {
                    let labelR = outerRadius - 26
                    let pt = CGPoint(
                        x: center.x + CGFloat(cos(angleRad)) * labelR,
                        y: center.y + CGFloat(sin(angleRad)) * labelR
                    )
                    let text = Text("\(degree)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(AppColors.textSecondary)
                    context.draw(text, at: pt, anchor: .center)
                }
            }
        }
    }

    // MARK: - Cardinals

    private var cardinalLabels: some View {
        let radius: CGFloat = 78
        return ZStack {
            cardinalText("N", color: AppColors.signalPeak, angleDegrees: 0, radius: radius)
            cardinalText("E", color: AppColors.textPrimary, angleDegrees: 90, radius: radius)
            cardinalText("S", color: AppColors.textPrimary, angleDegrees: 180, radius: radius)
            cardinalText("W", color: AppColors.textPrimary, angleDegrees: 270, radius: radius)
        }
    }

    private func cardinalText(_ letter: String, color: Color, angleDegrees: Double, radius: CGFloat) -> some View {
        let rad = (angleDegrees - 90.0) * .pi / 180.0
        return Text(letter)
            .font(.system(size: 18, weight: .bold))
            .foregroundStyle(color)
            .offset(
                x: CGFloat(cos(rad)) * radius,
                y: CGFloat(sin(rad)) * radius
            )
    }

    // MARK: - Needle

    private var needleShape: some View {
        ZStack {
            NeedleHalf()
                .fill(AppColors.signalPeak)
                .frame(width: 12, height: 56)
                .offset(y: -28)

            NeedleHalf()
                .fill(AppColors.compassNeedleSouth)
                .frame(width: 12, height: 56)
                .rotationEffect(.degrees(180))
                .offset(y: 28)
        }
    }
}

private struct NeedleHalf: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct TrianglePointer: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
