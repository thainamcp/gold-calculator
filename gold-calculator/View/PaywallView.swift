import SwiftUI

struct PaywallView: View {
    @EnvironmentObject var storeManager: StoreManager
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedPlanId: String? = nil
    
    var body: some View {
        ZStack {
            Color.dynamicBackground.ignoresSafeArea()
            
            VStack(spacing: 24) {
                HStack {
                    Spacer()
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                }
                
                BreathingIcon(systemName: "crown.fill", color: .yellow)
                    .padding(.top, 40)
                
                Text("Upgrade to Premium")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.textPrimary)
                
                Text("Unlock unlimited transactions, advanced insights, and exclusive features.")
                    .font(.body)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                
                Spacer()
                
                VStack(spacing: 16) {
                    SubscriptionCard(
                        title: storeManager.yearlyPlan.title,
                        price: storeManager.yearlyPlan.priceString,
                        isSelected: selectedPlanId == storeManager.yearlyPlan.id
                    ) {
                        selectedPlanId = storeManager.yearlyPlan.id
                    }
                    
                    SubscriptionCard(
                        title: storeManager.weeklyPlan.title,
                        price: storeManager.weeklyPlan.priceString,
                        isSelected: selectedPlanId == storeManager.weeklyPlan.id
                    ) {
                        selectedPlanId = storeManager.weeklyPlan.id
                    }
                }
                
                Spacer()
                
                Button(action: {
                    if let planId = selectedPlanId {
                        storeManager.purchase(planId: planId)
                    }
                }) {
                    if storeManager.isFetching {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .frame(maxWidth: .infinity)
                            .padding()
                    } else {
                        Text("Continue")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(selectedPlanId == nil ? Color.gray.opacity(0.3) : PastelColor.accent)
                )
                .disabled(selectedPlanId == nil || storeManager.isFetching)
                .padding(.horizontal, 24)
                
                Button("Restore Purchases") {
                    storeManager.restorePurchases()
                }
                .font(.footnote)
                .foregroundColor(.secondary)
                .padding(.bottom, 24)
            }
        }
        .onAppear {
            if selectedPlanId == nil {
                selectedPlanId = storeManager.yearlyPlan.id // default selection
            }
        }
        .onChange(of: storeManager.isPremium) { newValue in
            if newValue {
                dismiss() // Close paywall when purchase succeeds
            }
        }
    }
}
