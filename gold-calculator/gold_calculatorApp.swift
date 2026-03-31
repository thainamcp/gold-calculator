//
//  gold_calculatorApp.swift
//  gold-calculator
//
//  Created by thainam on 31/3/26.
//

import SwiftUI

@main
struct gold_calculatorApp: App {
    @StateObject private var appState = AppStateManager()
    @StateObject private var goldManager = GoldManager()
    @StateObject private var storeManager = StoreManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environmentObject(goldManager)
                .environmentObject(storeManager)
                // Set consistent dark mode based on the user's settings,
                // but pastel styles handle both appearance modes.
        }
    }
}
