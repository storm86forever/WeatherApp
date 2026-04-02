import UIKit

final class WeatherIconView: UIView {

    private var imageTask: Task<Void, Never>?
    private var imageLoader: ImageLoaderProtocol = ImageLoader.shared

    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    init(size: CGFloat) {
        super.init(frame: .zero)
        addSubview(imageView)
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: size),
            heightAnchor.constraint(equalToConstant: size),
            imageView.topAnchor.constraint(equalTo: topAnchor),
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(url: URL?, imageLoader: ImageLoaderProtocol = ImageLoader.shared) {
        cancelLoad()
        self.imageLoader = imageLoader
        guard let url else { return }
        imageTask = Task {
            let image = await imageLoader.loadImage(from: url)
            guard !Task.isCancelled else { return }
            imageView.image = image
        }
    }

    func cancelLoad() {
        imageTask?.cancel()
        imageTask = nil
        imageView.image = nil
    }
}
