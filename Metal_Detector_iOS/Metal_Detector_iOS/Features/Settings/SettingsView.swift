//
//  SettingsView.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Application settings tab for theme, feedback preferences, and design verification.
struct SettingsView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(SettingsStore.self) private var settingsStore
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var bindableTheme = themeManager
        @Bindable var bindableSettings = settingsStore

        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s20) {
                Text("Settings")
                    .mdTextStyle(.largeTitle)

                VStack(alignment: .leading, spacing: AppSpacing.s12) {
                    Text("Appearance")
                        .mdTextStyle(.overline)

                    MDSegmentedControl(
                        options: AppThemeMode.allCases,
                        selection: $bindableTheme.mode,
                        title: \.displayName
                    )
                }

                VStack(alignment: .leading, spacing: AppSpacing.s12) {
                    Text("Feedback")
                        .mdTextStyle(.overline)

                    MDGroupedList {
                        Toggle("Audio Tone", isOn: $bindableSettings.audioEnabled)
                            .mdTextStyle(.headline)
                            .toggleStyle(MDToggleStyle())
                            .padding(.horizontal, AppSpacing.cardPadding)
                            .padding(.vertical, AppSpacing.s8)

                        MDGroupedListDivider()

                        Toggle("Haptic Pulse", isOn: $bindableSettings.hapticsEnabled)
                            .mdTextStyle(.headline)
                            .toggleStyle(MDToggleStyle())
                            .padding(.horizontal, AppSpacing.cardPadding)
                            .padding(.vertical, AppSpacing.s8)
                    }
                }

                Button("Open Design System Gallery") {
                    router.present(.designSystemGallery)
                }
                .buttonStyle(.md(.secondary))
            }
            .padding(.vertical, AppSpacing.s16)
            .mdScreenMargin()
        }
        .mdCanvasBackground()
        .toolbar(.hidden, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
    .environment(ThemeManager())
    .environment(SettingsStore())
    .environment(AppRouter())
}
