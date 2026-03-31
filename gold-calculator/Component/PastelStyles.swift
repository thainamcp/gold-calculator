import SwiftUI

struct PastelColor {
    static let primary = Color(red: 0.96, green: 0.82, blue: 0.76) // Soft peach
    static let background = Color("BackgroundColor") // Assuming Asset catalog setup, fallback to system
    static let surface = Color("SurfaceColor")
    static let accent = Color(red: 0.90, green: 0.65, blue: 0.60) // Deeper peach for emphasis
    static let card1 = Color(red: 0.88, green: 0.94, blue: 0.91) // Soft mint
    static let card2 = Color(red: 0.95, green: 0.89, blue: 0.95) // Soft lavender
}

extension Color {
    // Dynamic colors for light/dark mode fallback without Asset Catalog
    static let dynamicBackground = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark ? UIColor.systemBackground : UIColor(red: 0.98, green: 0.98, blue: 0.99, alpha: 1.0)
    })
    
    static let dynamicSurface = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark ? UIColor.secondarySystemBackground : UIColor.white
    })
    
    static let textPrimary = Color.primary
    static let textSecondary = Color.secondary
}

struct GlassmorphismModifier: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.dynamicSurface)
                    .shadow(color: colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.05), radius: 15, x: 0, y: 5)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.white.opacity(colorScheme == .dark ? 0.1 : 0.8), lineWidth: 1)
            )
    }
}

extension View {
    func glassCardStyle() -> some View {
        self.modifier(GlassmorphismModifier())
    }
}
