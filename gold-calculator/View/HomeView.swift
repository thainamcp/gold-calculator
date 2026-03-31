import SwiftUI
import Charts

struct HomeView: View {
    @EnvironmentObject var appState: AppStateManager
    @EnvironmentObject var goldManager: GoldManager
    @EnvironmentObject var storeManager: StoreManager
    
    @State private var showingAddGold = false
    @State private var selectedFilter: TimeFilter = .all
    @State private var inputPriceString: String = ""
    
    // Binding for formatting numbers on the fly
    private var formattedPriceBinding: Binding<String> {
        Binding<String>(
            get: { self.inputPriceString },
            set: { newValue in
                let unformatted = newValue.replacingOccurrences(of: ",", with: "")
                if let number = Double(unformatted) {
                    let formatter = NumberFormatter()
                    formatter.numberStyle = .decimal
                    formatter.maximumFractionDigits = 0
                    self.inputPriceString = formatter.string(from: NSNumber(value: number)) ?? ""
                } else if newValue.isEmpty {
                    self.inputPriceString = ""
                }
            }
        )
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.dynamicBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        headerSection
                        
                        summarySection
                        
                        chartSection
                        
                        transactionsSection
                    }
                    .padding(.bottom, 100)
                }
                
                // Floating Action Button
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: {
                            showingAddGold = true
                        }) {
                            Image(systemName: "plus")
                                .font(.title)
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(
                                    Circle().fill(PastelColor.accent)
                                        .shadow(color: PastelColor.accent.opacity(0.4), radius: 8, x: 0, y: 4)
                                )
                        }
                        .padding(.trailing, 24)
                        .padding(.bottom, 24)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingAddGold) {
                AddGoldView()
            }
            .sheet(isPresented: $appState.shouldShowPaywall) {
                PaywallView()
            }
        }
        .onAppear {
            appState.appEnteredHome()
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.maximumFractionDigits = 0
            inputPriceString = formatter.string(from: NSNumber(value: goldManager.currentPricePerChi)) ?? ""
            if goldManager.currentPricePerChi == 0 {
                inputPriceString = ""
            }
        }
        .alert("Current Gold Price", isPresented: $appState.shouldShowPricePrompt, actions: {
            TextField("e.g. 7,500,000", text: formattedPriceBinding)
                .keyboardType(.decimalPad)
            Button("Save", action: {
                let unformatted = inputPriceString.replacingOccurrences(of: ",", with: "")
                if let price = Double(unformatted) {
                    goldManager.currentPricePerChi = price
                }
            })
            Button("Cancel", role: .cancel) { }
        }, message: {
            Text("Enter the current market price per Chỉ to see accurate profit and loss.")
        })
    }
    
    // MARK: - Sections
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Gold Calculator")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                
                Button(action: {
                    let formatter = NumberFormatter()
                    formatter.numberStyle = .decimal
                    formatter.maximumFractionDigits = 0
                    inputPriceString = formatter.string(from: NSNumber(value: goldManager.currentPricePerChi)) ?? ""
                    if goldManager.currentPricePerChi == 0 { inputPriceString = "" }
                    appState.shouldShowPricePrompt = true
                }) {
                    HStack(spacing: 4) {
                        Text("Market Price:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(currencyFormatter.string(from: NSNumber(value: goldManager.currentPricePerChi)) ?? "0 ₫")
                            .font(.subheadline.bold())
                            .foregroundColor(PastelColor.accent)
                        
                        Image(systemName: "pencil")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            if !storeManager.isPremium {
                Button(action: {
                    appState.shouldShowPaywall = true
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "crown.fill")
                        Text("PREMIUM")
                    }
                    .font(.caption.bold())
                    .foregroundColor(.yellow)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.yellow.opacity(0.2))
                    .cornerRadius(12)
                }
            }
            
            Button(action: {
                // Open Settings (Placeholder)
            }) {
                Image(systemName: "gearshape.fill")
                    .font(.title3)
                    .foregroundColor(.secondary)
                    .padding(8)
                    .background(Circle().fill(Color.dynamicSurface))
            }
        }
        .padding(.horizontal)
        .padding(.top, 16)
    }
    
    private var summarySection: some View {
        HStack(spacing: 16) {
            // Total Gold
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "cube.fill")
                        .foregroundColor(PastelColor.accent)
                    Text("Total Gold")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Text("\(goldManager.totalGoldInChi, specifier: "%.1f") Chỉ")
                    .font(.title2.bold())
                    .minimumScaleFactor(0.5)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .glassCardStyle()
            
            // Profit / Loss
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: goldManager.totalProfitOrLoss >= 0 ? "arrow.up.right" : "arrow.down.right")
                        .foregroundColor(goldManager.totalProfitOrLoss >= 0 ? .green : .red)
                    Text("P / L")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Text(currencyFormatter.string(from: NSNumber(value: abs(goldManager.totalProfitOrLoss))) ?? "0")
                    .font(.title2.bold())
                    .minimumScaleFactor(0.5)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .glassCardStyle()
        }
        .padding(.horizontal)
    }
    
    private var chartSection: some View {
        VStack(alignment: .leading) {
            HStack {
                Text("Growth Over Time")
                    .font(.headline)
                Spacer()
                
                // Time Filters
                HStack {
                    ForEach(TimeFilter.allCases) { filter in
                        Text(filter.rawValue)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(selectedFilter == filter ? PastelColor.accent : Color.clear)
                            .foregroundColor(selectedFilter == filter ? .white : .secondary)
                            .cornerRadius(8)
                            .onTapGesture {
                                withAnimation {
                                    selectedFilter = filter
                                }
                            }
                    }
                }
            }
            .padding(.horizontal)
            
            let dataPoints = goldManager.accumulatedData(for: selectedFilter)
            
            if dataPoints.isEmpty {
                VStack {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.largeTitle)
                        .foregroundColor(.gray.opacity(0.3))
                        .padding(.bottom, 8)
                    Text("No transactions in this period.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 200)
                .glassCardStyle()
                .padding(.horizontal)
            } else {
                Chart {
                    ForEach(dataPoints, id: \.date) { item in
                        LineMark(
                            x: .value("Date", item.date),
                            y: .value("Chỉ", item.accumulatedChi)
                        )
                        .foregroundStyle(PastelColor.accent.gradient)
                        .interpolationMethod(.monotone)
                        
                        AreaMark(
                            x: .value("Date", item.date),
                            y: .value("Chỉ", item.accumulatedChi)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                gradient: Gradient(colors: [PastelColor.accent.opacity(0.4), Color.clear]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .interpolationMethod(.monotone)
                    }
                }
                .chartXAxis {
                    AxisMarks(stroke: StrokeStyle(lineWidth: 0))
                }
                .frame(height: 200)
                .padding()
                .glassCardStyle()
                .padding(.horizontal)
            }
        }
    }
    
    private var transactionsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recent Transactions")
                .font(.headline)
                .padding(.horizontal)
            
            if goldManager.transactions.isEmpty {
                Text("Tap the + button to add your first gold purchase.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
                    .frame(maxWidth: .infinity)
            } else {
                ForEach(goldManager.transactions.sorted(by: { $0.purchaseDate > $1.purchaseDate })) { transaction in
                    SwipeableTransactionCell(
                        transaction: transaction,
                        profitLoss: transaction.profitLoss(currentPricePerChi: goldManager.currentPricePerChi),
                        onDelete: {
                            goldManager.deleteTransaction(transaction)
                        }
                    )
                }
            }
        }
    }
}

struct SwipeableTransactionCell: View {
    let transaction: GoldTransaction
    let profitLoss: Double
    let onDelete: () -> Void
    
    @State private var offset: CGFloat = 0
    @State private var isDeleted = false
    
    var body: some View {
        if !isDeleted {
            ZStack(alignment: .trailing) {
                // Delete background
                ZStack(alignment: .trailing) {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(Color.red)
                    
                    Image(systemName: "trash")
                        .foregroundColor(.white)
                        .font(.title2)
                        .padding(.trailing, 24)
                }
                .padding(.horizontal)
                .onTapGesture {
                    delete()
                }
                
                // Foreground cell
                TransactionCell(transaction: transaction, profitLoss: profitLoss)
                    .padding(.horizontal)
                    .offset(x: offset)
                    .gesture(
                        DragGesture()
                            .onChanged { gesture in
                                if gesture.translation.width < 0 {
                                    offset = gesture.translation.width
                                }
                            }
                            .onEnded { gesture in
                                if gesture.translation.width < -100 {
                                    delete()
                                } else if offset < -80 {
                                    withAnimation(.spring()) {
                                        offset = -80
                                    }
                                } else {
                                    withAnimation(.spring()) {
                                        offset = 0
                                    }
                                }
                            }
                    )
            }
        }
    }
    
    private func delete() {
        withAnimation(.easeOut(duration: 0.2)) {
            offset = -UIScreen.main.bounds.width
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation {
                isDeleted = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                onDelete()
            }
        }
    }
}
