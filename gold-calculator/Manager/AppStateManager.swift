import Foundation
import SwiftUI
import Combine

class AppStateManager: ObservableObject {
    @Published var hasSeenOnboarding: Bool {
        didSet {
            UserDefaults.standard.set(hasSeenOnboarding, forKey: "HasSeenOnboarding")
        }
    }
    
    @Published var shouldShowPaywall: Bool = false
    @Published var shouldShowPricePrompt: Bool = false
    
    // We only want to show the prompt once per session when entering the home screen
    var hasPromptedPriceThisSession: Bool = false
    
    init() {
        self.hasSeenOnboarding = UserDefaults.standard.bool(forKey: "HasSeenOnboarding")
    }
    
    func appEnteredHome() {
        if !hasPromptedPriceThisSession {
            shouldShowPricePrompt = true
            hasPromptedPriceThisSession = true
        }
    }
}
