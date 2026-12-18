import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins

struct WallpaperAdjustments {
    var brightness: Double = 0
    var contrast: Double = 1
    var saturation: Double = 1
    var blurRadius: Double = 0
    var isMonochrome: Bool = false
}

enum ImageFilterEngine {
    private static let context = CIContext()

    static func apply(_ adjustments: WallpaperAdjustments, to image: UIImage) -> UIImage? {
        guard let ciImage = CIImage(image: image) else { return nil }

        var output = ciImage

        let colorControls = CIFilter.colorControls()
        colorControls.inputImage = output
        colorControls.brightness = Float(adjustments.brightness)
        colorControls.contrast = Float(adjustments.contrast)
        colorControls.saturation = Float(adjustments.isMonochrome ? 0 : adjustments.saturation)
        if let result = colorControls.outputImage {
            output = result
        }

        if adjustments.blurRadius > 0 {
            let blur = CIFilter.gaussianBlur()
            blur.inputImage = output
            blur.radius = Float(adjustments.blurRadius)
            if let result = blur.outputImage {
                output = result.cropped(to: ciImage.extent)
            }
        }

        guard let cgImage = context.createCGImage(output, from: ciImage.extent) else {
            return nil
        }
        return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }

    static func cropped(_ image: UIImage, to targetSize: CGSize) -> UIImage? {
        let aspectRatio = targetSize.width / targetSize.height
        let imageSize = image.size
        var cropRect = CGRect(origin: .zero, size: imageSize)

        if imageSize.width / imageSize.height > aspectRatio {
            let newWidth = imageSize.height * aspectRatio
            cropRect.origin.x = (imageSize.width - newWidth) / 2
            cropRect.size.width = newWidth
        } else {
            let newHeight = imageSize.width / aspectRatio
            cropRect.origin.y = (imageSize.height - newHeight) / 2
            cropRect.size.height = newHeight
        }

        guard let cgImage = image.cgImage?.cropping(to: cropRect) else { return nil }
        return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }
}
