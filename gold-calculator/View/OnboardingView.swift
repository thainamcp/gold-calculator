import SwiftUI

struct OnboardingPage {
    let title: String
    let subtitle: String
    let iconName: String
    let iconColor: Color
}

struct OnboardingView: View {
    @EnvironmentObject var appState: AppStateManager
    @State private var currentPage = 0
    
    let pages: [OnboardingPage] = [
        OnboardingPage(title: "Track Your Gold", subtitle: "Easily log your gold purchases over time.", iconName: "bitcoinsign.circle.fill", iconColor: PastelColor.accent),
        OnboardingPage(title: "Calculate Profits", subtitle: "Update the market price to see your gains and losses instantly.", iconName: "chart.line.uptrend.xyaxis.circle.fill", iconColor: .teal),
        OnboardingPage(title: "Get Insights", subtitle: "Visualize your portfolio growth with beautiful charts.", iconName: "chart.pie.fill", iconColor: .indigo)
    ]
    
    var body: some View {
        ZStack {
            Color.dynamicBackground.ignoresSafeArea()
            
            VStack {
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))
                
                Spacer()
                
                Button(action: {
                    if currentPage < pages.count - 1 {
                        withAnimation {
                            currentPage += 1
                        }
                    } else {
                        appState.hasSeenOnboarding = true
                    }
                }) {
                    Text(currentPage == pages.count - 1 ? "Get Started" : "Next")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(PastelColor.accent)
                        )
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            BreathingIcon(systemName: page.iconName, color: page.iconColor)
            
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text(page.subtitle)
                    .font(.system(size: 18, weight: .regular, design: .rounded))
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            Spacer()
        }
    }
}
