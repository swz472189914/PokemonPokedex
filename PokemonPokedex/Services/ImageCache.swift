import UIKit

final class ImageCache {
    static let shared = ImageCache()

    private let memory = NSCache<NSString, UIImage>()

    private static let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.urlCache = URLCache(
            memoryCapacity: 30_000_000,
            diskCapacity: 300_000_000,
            diskPath: "pokemon_images"
        )
        config.requestCachePolicy = .returnCacheDataElseLoad
        return URLSession(configuration: config)
    }()

    private init() {
        memory.countLimit = 300
        memory.totalCostLimit = 80_000_000
    }

    func image(for url: URL) async -> UIImage? {
        let key = url.absoluteString as NSString
        if let cached = memory.object(forKey: key) {
            return cached
        }
        guard let (data, _) = try? await Self.session.data(from: url),
              let img = UIImage(data: data) else { return nil }
        memory.setObject(img, forKey: key, cost: data.count)
        return img
    }
}

extension UIImage {
    /// Crops transparent edges so the visible content fills the bounds.
    func trimmingTransparentEdges(padding: Int = 6) -> UIImage {
        guard let cgImage = cgImage else { return self }
        let w = cgImage.width, h = cgImage.height
        var pixels = [UInt8](repeating: 0, count: w * h * 4)
        guard let ctx = CGContext(
            data: &pixels, width: w, height: h,
            bitsPerComponent: 8, bytesPerRow: w * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return self }
        ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: w, height: h))

        var top = h, bottom = 0, left = w, right = 0
        for y in 0..<h {
            for x in 0..<w {
                if pixels[(y * w + x) * 4 + 3] > 8 {
                    if y < top    { top    = y }
                    if y > bottom { bottom = y }
                    if x < left   { left   = x }
                    if x > right  { right  = x }
                }
            }
        }
        guard top <= bottom, left <= right else { return self }
        let rect = CGRect(
            x: max(0, left - padding),
            y: max(0, top  - padding),
            width:  min(w, right  - left + 1 + padding * 2),
            height: min(h, bottom - top  + 1 + padding * 2)
        )
        guard let cropped = cgImage.cropping(to: rect) else { return self }
        return UIImage(cgImage: cropped, scale: scale, orientation: imageOrientation)
    }
}
