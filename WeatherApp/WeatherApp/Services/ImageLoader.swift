import UIKit

final class ImageLoader {

    static let shared = ImageLoader()

    private let cache = NSCache<NSURL, UIImage>()

    private init() {}

    /// Loads image from URL with in-memory caching. Returns the URL so caller can verify cell hasn't been reused.
    func loadImage(from url: URL, completion: @escaping (URL, UIImage?) -> Void) {
        if let cached = cache.object(forKey: url as NSURL) {
            completion(url, cached)
            return
        }

        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data = data, let image = UIImage(data: data) else {
                DispatchQueue.main.async { completion(url, nil) }
                return
            }
            self?.cache.setObject(image, forKey: url as NSURL)
            DispatchQueue.main.async { completion(url, image) }
        }.resume()
    }
}
