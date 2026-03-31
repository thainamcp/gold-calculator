import SwiftUI

struct AddGoldView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var goldManager: GoldManager
    
    @State private var quantity: Double = 1.0
    @State private var unit: GoldUnit = .chi
    @State private var purchaseDate: Date = Date()
    @State private var purchasePricePerChiString: String = ""
    
    // Binding for formatting numbers on the fly
    private var formattedPriceBinding: Binding<String> {
        Binding<String>(
            get: { self.purchasePricePerChiString },
            set: { newValue in
                let unformatted = newValue.replacingOccurrences(of: ",", with: "")
                if let number = Double(unformatted) {
                    let formatter = NumberFormatter()
                    formatter.numberStyle = .decimal
                    formatter.maximumFractionDigits = 0
                    self.purchasePricePerChiString = formatter.string(from: NSNumber(value: number)) ?? ""
                } else if newValue.isEmpty {
                    self.purchasePricePerChiString = ""
                }
            }
        )
    }
    
    private var rawPurchasePrice: Double? {
        let unformatted = purchasePricePerChiString.replacingOccurrences(of: ",", with: "")
        return Double(unformatted)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Gold Details")) {
                    HStack {
                        Text("Quantity")
                        Spacer()
                        Stepper("\(quantity, specifier: "%.1f")", value: $quantity, in: 0.1...100, step: 0.1)
                            .frame(width: 150)
                    }
                    
                    Picker("Unit", selection: $unit) {
                        ForEach(GoldUnit.allCases) { unit in
                            Text(unit.rawValue).tag(unit)
                        }
                    }
                }
                
                Section(header: Text("Purchase Information")) {
                    DatePicker("Purchase Date", selection: $purchaseDate, in: ...Date(), displayedComponents: .date)
                    
                    VStack(alignment: .leading) {
                        Text("Purchase Price (per Chỉ)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        TextField("e.g. 7,500,000", text: formattedPriceBinding)
                            .keyboardType(.decimalPad)
                            .padding(.vertical, 4)
                    }
                }
                
                Button(action: saveTransaction) {
                    Text("Save Purchase")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(PastelColor.accent)
                        )
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
                .padding(.top, 16)
                .disabled(rawPurchasePrice == nil)
            }
            .navigationTitle("Add Gold")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func saveTransaction() {
        guard let pricePerChi = rawPurchasePrice else { return }
        
        goldManager.addTransaction(
            quantity: quantity,
            unit: unit,
            pricePerChi: pricePerChi,
            date: purchaseDate
        )
        
        dismiss()
    }
}
