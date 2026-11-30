//
//  Metal_Detector_iOSApp.swift
//  Metal_Detector_iOS
//
//  Created by Muhammad Anfaal on 30/11/2026.
//

import SwiftUI

@main
struct Metal_Detector_iOSApp: App {
    @State private var themeManager = ThemeManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(themeManager)
                .preferredColorScheme(themeManager.preferredColorScheme)
        }
    }
}
