import AppKit
import CoreImage
import CoreImage.CIFilterBuiltins

func applySepia(_ image: NSImage) -> NSImage? {
    guard let data = image.tiffRepresentation,
          let ci = CIImage(data: data) else { return nil }

    let filter = CIFilter.sepiaTone()
    filter.inputImage = ci
    filter.intensity = 0.8

    let context = CIContext()

    if let output = filter.outputImage,
       let cg = context.createCGImage(output, from: output.extent) {
        return NSImage(cgImage: cg, size: .zero)
    }

    return nil
}
