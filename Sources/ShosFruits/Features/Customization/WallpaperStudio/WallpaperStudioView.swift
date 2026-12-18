import SwiftUI
import PhotosUI
import UIKit

struct WallpaperStudioView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @StateObject private var recentFiles = RecentFilesStore()

    @State private var selectedItem: PhotosPickerItem?
    @State private var sourceImage: UIImage?
    @State private var adjustments = WallpaperAdjustments()
    @State private var exportMessage: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                preview

                PhotosPicker(selection: $selectedItem, matching: .images) {
                    Label("Импортировать изображение", systemImage: "photo.on.rectangle")
                        .frame(maxWidth: .infinity)
                        .padding(14)
                        .liquidGlass(cornerRadius: 16)
                }
                .buttonStyle(.plain)

                if sourceImage != nil {
                    adjustmentControls
                    exportButtons
                }

                if let exportMessage {
                    Text(exportMessage)
                        .font(AppFont.caption())
                        .foregroundColor(settingsStore.theme.secondaryText)
                }
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("Wallpaper Studio")
        .onChange(of: selectedItem) { _, newValue in
            Task {
                if let newValue, let data = try? await newValue.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                    sourceImage = image
                }
            }
        }
    }

    private var preview: some View {
        Group {
            if let processed = processedImage {
                Image(uiImage: processed)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            } else {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(settingsStore.theme.surface)
                    .frame(height: 280)
                    .overlay(
                        Text("Выберите изображение для предпросмотра")
                            .font(AppFont.caption())
                            .foregroundColor(settingsStore.theme.secondaryText)
                    )
            }
        }
    }

    private var adjustmentControls: some View {
        VStack(spacing: 14) {
            sliderRow(title: "Яркость", value: $adjustments.brightness, range: -0.5...0.5)
            sliderRow(title: "Контраст", value: $adjustments.contrast, range: 0.5...1.5)
            sliderRow(title: "Насыщенность", value: $adjustments.saturation, range: 0...2)
            sliderRow(title: "Размытие", value: $adjustments.blurRadius, range: 0...30)
            Toggle("Чёрно-белый фильтр", isOn: $adjustments.isMonochrome)
                .foregroundColor(settingsStore.theme.primaryText)
        }
        .padding(16)
        .liquidGlass(cornerRadius: settingsStore.cornerRadius)
    }

    private func sliderRow(title: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(AppFont.caption())
                .foregroundColor(settingsStore.theme.secondaryText)
            Slider(value: value, in: range)
        }
    }

    private var exportButtons: some View {
        HStack(spacing: 12) {
            Button {
                exportForLockScreen()
            } label: {
                Label("Lock Screen", systemImage: "lock.fill")
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .liquidGlass(cornerRadius: 14)
            }
            .buttonStyle(.plain)

            Button {
                exportForHomeScreen()
            } label: {
                Label("Home Screen", systemImage: "house.fill")
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .liquidGlass(cornerRadius: 14)
            }
            .buttonStyle(.plain)
        }
    }

    private var processedImage: UIImage? {
        guard let sourceImage else { return nil }
        return ImageFilterEngine.apply(adjustments, to: sourceImage) ?? sourceImage
    }

    private func exportForLockScreen() {
        saveProcessedImage(targetSize: UIScreen.main.bounds.size, label: "lock")
    }

    private func exportForHomeScreen() {
        saveProcessedImage(targetSize: UIScreen.main.bounds.size, label: "home")
    }

    private func saveProcessedImage(targetSize: CGSize, label: String) {
        guard let processed = processedImage,
              let cropped = ImageFilterEngine.cropped(processed, to: targetSize) else {
            exportMessage = "Не удалось подготовить изображение"
            return
        }
        UIImageWriteToSavedPhotosAlbum(cropped, nil, nil, nil)
        let identifier = "\(label)-\(UUID().uuidString.prefix(8))"
        recentFiles.registerWallpaper(identifier)
        exportMessage = "Сохранено в Photos. iOS не позволяет сторонним приложениям устанавливать системные обои автоматически — откройте изображение в Photos и выберите «Сделать обоями»."
    }
}
