import UIKit

actor ImageLoader: ImageLoaderProtocol {

    static let shared = ImageLoader()

    private let maxCacheSize = 50
    private var cache: [URL: UIImage] = [:]
    private var cacheOrder: [URL] = []
    private var inFlight: [URL: Task<UIImage?, Never>] = [:]

    func loadImage(from url: URL) async -> UIImage? {
        if let cached = cache[url] {
            return cached
        }

        if let existing = inFlight[url] {
            return await existing.value
        }

        let task = Task<UIImage?, Never> {
            guard let (data, _) = try? await URLSession.shared.data(from: url),
                  let image = UIImage(data: data) else {
                return nil
            }
            return image
        }

        inFlight[url] = task
        let image = await task.value
        inFlight[url] = nil

        if let image {
            insertIntoCache(url: url, image: image)
        }

        return image
    }

    private func insertIntoCache(url: URL, image: UIImage) {
        if cache[url] != nil {
            return
        }
        if cacheOrder.count >= maxCacheSize {
            let oldest = cacheOrder.removeFirst()
            cache[oldest] = nil
        }
        cache[url] = image
        cacheOrder.append(url)
    }
}
