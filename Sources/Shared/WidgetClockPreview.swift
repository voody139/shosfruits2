import SwiftUI

struct WidgetClockPreview: View {
    let config: WidgetStyleConfig

    var body: some View {
        VStack(spacing: 6) {
            Text(timeString)
                .font(.system(size: 30, weight: .semibold, design: .rounded))
            if config.showDate {
                Text(dateString)
                    .font(.system(size: 13, weight: .medium))
                    .opacity(0.7)
            }
        }
        .foregroundColor(config.theme.primaryText)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(config.theme.background)
    }

    private var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = config.use24HourFormat ? "HH:mm" : "h:mm a"
        return formatter.string(from: Date())
    }

    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, d MMM"
        return formatter.string(from: Date())
    }
}
