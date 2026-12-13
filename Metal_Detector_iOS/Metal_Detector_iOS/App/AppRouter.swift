//
//  AppRouter.swift
//  Metal_Detector_iOS
//

import Observation
import SwiftUI

/// Primary application tabs.
enum AppTab: String, CaseIterable, Identifiable, Sendable {
    case home
    case history
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "Home"
        case .history: "History"
        case .settings: "Settings"
        }
    }

    var assetName: String {
        switch self {
        case .home: "ic_tab_home"
        case .history: "ic_tab_history"
        case .settings: "ic_tab_settings"
        }
    }
}

/// Push destinations reachable from the Home (`Instruments`) tab.
enum HomeDestination: Hashable, Sendable {
    case liveDetector
    case metalIdentifier
    case compass
    case coinIdentifier
    case stoneIdentifier
    case metalGuide
}

/// Modal sheets presented globally across the app.
enum AppSheet: String, Identifiable, Sendable {
    case paywall
    case designSystemGallery

    var id: String { rawValue }
}

/// Centralized navigation state for tabs, navigation stacks, and global sheets.
@Observable
final class AppRouter {
    var selectedTab: AppTab = .home
    var homePath = NavigationPath()
    var historyPath = NavigationPath()
    var settingsPath = NavigationPath()
    var activeSheet: AppSheet?

    func navigate(to destination: HomeDestination) {
        selectedTab = .home
        homePath.append(destination)
    }

    func openHistory() {
        selectedTab = .history
    }

    func openSettings() {
        selectedTab = .settings
    }

    func present(_ sheet: AppSheet) {
        activeSheet = sheet
    }

    func popToRoot(tab: AppTab) {
        switch tab {
        case .home:
            homePath = NavigationPath()
        case .history:
            historyPath = NavigationPath()
        case .settings:
            settingsPath = NavigationPath()
        }
    }
}
