//
//  RecentActivitySection.swift
//  Metal_Detector_iOS
//

import SwiftUI

/// Recent activity header and grouped list displayed at the bottom of the Home screen.
struct RecentActivitySection: View {
    let records: [ActivityRecord]
    let onViewAll: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s8) {
            HStack(alignment: .center) {
                Text("Recent activity")
                    .mdTextStyle(.sectionTitle)

                Spacer()

                Button("View all", action: onViewAll)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppColors.outlineButtonText)
                    .frame(minHeight: AppSpacing.minTapTarget)
                    .contentShape(Rectangle())
            }

            MDGroupedList {
                if records.isEmpty {
                    HStack(spacing: AppSpacing.s12) {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(AppColors.surface2)
                            .frame(width: 38, height: 38)
                            .overlay {
                                Image("ic_instrument_detector")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 18, height: 18)
                                    .foregroundStyle(AppColors.textSecondary)
                            }

                        VStack(alignment: .leading, spacing: 2) {
                            Text("No recent activity")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(AppColors.textPrimary)
                            Text("Run a live scan or photo estimate to log results")
                                .font(.system(size: 13, weight: .regular))
                                .foregroundStyle(AppColors.textSecondary)
                        }

                        Spacer()
                    }
                    .padding(.horizontal, AppSpacing.cardPadding)
                    .padding(.vertical, AppSpacing.s12)
                } else {
                    ForEach(Array(records.enumerated()), id: \.element.id) { index, record in
                        if index > 0 {
                            MDGroupedListDivider()
                        }
                        activityRow(for: record)
                    }
                }
            }
        }
    }

    private func activityRow(for record: ActivityRecord) -> some View {
        HStack(spacing: AppSpacing.s12) {
            activityBadge(for: record.kind)

            VStack(alignment: .leading, spacing: 2) {
                Text(record.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
                    .lineLimit(1)

                Text(record.subtitle)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(AppColors.textSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: AppSpacing.s8)

            Text(record.summaryValue)
                .font(.system(size: 15, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(AppColors.textSecondary)
                .lineLimit(1)
        }
        .padding(.horizontal, AppSpacing.cardPadding)
        .padding(.vertical, AppSpacing.s12)
        .frame(minHeight: AppSpacing.minTapTarget)
    }

    @ViewBuilder
    private func activityBadge(for kind: ActivityKind) -> some View {
        switch kind {
        case .detectorScan:
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(AppColors.activityDetectorBg)
                .frame(width: 38, height: 38)
                .overlay {
                    Image("ic_instrument_detector")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 18, height: 18)
                        .foregroundStyle(Color.white)
                }
        case .coinEstimate:
            Image("ic_activity_coin")
                .renderingMode(.original)
                .resizable()
                .scaledToFit()
                .frame(width: 38, height: 38)
        case .compassSession:
            Image("ic_instrument_compass")
                .renderingMode(.original)
                .resizable()
                .scaledToFit()
                .frame(width: 38, height: 38)
        case .stoneEstimate:
            Image("ic_instrument_stone")
                .renderingMode(.original)
                .resizable()
                .scaledToFit()
                .frame(width: 38, height: 38)
        }
    }
}
