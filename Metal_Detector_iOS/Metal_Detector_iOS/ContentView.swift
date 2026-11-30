//
//  ContentView.swift
//  Metal_Detector_iOS
//
//  Created by Muhammad Anfaal on 30/11/2026.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        DesignSystemGalleryView()
    }
}

#Preview {
    ContentView()
        .environment(ThemeManager())
}
