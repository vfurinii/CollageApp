import SwiftUI

struct ExportView: View {
    var images: [CollageImage]

    var body: some View {
        GeometryReader { geo in
            let columns = max(1, Int(sqrt(Double(images.count)).rounded(.up)))
            let rows = max(1, Int(ceil(Double(images.count) / Double(columns))))
            let tileWidth = geo.size.width / CGFloat(columns)
            let tileHeight = geo.size.height / CGFloat(rows)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: columns), spacing: 0) {
                ForEach(images) { item in
                    Image(nsImage: item.image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: tileWidth, height: tileHeight)
                        .clipped()
                }
            }
        }
    }
}
