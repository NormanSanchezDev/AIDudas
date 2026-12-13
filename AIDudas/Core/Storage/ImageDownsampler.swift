import Foundation
import ImageIO

/// Shrinks attached pictures so they cost fewer tokens and less memory.
public nonisolated enum ImageDownsampler {
    public static let maximumPixelSize = 1024

    /// Decodes `data` with its longest side limited to ``maximumPixelSize``.
    public static func cgImage(from data: Data) -> CGImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maximumPixelSize
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }
}
