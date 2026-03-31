import SwiftUI

struct SubscriptionCard: View {
    let title: String
    let price: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text(price)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isSelected ? .accentColor : .gray.opacity(0.3))
                    .font(.title2)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? PastelColor.primary.opacity(0.2) : Color.dynamicSurface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? PastelColor.primary : Color.gray.opacity(0.2), lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .padding(.horizontal)
    }
}

// Formatters for display
let currencyFormatter: NumberFormatter = {
    let formatter = NumberFormatter()
    formatter.numberStyle = .currency
    formatter.currencySymbol = "₫" // Assuming VND based on đơn vị 'chỉ'
    formatter.maximumFractionDigits = 0
    return formatter
}()

struct TransactionCell: View {
    let transaction: GoldTransaction
    let profitLoss: Double
    
    var isProfit: Bool {
        profitLoss >= 0
    }
    
    var body: some View {
        HStack {
            ZStack {
                Circle()
                    .fill(PastelColor.card1.opacity(0.5))
                    .frame(width: 50, height: 50)
                Image(systemName: "cube.fill")
                    .foregroundColor(.teal)
                    .font(.title3)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("\(transaction.quantity, specifier: "%.1f") \(transaction.unit.rawValue)")
                    .font(.headline)
                Text(transaction.purchaseDate, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(currencyFormatter.string(from: NSNumber(value: transaction.totalCost)) ?? "")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                // Show current profit/loss if current price is set, else just unit cost
                HStack(spacing: 2) {
                    Image(systemName: isProfit ? "arrow.up.right" : "arrow.down.right")
                    Text(currencyFormatter.string(from: NSNumber(value: abs(profitLoss))) ?? "")
                }
                .font(.caption)
                .foregroundColor(isProfit ? .green : .red)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal)
        .glassCardStyle()
    }
}
