import SwiftUI
import Combine

// MARK: - Models
enum CalculationMode: String, CaseIterable {
    case forward = "Sale to OTD"
    case reverse = "OTD to Sale"
}

struct TaxRates {
    static let data: [String: Double] = [
        "AL": 0.040, "AK": 0.000, "AZ": 0.056, "AR": 0.065, "CA": 0.0725,
        "CO": 0.029, "CT": 0.0635, "DE": 0.000, "FL": 0.060, "GA": 0.040,
        "HI": 0.040, "ID": 0.060, "IL": 0.0625, "IN": 0.070, "IA": 0.060,
        "KS": 0.065, "KY": 0.060, "LA": 0.0445, "ME": 0.055, "MD": 0.060,
        "MA": 0.0625, "MI": 0.060, "MN": 0.06875, "MS": 0.070, "MO": 0.04225,
        "MT": 0.000, "NE": 0.055, "NV": 0.0685, "NH": 0.000, "NJ": 0.06625,
        "NM": 0.05125, "NY": 0.040, "NC": 0.0475, "ND": 0.050, "OH": 0.0575,
        "OK": 0.045, "OR": 0.000, "PA": 0.060, "RI": 0.070, "SC": 0.060,
        "SD": 0.045, "TN": 0.070, "TX": 0.0625, "UT": 0.0485, "VT": 0.060,
        "VA": 0.043, "WA": 0.065, "WV": 0.060, "WI": 0.050, "WY": 0.040
    ]
}

// MARK: - View Model
class PriceViewModel: ObservableObject {
    
    @Published var mode: CalculationMode = .forward
    @Published var inputValue: String = ""
    @Published var selectedState: String = "CA"
    @Published var docFee: String = "150"
    @Published var regFee: String = "100"
    
    var salePrice: Double {
        let val = Double(inputValue) ?? 0
        let df = Double(docFee) ?? 0
        let rf = Double(regFee) ?? 0
        let rate = TaxRates.data[selectedState] ?? 0
        
        if mode == .forward {
            return val
        } else {
            // Reverse: SalePrice = (OTD - Fees) / (1 + TaxRate)
            return (val - df - rf) / (1 + rate)
        }
    }
    
    var salesTax: Double {
        let rate = TaxRates.data[selectedState] ?? 0
        return salePrice * rate
    }
    
    var totalFees: Double {
        let df = Double(docFee) ?? 0
        let rf = Double(regFee) ?? 0
        return df + rf
    }
    
    var finalResult: Double {
        if mode == .forward {
            return salePrice + salesTax + totalFees
        } else {
            return salePrice
        }
    }
}

// MARK: - Views
struct ContentView: View {
    @StateObject private var vm = PriceViewModel()
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    Picker("Mode", selection: $vm.mode) {
                        ForEach(CalculationMode.allCases, id: \.self) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.vertical, 8)
                    
                    HStack {
                        Text(vm.mode == .forward ? "Sale Price" : "OTD Price")
                            .font(.headline)
                        Spacer()
                        TextField("0.00", text: $vm.inputValue)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
                
                Section(header: Text("Taxes & Fees")) {
                    Picker("State Tax Rate", selection: $vm.selectedState) {
                        ForEach(TaxRates.data.keys.sorted(), id: \.self) { key in
                            Text("\(key) (\(String(format: "%.2f", (TaxRates.data[key] ?? 0) * 100))%)").tag(key)
                        }
                    }
                    
                    HStack {
                        Text("Doc Fee")
                        Spacer()
                        TextField("0.00", text: $vm.docFee)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Title/Reg Fee")
                        Spacer()
                        TextField("0.00", text: $vm.regFee)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
                
                Section(header: Text("Breakdown")) {
                    ResultRow(label: "Vehicle Sale Price", value: vm.salePrice)
                    ResultRow(label: "Sales Tax", value: vm.salesTax)
                    ResultRow(label: "Fixed Fees", value: vm.totalFees)
                    
                    HStack {
                        Text(vm.mode == .forward ? "Calculated OTD" : "Calculated Sale")
                            .font(.headline)
                            .foregroundColor(.blue)
                        Spacer()
                        Text(vm.finalResult, format: .currency(code: "USD"))
                            .font(.title2)
                            .bold()
                            .foregroundColor(.blue)
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("Car Buying Calculator")
        }
    }
}

struct ResultRow: View {
    let label: String
    let value: Double
    
    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value, format: .currency(code: "USD"))
                .font(.body)
                .fontWeight(.medium)
        }
    }
}

@main
struct PriceProApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
