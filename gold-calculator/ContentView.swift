//
//  ContentView.swift
//  gold-calculator
//
//  Created by thainam on 31/3/26.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppStateManager
    
    var body: some View {
        Group {
            if !appState.hasSeenOnboarding {
                OnboardingView()
            } else {
                HomeView()
            }
        }
        .animation(.easeInOut, value: appState.hasSeenOnboarding)
    }
}

#Preview {
    ContentView()
        .environmentObject(AppStateManager())
        .environmentObject(GoldManager())
        .environmentObject(StoreManager())
}
