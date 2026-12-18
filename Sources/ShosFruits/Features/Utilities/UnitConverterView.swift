import SwiftUI

private enum UnitCategory: String, CaseIterable, Identifiable {
    case length
    case weight
    case temperature

    var id: String { rawValue }
}

struct UnitConverterView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var category: UnitCategory = .length
    @State private var inputValue: String = "1"
    @State private var fromUnit = "m"
    @State private var toUnit = "km"

    private var lengthUnits: [String] { ["mm", "cm", "m", "km", "in", "ft", "mi"] }
    private var weightUnits: [String] { ["mg", "g", "kg", "lb", "oz"] }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Picker("Категория", selection: $category) {
                    Text("Длина").tag(UnitCategory.length)
                    Text("Вес").tag(UnitCategory.weight)
                    Text("Температура").tag(UnitCategory.temperature)
                }
                .pickerStyle(.segmented)
                .onChange(of: category) { _, _ in resetUnits() }

                TextField("Значение", text: $inputValue)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)

                if category != .temperature {
                    HStack {
                        unitPicker("Из", selection: $fromUnit)
                        Image(systemName: "arrow.right")
                        unitPicker("В", selection: $toUnit)
                    }
                } else {
                    HStack {
                        unitPicker("Из", selection: $fromUnit, options: ["C", "F", "K"])
                        Image(systemName: "arrow.right")
                        unitPicker("В", selection: $toUnit, options: ["C", "F", "K"])
                    }
                }

                Text(resultText)
                    .font(AppFont.headline())
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .liquidGlass(cornerRadius: 16)
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("Unit Converter")
        .onAppear { resetUnits() }
    }

    private func unitPicker(_ title: String, selection: Binding<String>, options: [String]? = nil) -> some View {
        let values = options ?? (category == .length ? lengthUnits : weightUnits)
        return Picker(title, selection: selection) {
            ForEach(values, id: \.self) { Text($0).tag($0) }
        }
    }

    private func resetUnits() {
        switch category {
        case .length: fromUnit = "m"; toUnit = "km"
        case .weight: fromUnit = "kg"; toUnit = "lb"
        case .temperature: fromUnit = "C"; toUnit = "F"
        }
    }

    private var resultText: String {
        guard let value = Double(inputValue) else { return "Введите число" }
        switch category {
        case .length:
            return formatted(convertLength(value, from: fromUnit, to: toUnit))
        case .weight:
            return formatted(convertWeight(value, from: fromUnit, to: toUnit))
        case .temperature:
            return formatted(convertTemperature(value, from: fromUnit, to: toUnit))
        }
    }

    private func formatted(_ value: Double) -> String {
        String(format: "%.4f", value)
    }

    private func convertLength(_ value: Double, from: String, to: String) -> Double {
        let toMeters: [String: Double] = ["mm": 0.001, "cm": 0.01, "m": 1, "km": 1000, "in": 0.0254, "ft": 0.3048, "mi": 1609.344]
        let meters = value * (toMeters[from] ?? 1)
        return meters / (toMeters[to] ?? 1)
    }

    private func convertWeight(_ value: Double, from: String, to: String) -> Double {
        let toGrams: [String: Double] = ["mg": 0.001, "g": 1, "kg": 1000, "lb": 453.59237, "oz": 28.349523]
        let grams = value * (toGrams[from] ?? 1)
        return grams / (toGrams[to] ?? 1)
    }

    private func convertTemperature(_ value: Double, from: String, to: String) -> Double {
        let celsius: Double
        switch from {
        case "C": celsius = value
        case "F": celsius = (value - 32) * 5 / 9
        case "K": celsius = value - 273.15
        default: celsius = value
        }
        switch to {
        case "C": return celsius
        case "F": return celsius * 9 / 5 + 32
        case "K": return celsius + 273.15
        default: return celsius
        }
    }
}
