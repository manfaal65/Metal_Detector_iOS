//
//  MDButton.swift
//  Metal_Detector_iOS
//

import CoreFoundation
import SwiftUI

/// Visual variants for instrument-grade buttons.
enum MDButtonVariant: Sendable {
    case primary
    case secondary
    case outline
    case destructive
    case text
}

/// Standardized 54 pt button style (44 pt minimum tap target for text buttons)
/// with 16 pt corner radius and automatic disabled state handling.
struct MDButtonStyle: ButtonStyle {
    let variant: MDButtonVariant
    var fullWidth: Bool = true

    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        let isTextOnly = variant == .text
        configuration.label
            .font(AppTypography.headline)
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .foregroundStyle(foregroundColor)
            .padding(.horizontal, AppSpacing.s16)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .frame(
                height: isTextOnly ? nil : AppSpacing.buttonHeight,
                alignment: .center
            )
            .frame(minHeight: AppSpacing.minTapTarget)
            .background(backgroundShape)
            .overlay(borderOverlay)
            .contentShape(RoundedRectangle(cornerRadius: AppRadius.button, style: .continuous))
            .opacity(pressOpacity(isPressed: configuration.isPressed))
            .scaleEffect(pressScale(isPressed: configuration.isPressed))
            .animation(
                reduceMotion ? nil : .easeOut(duration: 0.14),
                value: configuration.isPressed
            )
    }

    private var foregroundColor: Color {
        if !isEnabled {
            return variant == .primary ? AppColors.disabledText : AppColors.textSecondary.opacity(0.6)
        }
        switch variant {
        case .primary: return .white
        case .secondary: return AppColors.textPrimary
        case .outline: return AppColors.outlineButtonText
        case .destructive: return AppColors.destructiveText
        case .text: return AppColors.textButtonForeground
        }
    }

    @ViewBuilder
    private var backgroundShape: some View {
        let shape = RoundedRectangle(cornerRadius: AppRadius.button, style: .continuous)
        if !isEnabled && variant == .primary {
            shape.fill(AppColors.disabledFill)
        } else {
            switch variant {
            case .primary:
                shape.fill(AppColors.primaryFill)
            case .secondary:
                shape.fill(AppColors.surface2)
            case .destructive:
                shape.fill(AppColors.destructiveFill)
            case .outline, .text:
                Color.clear
            }
        }
    }

    @ViewBuilder
    private var borderOverlay: some View {
        if variant == .outline {
            RoundedRectangle(cornerRadius: AppRadius.button, style: .continuous)
                .strokeBorder(AppColors.border, lineWidth: 1)
        }
    }

    private func pressOpacity(isPressed: Bool) -> Double {
        if !isEnabled {
            return variant == .primary ? 1.0 : 0.65
        }
        return isPressed ? 0.86 : 1.0
    }

    private func pressScale(isPressed: Bool) -> CGFloat {
        guard !reduceMotion, isEnabled, isPressed else { return 1.0 }
        return 0.98
    }
}

extension ButtonStyle where Self == MDButtonStyle {
    /// Applies the Metal Detector Design System button style.
    static func md(_ variant: MDButtonVariant, fullWidth: Bool = true) -> MDButtonStyle {
        MDButtonStyle(variant: variant, fullWidth: fullWidth)
    }
}
