import SwiftUI

struct DateCalculatorView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var startDate = Date()
    @State private var endDate = Date()
    @State private var daysToAdd = 7
    @State private var baseDate = Date()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Разница между датами").font(AppFont.headline())
                    DatePicker("От", selection: $startDate, displayedComponents: .date)
                    DatePicker("До", selection: $endDate, displayedComponents: .date)
                    Text(differenceText)
                        .font(AppFont.body())
                        .foregroundColor(settingsStore.theme.secondaryText)
                }
                .padding(16)
                .liquidGlass(cornerRadius: settingsStore.cornerRadius)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Добавить дни к дате").font(AppFont.headline())
                    DatePicker("База", selection: $baseDate, displayedComponents: .date)
                    Stepper("Дней: \(daysToAdd)", value: $daysToAdd, in: -365...365)
                    Text(resultDateText)
                        .font(AppFont.body())
                        .foregroundColor(settingsStore.theme.secondaryText)
                }
                .padding(16)
                .liquidGlass(cornerRadius: settingsStore.cornerRadius)
            }
            .padding(20)
        }
        .foregroundColor(settingsStore.theme.primaryText)
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("Date Calculator")
    }

    private var differenceText: String {
        let components = Calendar.current.dateComponents([.day], from: startDate, to: endDate)
        return "\(components.day ?? 0) дней"
    }

    private var resultDateText: String {
        guard let result = Calendar.current.date(byAdding: .day, value: daysToAdd, to: baseDate) else {
            return "—"
        }
        return result.formatted(date: .long, time: .omitted)
    }
}
