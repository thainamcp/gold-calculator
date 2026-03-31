import Foundation

enum GoldUnit: String, Codable, CaseIterable, Identifiable {
    case phan = "Phân"
    case chi = "Chỉ"
    case luong = "Lượng (Cây)"
    
    var id: String { self.rawValue }
    
    // Multiplier relative to "chỉ". 
    // 1 lượng = 10 chỉ
    // 1 phân = 0.1 chỉ
    var multiplier: Double {
        switch self {
        case .phan: return 0.1
        case .chi: return 1.0
        case .luong: return 10.0
        }
    }
}

struct GoldTransaction: Identifiable, Codable {
    var id: UUID = UUID()
    var quantity: Double
    var unit: GoldUnit
    var purchasePricePerChi: Double // The price per 1 "chỉ" at the time of purchase
    var purchaseDate: Date
    
    // Derived property: Amount of gold in "chỉ"
    var quantityInChi: Double {
        return quantity * unit.multiplier
    }
    
    // Derived property: Total cost of this transaction
    var totalCost: Double {
        return quantityInChi * purchasePricePerChi
    }
    
    // Calculate profit or loss given current market price per "chỉ"
    func profitLoss(currentPricePerChi: Double) -> Double {
        let currentValue = quantityInChi * currentPricePerChi
        return currentValue - totalCost
    }
}
