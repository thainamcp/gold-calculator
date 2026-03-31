import Foundation
import Combine

class GoldManager: ObservableObject {
    @Published var transactions: [GoldTransaction] = [] {
        didSet {
            saveTransactions()
        }
    }
    
    @Published var currentPricePerChi: Double = 0.0 {
        didSet {
            UserDefaults.standard.set(currentPricePerChi, forKey: "CurrentPricePerChi")
        }
    }
    
    private let storageKey = "SavedGoldTransactions"
    
    init() {
        loadTransactions()
        self.currentPricePerChi = UserDefaults.standard.double(forKey: "CurrentPricePerChi")
    }
    
    // MARK: - Core Logic
    
    var totalGoldInChi: Double {
        transactions.reduce(0) { $0 + $1.quantityInChi }
    }
    
    var totalCost: Double {
        transactions.reduce(0) { $0 + $1.totalCost }
    }
    
    var currentTotalValue: Double {
        totalGoldInChi * currentPricePerChi
    }
    
    var totalProfitOrLoss: Double {
        currentTotalValue - totalCost
    }
    
    // Filtered data for Swift Charts (Accumulated Gold Over Time)
    func accumulatedData(for filter: TimeFilter) -> [(date: Date, accumulatedChi: Double)] {
        let sorted = transactions.sorted { $0.purchaseDate < $1.purchaseDate }
        var result: [(Date, Double)] = []
        var runningTotal: Double = 0.0
        
        let threshold = filter.dateThreshold()
        
        for txn in sorted {
            runningTotal += txn.quantityInChi
            
            if let threshold = threshold {
                if txn.purchaseDate >= threshold {
                    result.append((txn.purchaseDate, runningTotal))
                }
            } else {
                result.append((txn.purchaseDate, runningTotal))
            }
        }
        
        // If there are transactions before the threshold but none after,
        // or we need a starting point for the chart:
        if let threshold = threshold, result.isEmpty && !sorted.isEmpty {
             // Just show the running total at the threshold line
            let priorTotal = sorted.filter { $0.purchaseDate < threshold }.reduce(0) { $0 + $1.quantityInChi }
            result.append((threshold, priorTotal))
            result.append((Date(), priorTotal))
        } else if let threshold = threshold, let firstValid = result.first, firstValid.0 > threshold {
            let priorTotal = sorted.filter { $0.purchaseDate < threshold }.reduce(0) { $0 + $1.quantityInChi }
            result.insert((threshold, priorTotal), at: 0)
            if result.last?.0.timeIntervalSince(Date()) ?? 0 < -86400 {
                result.append((Date(), runningTotal))
            }
        }
        
        return result
    }
    
    // MARK: - App logic
    
    func addTransaction(quantity: Double, unit: GoldUnit, pricePerChi: Double, date: Date) {
        let transaction = GoldTransaction(quantity: quantity, unit: unit, purchasePricePerChi: pricePerChi, purchaseDate: date)
        transactions.append(transaction)
    }
    
    func deleteTransaction(_ transaction: GoldTransaction) {
        transactions.removeAll { $0.id == transaction.id }
    }
    
    // MARK: - Persistence
    
    private func saveTransactions() {
        if let encoded = try? JSONEncoder().encode(transactions) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    private func loadTransactions() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([GoldTransaction].self, from: data) {
            self.transactions = decoded
        }
    }
}
