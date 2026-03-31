import Foundation

enum TimeFilter: String, CaseIterable, Identifiable {
    case week = "Week"
    case month = "Month"
    case year = "Year"
    case all = "All Time"
    
    var id: String { self.rawValue }
    
    // Predicate or date threshold for filtering
    func dateThreshold(from today: Date = Date()) -> Date? {
        let calendar = Calendar.current
        switch self {
        case .week:
            return calendar.date(byAdding: .day, value: -7, to: today)
        case .month:
            return calendar.date(byAdding: .month, value: -1, to: today)
        case .year:
            return calendar.date(byAdding: .year, value: -1, to: today)
        case .all:
            return nil
        }
    }
}
