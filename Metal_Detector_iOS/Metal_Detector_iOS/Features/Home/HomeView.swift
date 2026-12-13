//
//  HomeView.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Instruments dashboard (Home tab) matching the Light & Dark reference designs.
struct HomeView: View {
    @Environment(AppRouter.self) private var router
    @Environment(HistoryStore.self) private var historyStore
    @Environment(SubscriptionStore.self) private var subscriptionStore

    private let gridColumns = [
        GridItem(.flexible(), spacing: AppSpacing.s12),
        GridItem(.flexible(), spacing: AppSpacing.s12)
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                HomeHeaderView(
                    isPro: subscriptionStore.isPro,
                    onProTap: { router.present(.paywall) },
                    onSettingsTap: { router.openSettings() }
                )

                VStack(alignment: .leading, spacing: AppSpacing.s4) {
                    Text("Instruments")
                        .mdTextStyle(.largeTitle)

                    Text("Measure fields, find direction, identify finds.")
                        .mdTextStyle(.supporting)
                }

                LiveDetectorHeroCard {
                    router.navigate(to: .liveDetector)
                }

                LazyVGrid(columns: gridColumns, spacing: AppSpacing.s12) {
                    InstrumentTileCard(
                        title: "Metal Identifier",
                        subtitle: "Magnetic response",
                        assetName: "ic_instrument_magnet"
                    ) {
                        router.navigate(to: .metalIdentifier)
                    }

                    InstrumentTileCard(
                        title: "Compass",
                        subtitle: "Heading and XYZ field",
                        assetName: "ic_instrument_compass"
                    ) {
                        router.navigate(to: .compass)
                    }

                    InstrumentTileCard(
                        title: "Coin Identifier",
                        subtitle: "Estimate from a photo",
                        assetName: "ic_instrument_coin"
                    ) {
                        router.navigate(to: .coinIdentifier)
                    }

                    InstrumentTileCard(
                        title: "Stone Identifier",
                        subtitle: "Estimate from a photo",
                        assetName: "ic_instrument_stone"
                    ) {
                        router.navigate(to: .stoneIdentifier)
                    }
                }

                MetalGuideBannerCard {
                    router.navigate(to: .metalGuide)
                }

                RecentActivitySection(
                    records: historyStore.recentRecords(limit: 3),
                    onViewAll: { router.openHistory() }
                )
            }
            .padding(.top, AppSpacing.s8)
            .padding(.bottom, AppSpacing.s24)
            .mdScreenMargin()
        }
        .mdCanvasBackground()
        .toolbar(.hidden, for: .navigationBar)
    }
}

private extension HomeView {
    static func previewHistoryStore() -> HistoryStore {
        let store = HistoryStore()
        store.add(
            ActivityRecord(
                kind: .coinEstimate,
                title: "Coin estimate",
                subtitle: "Yesterday, 19:05",
                summaryValue: "75% match"
            )
        )
        store.add(
            ActivityRecord(
                kind: .detectorScan,
                title: "Detector scan",
                subtitle: "Today, 14:20 · 00:42",
                summaryValue: "Peak 61.3 µT"
            )
        )
        return store
    }
}

#Preview("Light") {
    NavigationStack {
        HomeView()
    }
    .environment(AppRouter())
    .environment(HomeView.previewHistoryStore())
    .environment(SubscriptionStore())
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    NavigationStack {
        HomeView()
    }
    .environment(AppRouter())
    .environment(HomeView.previewHistoryStore())
    .environment(SubscriptionStore())
    .preferredColorScheme(.dark)
}
