import SwiftUI
import UIKit
import CoreImage.CIFilterBuiltins

struct QRGeneratorView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var text = "https://t.me/voodynn"

    private let context = CIContext()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if let image = generateQR(from: text) {
                    Image(uiImage: image)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 220, height: 220)
                        .padding(16)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                }

                TextField("Текст или ссылка", text: $text, axis: .vertical)
                    .textFieldStyle(.roundedBorder)

                if let image = generateQR(from: text) {
                    Button {
                        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
                    } label: {
                        Label("Сохранить в Photos", systemImage: "square.and.arrow.down")
                            .frame(maxWidth: .infinity)
                            .padding(14)
                            .liquidGlass(cornerRadius: 16)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("QR Generator")
    }

    private func generateQR(from string: String) -> UIImage? {
        guard !string.isEmpty else { return nil }
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        filter.correctionLevel = "M"
        guard let outputImage = filter.outputImage else { return nil }
        let transform = CGAffineTransform(scaleX: 10, y: 10)
        let scaled = outputImage.transformed(by: transform)
        guard let cgImage = context.createCGImage(scaled, from: scaled.extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }
}
