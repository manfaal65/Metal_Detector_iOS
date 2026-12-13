//
//  RootTabView.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Root tab container coordinating Home, History, Settings, and global sheets.
struct RootTabView: View {
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var bindableRouter = router

        TabView(selection: $bindableRouter.selectedTab) {
            NavigationStack(path: $bindableRouter.homePath) {
                HomeView()
                    .navigationDestination(for: HomeDestination.self) { destination in
                        destinationView(for: destination)
                    }
            }
            .tabItem {
                Label {
                    Text(AppTab.home.title)
                } icon: {
                    Image(AppTab.home.assetName)
                        .renderingMode(.template)
                }
            }
            .tag(AppTab.home)

            NavigationStack(path: $bindableRouter.historyPath) {
                HistoryView()
            }
            .tabItem {
                Label {
                    Text(AppTab.history.title)
                } icon: {
                    Image(AppTab.history.assetName)
                        .renderingMode(.template)
                }
            }
            .tag(AppTab.history)

            NavigationStack(path: $bindableRouter.settingsPath) {
                SettingsView()
            }
            .tabItem {
                Label {
                    Text(AppTab.settings.title)
                } icon: {
                    Image(AppTab.settings.assetName)
                        .renderingMode(.template)
                }
            }
            .tag(AppTab.settings)
        }
        .tint(AppColors.brandBlue)
        .sheet(item: $bindableRouter.activeSheet) { sheet in
            switch sheet {
            case .paywall:
                PaywallView()
            case .designSystemGallery:
                NavigationStack {
                    DesignSystemGalleryView()
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button("Done") {
                                    router.activeSheet = nil
                                }
                            }
                        }
                }
            }
        }
    }

    @ViewBuilder
    private func destinationView(for destination: HomeDestination) -> some View {
        switch destination {
        case .liveDetector:
            LiveDetectorView()
        case .metalIdentifier:
            MetalIdentifierView()
        case .compass:
            CompassView()
        case .coinIdentifier:
            CoinIdentifierView()
        case .stoneIdentifier:
            StoneIdentifierView()
        case .metalGuide:
            MetalGuideView()
        }
    }
}

#Preview {
    RootTabView()
        .environment(ThemeManager())
        .environment(AppRouter())
        .environment(HistoryStore())
        .environment(SettingsStore())
        .environment(SubscriptionStore())
        .environment(MagnetometerService())
        .environment(CompassService())
        .environment(PhotoIdentifierService())
}
