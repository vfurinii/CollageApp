import SwiftUI
import UniformTypeIdentifiers

struct GridView: View {
    @Binding var images: [CollageImage]
    @Binding var selected: Set<UUID>
    @Binding var zoom: CGFloat
    @Binding var spacing: CGFloat

    @State private var draggedItem: CollageImage?

    private var tileSize: CGFloat {
        max(90, min(260, 150 * zoom))
    }

    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: tileSize), spacing: spacing)]
    }

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: spacing) {
                ForEach(images) { item in
                    ZStack(alignment: .topTrailing) {
                        Image(nsImage: item.image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: tileSize, height: tileSize)
                            .clipped()
                            .overlay(
                                selected.contains(item.id)
                                ? Color.blue.opacity(0.3)
                                : Color.clear
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.white, lineWidth: 2)
                            )
                            .onTapGesture {
                                toggleSelection(item)
                            }
                            .onDrag {
                                draggedItem = item
                                return NSItemProvider(object: NSString(string: item.id.uuidString))
                            } preview: {
                                Image(nsImage: item.image)
                                    .resizable()
                                    .frame(width: 100, height: 100)
                            }
                            .onDrop(of: [.text], delegate: DropDelegateImpl(
                                item: item,
                                items: $images,
                                dragged: $draggedItem
                            ))

                        Button("❌") {
                            images.removeAll { $0.id == item.id }
                        }
                        .buttonStyle(.borderless)
                        .padding(6)
                    }
                }
            }
            .padding(spacing)
        }
        .gesture(MagnificationGesture().onChanged { zoom = $0 })
    }

    private func toggleSelection(_ item: CollageImage) {
        if selected.contains(item.id) {
            selected.remove(item.id)
        } else {
            selected.insert(item.id)
        }
    }
}
