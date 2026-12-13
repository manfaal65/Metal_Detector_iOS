//
//  MDAssetIcon.swift
//  Metal_Detector_iOS
//

import CoreFoundation
import SwiftUI
import UIKit

/// Renders a custom template asset from `Assets.xcassets` when present,
/// falling back to a matching SF Symbol if the asset has not been added yet.
struct MDAssetIcon: View {
    let assetName: String
    let fallbackSystemName: String
    var size: CGFloat = 18
    var weight: Font.Weight = .semibold

    var body: some View {
        if UIImage(named: assetName) != nil {
            Image(assetName)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
        } else {
            Image(systemName: fallbackSystemName)
                .font(.system(size: size, weight: weight))
        }
    }
}
