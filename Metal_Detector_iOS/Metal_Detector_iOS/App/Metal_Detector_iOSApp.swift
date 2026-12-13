//
//  Metal_Detector_iOSApp.swift
//  Metal_Detector_iOS
//

import SwiftUI

@main
struct Metal_Detector_iOSApp: App {
    @State private var themeManager = ThemeManager()
    @State private var router = AppRouter()
    @State private var historyStore = HistoryStore()
    @State private var settingsStore = SettingsStore()
    @State private var subscriptionStore = SubscriptionStore()
    @State private var magnetometerService = MagnetometerService()
    @State private var compassService = CompassService()
    @State private var photoIdentifierService = PhotoIdentifierService()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(themeManager)
                .environment(router)
                .environment(historyStore)
                .environment(settingsStore)
                .environment(subscriptionStore)
                .environment(magnetometerService)
                .environment(compassService)
                .environment(photoIdentifierService)
                .preferredColorScheme(themeManager.preferredColorScheme)
        }
    }
}
