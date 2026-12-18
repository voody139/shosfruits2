import SwiftUI
import VisionKit

struct QRScannerView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var scannedValue: String?

    var body: some View {
        VStack(spacing: 20) {
            if DataScannerViewController.isSupported && DataScannerViewController.isAvailable {
                DataScannerRepresentable(scannedValue: $scannedValue)
                    .frame(height: 360)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            } else {
                Text("Сканер недоступен на этом устройстве или в симуляторе.")
                    .font(AppFont.caption())
                    .foregroundColor(settingsStore.theme.secondaryText)
            }

            if let scannedValue {
                Text(scannedValue)
                    .font(AppFont.monospacedBody())
                    .textSelection(.enabled)
                    .padding(14)
                    .liquidGlass(cornerRadius: 16)
            }
        }
        .padding(20)
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("QR Scanner")
    }
}

private struct DataScannerRepresentable: UIViewControllerRepresentable {
    @Binding var scannedValue: String?

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let controller = DataScannerViewController(
            recognizedDataTypes: [.barcode(symbologies: [.qr])],
            qualityLevel: .balanced,
            isHighFrameRateTrackingEnabled: false,
            isPinchToZoomEnabled: true,
            isGuidanceEnabled: true,
            isHighlightingEnabled: true
        )
        controller.delegate = context.coordinator
        try? controller.startScanning()
        return controller
    }

    func updateUIViewController(_ uiViewController: DataScannerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(scannedValue: $scannedValue)
    }

    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        @Binding var scannedValue: String?

        init(scannedValue: Binding<String?>) {
            _scannedValue = scannedValue
        }

        func dataScanner(_ dataScanner: DataScannerViewController, didAdd addedItems: [RecognizedItem], allItems: [RecognizedItem]) {
            for item in addedItems {
                if case .barcode(let barcode) = item {
                    scannedValue = barcode.payloadStringValue
                }
            }
        }
    }
}
