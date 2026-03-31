import SwiftUI

struct BreathingIcon: View {
    let systemName: String
    let color: Color
    
    @State private var isBreathing = false
    
    var body: some View {
        ZStack {
            // Background pulsing layer
            Circle()
                .fill(color.opacity(isBreathing ? 0.3 : 0.6))
                .scaleEffect(isBreathing ? 1.4 : 1.0)
                .frame(width: 80, height: 80)
                .animation(
                    Animation.easeInOut(duration: 2.0)
                        .repeatForever(autoreverses: true),
                    value: isBreathing
                )
            
            // Middle pulsing layer
            Circle()
                .fill(color.opacity(isBreathing ? 0.5 : 0.8))
                .scaleEffect(isBreathing ? 1.15 : 1.0)
                .frame(width: 80, height: 80)
                .animation(
                    Animation.easeInOut(duration: 2.0)
                        .repeatForever(autoreverses: true)
                        .delay(0.2),
                    value: isBreathing
                )
            
            // Solid front layer
            Circle()
                .fill(color)
                .frame(width: 80, height: 80)
                .shadow(color: color.opacity(0.4), radius: 10, x: 0, y: 5)
            
            // Icon
            Image(systemName: systemName)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            
        }
        .onAppear {
            isBreathing = true
        }
    }
}
