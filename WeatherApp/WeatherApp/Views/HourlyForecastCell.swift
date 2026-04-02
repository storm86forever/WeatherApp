import UIKit

final class HourlyForecastCell: UICollectionViewCell {

    static let reuseID = "HourlyForecastCell"

    private var currentIconURL: URL?

    private let hourLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()

    private let iconImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iv.widthAnchor.constraint(equalToConstant: 32),
            iv.heightAnchor.constraint(equalToConstant: 32)
        ])
        return iv
    }()

    private let tempLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        iconImageView.image = nil
        currentIconURL = nil
    }

    private func setupUI() {
        let stack = UIStackView(arrangedSubviews: [hourLabel, iconImageView, tempLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    func configure(hour: HourWeather, isNow: Bool) {
        hourLabel.text = isNow ? "Сейчас" : hour.hourString
        tempLabel.text = "\(Int(hour.tempC))°"
        loadIcon(from: hour.condition.iconURL)
    }

    private func loadIcon(from url: URL?) {
        guard let url = url else { return }
        currentIconURL = url
        ImageLoader.shared.loadImage(from: url) { [weak self] loadedURL, image in
            guard self?.currentIconURL == loadedURL else { return }
            self?.iconImageView.image = image
        }
    }
}
