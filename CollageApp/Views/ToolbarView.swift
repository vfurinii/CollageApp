import Photos
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

struct ToolbarView: View {
    @Binding var images: [CollageImage]
    @Binding var zoom: CGFloat
    @Binding var spacing: CGFloat

    @State private var selectedPhotoItems: [PhotosPickerItem] = []

    var body: some View {
        HStack {
            Button("Adicionar Fotos") {
                openImages()
            }

            PhotosPicker(
                selection: $selectedPhotoItems,
                maxSelectionCount: nil,
                matching: .images,
                photoLibrary: .shared()
            ) {
                Text("Importar do Photos")
            }

            Button("Importar Favoritas") {
                Task {
                    await importFavoritePhotos()
                }
            }

            Button("Importar Recentes") {
                Task {
                    await importRecentPhotos(limit: 50)
                }
            }

            Button("Exportar Mac") {
                export(size: NSSize(width: 5120, height: 2880))
            }

            Button("Exportar iPhone") {
                export(size: NSSize(width: 1290, height: 2796))
            }

            Button("Exportar Watch") {
                export(size: NSSize(width: 396, height: 484))
            }

            Button("Redimensionar Sem Espaços") {
                resizeWithoutEmptySpaces()
            }

            Button("Criar Wallpaper") {
                exportWallpaper()
            }
        }
        .padding()
        .onChange(of: selectedPhotoItems) { _, newItems in
            Task {
                await importSelectedPhotos(items: newItems)
                selectedPhotoItems = []
            }
        }
    }

    func openImages() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.allowedContentTypes = [.image]

        if panel.runModal() == .OK {
            images.append(contentsOf: panel.urls.compactMap {
                NSImage(contentsOf: $0)
            }.map { CollageImage(image: $0) })
        }
    }

    func export(size: NSSize) {
        let view = ExportView(images: images)
            .frame(width: size.width, height: size.height)

        let renderer = ImageRenderer(content: view)

        if let img = renderer.nsImage {
            let panel = NSSavePanel()
            panel.nameFieldStringValue = "collage.png"

            if panel.runModal() == .OK, let url = panel.url {
                if let tiff = img.tiffRepresentation,
                   let rep = NSBitmapImageRep(data: tiff),
                   let png = rep.representation(using: .png, properties: [:]) {
                    try? png.write(to: url)
                }
            }
        }
    }

    func resizeWithoutEmptySpaces() {
        spacing = 0
        zoom = 1.15
    }

    func exportWallpaper() {
        let screenSize = NSScreen.main?.frame.size ?? NSSize(width: 2560, height: 1440)
        export(size: screenSize)
    }

    @MainActor
    private func importSelectedPhotos(items: [PhotosPickerItem]) async {
        var imported: [CollageImage] = []

        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = NSImage(data: data) {
                imported.append(CollageImage(image: image))
            }
        }

        images.append(contentsOf: imported)
    }

    @MainActor
    private func importFavoritePhotos() async {
        let fetchOptions = PHFetchOptions()
        fetchOptions.predicate = NSPredicate(format: "mediaType == %d AND favorite == YES", PHAssetMediaType.image.rawValue)
        fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]

        await importAssets(with: fetchOptions, limit: nil)
    }

    @MainActor
    private func importRecentPhotos(limit: Int) async {
        let fetchOptions = PHFetchOptions()
        fetchOptions.predicate = NSPredicate(format: "mediaType == %d", PHAssetMediaType.image.rawValue)
        fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]

        await importAssets(with: fetchOptions, limit: limit)
    }

    @MainActor
    private func importAssets(with options: PHFetchOptions, limit: Int?) async {
        let status = await requestPhotosAuthorization()
        guard status == .authorized || status == .limited else { return }

        let fetchedAssets = PHAsset.fetchAssets(with: options)
        var assets: [PHAsset] = []

        fetchedAssets.enumerateObjects { asset, index, stop in
            assets.append(asset)
            if let limit, index + 1 >= limit {
                stop.pointee = true
            }
        }

        var imported: [CollageImage] = []

        await withTaskGroup(of: NSImage?.self) { group in
            for asset in assets {
                group.addTask {
                    await loadNSImage(for: asset)
                }
            }

            for await image in group {
                if let image {
                    imported.append(CollageImage(image: image))
                }
            }
        }

        images.append(contentsOf: imported)
    }

    private func requestPhotosAuthorization() async -> PHAuthorizationStatus {
        await withCheckedContinuation { continuation in
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { status in
                continuation.resume(returning: status)
            }
        }
    }

    private func loadNSImage(for asset: PHAsset) async -> NSImage? {
        await withCheckedContinuation { continuation in
            let options = PHImageRequestOptions()
            options.isSynchronous = false
            options.deliveryMode = .highQualityFormat
            options.resizeMode = .none
            options.isNetworkAccessAllowed = true

            PHImageManager.default().requestImageDataAndOrientation(for: asset, options: options) { data, _, _, _ in
                guard let data else {
                    continuation.resume(returning: nil)
                    return
                }

                continuation.resume(returning: NSImage(data: data))
            }
        }
    }
}
