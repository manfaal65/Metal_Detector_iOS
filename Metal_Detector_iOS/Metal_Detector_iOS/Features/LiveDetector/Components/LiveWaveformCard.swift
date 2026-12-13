//
//  LiveWaveformCard.swift
//  Metal_Detector_iOS
//

import CoreFoundation
import SwiftUI

/// Real-time 30-second scrolling waveform chart in brand blue `#1677FF`.
struct LiveWaveformCard: View {
    let samples: [Double]

    var body: some View {
        MDCard {
            VStack(spacing: AppSpacing.s8) {
                Canvas { context, size in
                    // 3 subtle horizontal gridlines.
                    for ratio in [0.15, 0.5, 0.85] {
                        let y = size.height * ratio
                        var gridPath = Path()
                        gridPath.move(to: CGPoint(x: 0, y: y))
                        gridPath.addLine(to: CGPoint(x: size.width, y: y))
                        context.stroke(
                            gridPath,
                            with: .color(AppColors.border.opacity(0.8)),
                            lineWidth: 1
                        )
                    }

                    guard samples.count > 1 else { return }

                    let dataMin = samples.min() ?? 30
                    let dataMax = samples.max() ?? 90
                    let span = max(dataMax - dataMin, 18.0)
                    let lower = dataMin - span * 0.2
                    let upper = dataMax + span * 0.2
                    let effectiveSpan = max(upper - lower, 1.0)

                    let points: [CGPoint] = samples.enumerated().map { index, sample in
                        let x = size.width * CGFloat(index) / CGFloat(samples.count - 1)
                        let normalized = (sample - lower) / effectiveSpan
                        let y = size.height - CGFloat(normalized) * (size.height - 10) - 5
                        return CGPoint(x: x, y: y)
                    }

                    let linePath = smoothPath(points: points)

                    var areaPath = linePath
                    if let last = points.last, let first = points.first {
                        areaPath.addLine(to: CGPoint(x: last.x, y: size.height))
                        areaPath.addLine(to: CGPoint(x: first.x, y: size.height))
                        areaPath.closeSubpath()
                    }

                    context.fill(
                        areaPath,
                        with: .linearGradient(
                            Gradient(colors: [
                                AppColors.brandBlue.opacity(0.26),
                                AppColors.brandBlue.opacity(0.0)
                            ]),
                            startPoint: CGPoint(x: 0, y: 0),
                            endPoint: CGPoint(x: 0, y: size.height)
                        )
                    )

                    context.stroke(
                        linePath,
                        with: .color(AppColors.brandBlue),
                        style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                    )
                }
                .frame(height: 88)
                .accessibilityLabel("30 second magnetic intensity waveform")

                HStack {
                    Text("-30 s")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(AppColors.textSecondary)
                    Spacer()
                    Text("-15 s")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(AppColors.textSecondary)
                    Spacer()
                    Text("Now")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(AppColors.outlineButtonText)
                }
            }
        }
    }

    private func smoothPath(points: [CGPoint]) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: first)
        guard points.count > 2 else {
            for pt in points.dropFirst() { path.addLine(to: pt) }
            return path
        }

        for index in 1..<points.count {
            let previous = points[index - 1]
            let current = points[index]
            let mid = CGPoint(x: (previous.x + current.x) / 2, y: (previous.y + current.y) / 2)
            path.addQuadCurve(to: mid, control: previous)
        }
        if let last = points.last {
            path.addLine(to: last)
        }
        return path
    }
}
