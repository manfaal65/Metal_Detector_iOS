//
//  DesignSystemGalleryView.swift
//  Metal_Detector_iOS
//

import CoreFoundation
import Foundation
import SwiftUI

/// Demo filter options matching the segmented control in the spec sheet.
private enum DemoScope: String, CaseIterable, Identifiable, Sendable {
    case all = "All"
    case detector = "Detector"
    case compass = "Compass"

    var id: String { rawValue }
}

/// Interactive Design System verification gallery showcasing Light & Dark themes,
/// palette swatches, SF Pro tabular typography, and all reusable controls.
struct DesignSystemGalleryView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(\.colorScheme) private var colorScheme

    @State private var readingValue: Double = 48.2
    @State private var selectedScope: DemoScope = .all
    @State private var toggleOn: Bool = true
    @State private var toggleOff: Bool = false
    @State private var audioFeedback: Bool = true
    @State private var hapticPulse: Bool = false

    private var activeSignalLevel: SignalLevel {
        switch readingValue {
        case ..<40: .low
        case 40..<70: .medium
        case 70..<95: .high
        default: .peak
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s20) {
                headerSection
                paletteCard
                typographyCard
                controlsCard
                groupedListSection
            }
            .padding(.vertical, AppSpacing.s16)
            .mdScreenMargin()
        }
        .mdCanvasBackground()
    }

    // MARK: - Header & Theme Switcher

    private var headerSection: some View {
        @Bindable var bindableTheme = themeManager
        return VStack(alignment: .leading, spacing: AppSpacing.s12) {
            HStack {
                Text("Metal Detector · Design System")
                    .mdTextStyle(.overline)
                Spacer()
                MDStatusBadge(
                    title: colorScheme == .dark ? "Dark Active" : "Light Active",
                    style: .stable
                )
            }

            Text("Design System")
                .mdTextStyle(.largeTitle)

            MDSegmentedControl(
                options: AppThemeMode.allCases,
                selection: $bindableTheme.mode,
                title: \.displayName
            )
        }
    }

    // MARK: - Colour Palette Card

    private var paletteCard: some View {
        MDCard {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                Text(colorScheme == .dark ? "Dark Theme" : "Light Theme")
                    .mdTextStyle(.overline)

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.s8), count: 6),
                    spacing: AppSpacing.s8
                ) {
                    neutralSwatch(title: "Bg", color: AppColors.background)
                    neutralSwatch(title: "Surface", color: AppColors.surface)
                    neutralSwatch(title: "Surf 2", color: AppColors.surface2)
                    neutralSwatch(title: "Border", color: AppColors.border)
                    neutralSwatch(title: "Text", color: AppColors.textPrimary)
                    neutralSwatch(title: "Second.", color: AppColors.textSecondary)
                }

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.s8), count: 7),
                    spacing: AppSpacing.s8
                ) {
                    circleSwatch(title: "Blue", color: AppColors.brandBlue)
                    circleSwatch(title: "Cyan", color: AppColors.accentCyan)
                    circleSwatch(title: "Purple", color: AppColors.accentPurple)
                    circleSwatch(title: "Low", color: AppColors.signalLow)
                    circleSwatch(title: "Med", color: AppColors.signalMedium)
                    circleSwatch(title: "High", color: AppColors.signalHigh)
                    circleSwatch(title: "Peak", color: AppColors.signalPeak)
                }
            }
        }
    }

    private func neutralSwatch(title: String, color: Color) -> some View {
        VStack(spacing: AppSpacing.s4) {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(color)
                .frame(height: 36)
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(AppColors.border, lineWidth: 1)
                )
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(AppColors.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
    }

    private func circleSwatch(title: String, color: Color) -> some View {
        VStack(spacing: AppSpacing.s4) {
            Circle()
                .fill(color)
                .frame(width: 34, height: 34)
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(AppColors.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
    }

    // MARK: - Typography Card

    private var typographyCard: some View {
        MDCard {
            VStack(alignment: .leading, spacing: AppSpacing.s12) {
                HStack {
                    Text("Type · SF Pro")
                        .mdTextStyle(.overline)
                    Spacer()
                    MDSignalBadge(level: activeSignalLevel)
                }

                HStack(alignment: .firstTextBaseline) {
                    HStack(alignment: .firstTextBaseline, spacing: AppSpacing.s4) {
                        Text(String(format: "%.1f", readingValue))
                            .mdTextStyle(.reading)
                        Text("µT")
                            .mdTextStyle(.readingUnit)
                    }
                    Spacer()
                    Text("Reading · 48 / tabular")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(AppColors.textSecondary)
                }

                typographyRow(sample: "Large title", style: .largeTitle, spec: "34 · Bold")
                typographyRow(sample: "Section title", style: .sectionTitle, spec: "22 · Bold")
                typographyRow(sample: "Headline and buttons", style: .headline, spec: "17 · Semibold")
                typographyRow(sample: "Supporting text for explanations and rows", style: .supporting, spec: "15 · Regular")
            }
        }
    }

    private func typographyRow(sample: String, style: MDTextStyle, spec: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: AppSpacing.s8) {
            Text(sample)
                .mdTextStyle(style)
                .lineLimit(2)
            Spacer(minLength: AppSpacing.s8)
            Text(spec)
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(AppColors.textSecondary)
                .fixedSize()
        }
    }

    // MARK: - Controls Card

    private var controlsCard: some View {
        MDCard {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                Text("Controls · 54 pt buttons, 44 pt targets")
                    .mdTextStyle(.overline)

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.s8), count: 3),
                    spacing: AppSpacing.s8
                ) {
                    Button("Primary") {}
                        .buttonStyle(.md(.primary))
                    Button("Secondary") {}
                        .buttonStyle(.md(.secondary))
                    Button("Outline") {}
                        .buttonStyle(.md(.outline))
                    Button("Destructive") {}
                        .buttonStyle(.md(.destructive))
                    Button("Disabled") {}
                        .buttonStyle(.md(.primary))
                        .disabled(true)
                    Button("Text") {}
                        .buttonStyle(.md(.text))
                }

                BadgeFlowLayout(horizontalSpacing: AppSpacing.s8, verticalSpacing: AppSpacing.s8) {
                    ForEach(SignalLevel.allCases) { level in
                        MDSignalBadge(level: level)
                    }
                    MDStatusBadge(title: "Estimate", style: .estimate)
                    MDStatusBadge(title: "Stable", style: .stable)
                }

                VStack(spacing: AppSpacing.s12) {
                    MDSegmentedControl(
                        options: DemoScope.allCases,
                        selection: $selectedScope,
                        title: \.rawValue
                    )

                    HStack(spacing: AppSpacing.s12) {
                        MDInlineToggle(isOn: $toggleOn, accessibilityLabel: "Active sensor toggle")
                        MDInlineToggle(isOn: $toggleOff, accessibilityLabel: "Standby sensor toggle")
                        MDSlider(
                            value: $readingValue,
                            in: 0...120,
                            step: 0.1,
                            accessibilityLabel: "Simulated magnetic field strength"
                        )
                    }
                }
            }
        }
    }

    // MARK: - Grouped List Sample

    private var groupedListSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s12) {
            Text("Grouped List · 18 pt radius")
                .mdTextStyle(.overline)

            MDGroupedList {
                Toggle(isOn: $audioFeedback) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Audio Tone")
                            .mdTextStyle(.headline)
                        Text("Pitch scales with relative magnetic intensity")
                            .mdTextStyle(.supporting)
                    }
                }
                .toggleStyle(MDToggleStyle())
                .padding(.horizontal, AppSpacing.cardPadding)
                .padding(.vertical, AppSpacing.s12)

                MDGroupedListDivider()

                Toggle(isOn: $hapticPulse) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Haptic Pulse")
                            .mdTextStyle(.headline)
                        Text("Tactile alert when signal enters High or Peak")
                            .mdTextStyle(.supporting)
                    }
                }
                .toggleStyle(MDToggleStyle())
                .padding(.horizontal, AppSpacing.cardPadding)
                .padding(.vertical, AppSpacing.s12)

                MDGroupedListDivider()

                HStack {
                    Text("Grid & Radii")
                        .mdTextStyle(.headline)
                    Spacer()
                    Text("20 · 16 · 22 / 18 / 16 pt")
                        .mdTextStyle(.supporting)
                }
                .padding(.horizontal, AppSpacing.cardPadding)
                .frame(minHeight: AppSpacing.minTapTarget)
            }
        }
    }
}

/// Simple wrapping layout for badges and chips.
private nonisolated struct BadgeFlowLayout: Layout {
    let horizontalSpacing: CGFloat
    let verticalSpacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX > 0 && currentX + size.width > maxWidth {
                currentX = 0
                currentY += rowHeight + verticalSpacing
                rowHeight = 0
            }
            currentX += size.width + horizontalSpacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth.isFinite ? maxWidth : currentX, height: currentY + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var currentX = bounds.minX
        var currentY = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX > bounds.minX && currentX + size.width > bounds.maxX {
                currentX = bounds.minX
                currentY += rowHeight + verticalSpacing
                rowHeight = 0
            }
            subview.place(
                at: CGPoint(x: currentX, y: currentY),
                proposal: ProposedViewSize(size)
            )
            currentX += size.width + horizontalSpacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

#Preview("Light") {
    DesignSystemGalleryView()
        .environment(ThemeManager())
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    DesignSystemGalleryView()
        .environment(ThemeManager())
        .preferredColorScheme(.dark)
}
