import SwiftUI
import PhotosUI
import UIKit

private struct IconSizeSpec: Identifiable {
    let id = UUID()
    let label: String
    let points: CGFloat
}

struct IconStudioView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @StateObject private var recentFiles = RecentFilesStore()

    @State private var selectedItem: PhotosPickerItem?
    @State private var sourceImage: UIImage?
    @State private var exportMessage: String?

    private let sizeSpecs: [IconSizeSpec] = [
        IconSizeSpec(label: "Notification", points: 29),
        IconSizeSpec(label: "Settings", points: 29),
        IconSizeSpec(label: "Spotlight", points: 40),
        IconSizeSpec(label: "App (2x)", points: 120),
        IconSizeSpec(label: "App (3x)", points: 180)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("iOS не позволяет сторонним приложениям менять иконку на главном экране напрямую. Icon Studio готовит набор изображений нужных размеров, которые вы сможете использовать как App Icon при сборке приложения.")
                    .font(AppFont.caption())
                    .foregroundColor(settingsStore.theme.secondaryText)

                if let sourceImage {
                    Image(uiImage: sourceImage)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                } else {
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .fill(settingsStore.theme.surface)
                        .frame(width: 120, height: 120)
                }

                PhotosPicker(selection: $selectedItem, matching: .images) {
                    Label("Импортировать изображение", systemImage: "photo.on.rectangle")
                        .frame(maxWidth: .infinity)
                        .padding(14)
                        .liquidGlass(cornerRadius: 16)
                }
                .buttonStyle(.plain)

                if sourceImage != nil {
                    previewGrid
                    exportButton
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
        .navigationTitle("Icon Studio")
        .onChange(of: selectedItem) { _, newValue in
            Task {
                if let newValue, let data = try? await newValue.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                    sourceImage = image
                }
            }
        }
    }

    private var previewGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
            ForEach(sizeSpecs) { spec in
                VStack(spacing: 6) {
                    if let sourceImage {
                        Image(uiImage: sourceImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: spec.points, height: spec.points)
                            .clipShape(RoundedRectangle(cornerRadius: spec.points * 0.22, style: .continuous))
                    }
                    Text(spec.label)
                        .font(AppFont.caption())
                        .foregroundColor(settingsStore.theme.secondaryText)
                }
            }
        }
    }

    private var exportButton: some View {
        Button {
            exportIconSet()
        } label: {
            Label("Экспортировать набор в Photos", systemImage: "square.and.arrow.up")
                .frame(maxWidth: .infinity)
                .padding(14)
                .liquidGlass(cornerRadius: 16)
        }
        .buttonStyle(.plain)
    }

    private func exportIconSet() {
        guard let sourceImage else { return }
        for spec in sizeSpecs {
            let renderer = UIGraphicsImageRenderer(size: CGSize(width: spec.points, height: spec.points))
            let resized = renderer.image { _ in
                sourceImage.draw(in: CGRect(origin: .zero, size: CGSize(width: spec.points, height: spec.points)))
            }
            UIImageWriteToSavedPhotosAlbum(resized, nil, nil, nil)
        }
        let identifier = UUID().uuidString.prefix(8)
        recentFiles.registerIcon(String(identifier))
        exportMessage = "Набор из \(sizeSpecs.count) изображений сохранён в Photos."
    }
}
