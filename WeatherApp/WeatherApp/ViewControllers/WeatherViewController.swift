import UIKit

final class WeatherViewController: UIViewController {

    // MARK: - Types

    private enum Section: Int, CaseIterable, Hashable {
        case current, hourly, daily
    }

    private enum Item: Hashable {
        case current(id: String)
        case hourly(time: String)
        case daily(date: String)
    }

    // MARK: - Properties

    private let viewModel: WeatherViewModel

    init(viewModel: WeatherViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    private var weatherData: WeatherData?

    // MARK: - UI

    private let gradientView = GradientView()
    private var collectionView: UICollectionView!
    private let refreshControl = UIRefreshControl()
    private var diffableDataSource: UICollectionViewDiffableDataSource<Section, Item>!

    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        return indicator
    }()

    private let errorLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true
        return label
    }()

    private lazy var retryButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Повторить"
        config.baseBackgroundColor = UIColor.white.withAlphaComponent(0.2)
        config.baseForegroundColor = .white
        config.cornerStyle = .medium
        let button = UIButton(configuration: config, primaryAction: UIAction { [weak self] _ in
            self?.viewModel.retryLoadWeather()
        })
        button.isHidden = true
        return button
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        configureCollectionView()
        configureDataSource()
        setupUI()
        bindViewModel()
        viewModel.loadWeather()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    // MARK: - Collection View Setup

    private func configureCollectionView() {
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: createLayout())
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        refreshControl.tintColor = .white
        refreshControl.addAction(UIAction { [weak self] _ in
            self?.viewModel.loadWeather()
        }, for: .valueChanged)
        collectionView.refreshControl = refreshControl
    }

    private func configureDataSource() {
        // Create registrations upfront, before the data source cell provider references them
        let currentReg = UICollectionView.CellRegistration<CurrentWeatherCell, WeatherData> { cell, _, data in
            cell.configure(location: data.location, current: data.current, localizedCityName: data.localizedCityName)
        }

        let hourlyReg = UICollectionView.CellRegistration<HourlyForecastCell, (hour: HourWeather, isNow: Bool)> { cell, _, item in
            cell.configure(hour: item.hour, isNow: item.isNow)
        }

        let dailyReg = UICollectionView.CellRegistration<DailyForecastCell, (day: ForecastDay, isToday: Bool)> { cell, _, item in
            cell.configure(forecastDay: item.day, isToday: item.isToday)
        }

        let headerReg = UICollectionView.SupplementaryRegistration<SectionHeaderView>(
            elementKind: UICollectionView.elementKindSectionHeader
        ) { header, _, indexPath in
            guard let section = Section(rawValue: indexPath.section) else { return }
            switch section {
            case .current: break
            case .hourly: header.configure(title: "Почасовой прогноз")
            case .daily: header.configure(title: "Прогноз на 3 дня")
            }
        }

        diffableDataSource = UICollectionViewDiffableDataSource<Section, Item>(collectionView: collectionView) {
            [weak self] collectionView, indexPath, item -> UICollectionViewCell? in
            guard let self, let data = self.weatherData else { return nil }

            switch item {
            case .current:
                return collectionView.dequeueConfiguredReusableCell(using: currentReg, for: indexPath, item: data)

            case .hourly(let time):
                guard let hour = data.hourlyForecast.first(where: { $0.time == time }) else { return nil }
                let isNow = data.hourlyForecast.first?.time == time
                return collectionView.dequeueConfiguredReusableCell(using: hourlyReg, for: indexPath, item: (hour, isNow))

            case .daily(let date):
                guard let day = data.dailyForecast.first(where: { $0.date == date }) else { return nil }
                let isToday = data.dailyForecast.first?.date == date
                return collectionView.dequeueConfiguredReusableCell(using: dailyReg, for: indexPath, item: (day, isToday))
            }
        }

        diffableDataSource.supplementaryViewProvider = { collectionView, kind, indexPath in
            collectionView.dequeueConfiguredReusableSupplementary(using: headerReg, for: indexPath)
        }
    }

    // MARK: - UI Setup

    private func setupUI() {
        [gradientView, collectionView, loadingIndicator, errorLabel, retryButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }

        collectionView.accessibilityIdentifier = "weatherCollectionView"
        loadingIndicator.accessibilityIdentifier = "loadingIndicator"
        errorLabel.accessibilityIdentifier = "errorLabel"
        retryButton.accessibilityIdentifier = "retryButton"

        NSLayoutConstraint.activate([
            gradientView.topAnchor.constraint(equalTo: view.topAnchor),
            gradientView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            gradientView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            gradientView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            errorLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -30),
            errorLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            errorLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),

            retryButton.topAnchor.constraint(equalTo: errorLabel.bottomAnchor, constant: 16),
            retryButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            retryButton.widthAnchor.constraint(equalToConstant: 160),
            retryButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.applyState(state)
        }
    }

    // MARK: - State

    private func applyState(_ state: ViewState) {
        switch state {
        case .loading:
            loadingIndicator.startAnimating()
            collectionView.isHidden = true
            errorLabel.isHidden = true
            retryButton.isHidden = true

        case .loaded(let data):
            loadingIndicator.stopAnimating()
            refreshControl.endRefreshing()
            collectionView.isHidden = false
            errorLabel.isHidden = true
            retryButton.isHidden = true
            weatherData = data
            applySnapshot(data: data)

        case .error(let message):
            loadingIndicator.stopAnimating()
            refreshControl.endRefreshing()
            collectionView.isHidden = true
            errorLabel.isHidden = false
            errorLabel.text = message
            retryButton.isHidden = false
        }
    }

    // MARK: - Snapshot

    private func applySnapshot(data: WeatherData) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, Item>()
        snapshot.appendSections(Section.allCases)

        snapshot.appendItems([.current(id: data.location.name)], toSection: .current)
        snapshot.appendItems(data.hourlyForecast.map { .hourly(time: $0.time) }, toSection: .hourly)
        snapshot.appendItems(data.dailyForecast.map { .daily(date: $0.date) }, toSection: .daily)

        diffableDataSource.apply(snapshot, animatingDifferences: false)
    }

    // MARK: - Layout

    private func createLayout() -> UICollectionViewCompositionalLayout {
        UICollectionViewCompositionalLayout { sectionIndex, _ in
            guard let section = Section(rawValue: sectionIndex) else { return nil }
            switch section {
            case .current:  return Self.makeCurrentSection()
            case .hourly:   return Self.makeHourlySection()
            case .daily:    return Self.makeDailySection()
            }
        }
    }

    private static func makeCurrentSection() -> NSCollectionLayoutSection {
        let item = NSCollectionLayoutItem(layoutSize: .init(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .estimated(180)
        ))
        let group = NSCollectionLayoutGroup.vertical(layoutSize: .init(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .estimated(180)
        ), subitems: [item])
        return NSCollectionLayoutSection(group: group)
    }

    private static func makeHourlySection() -> NSCollectionLayoutSection {
        let item = NSCollectionLayoutItem(layoutSize: .init(
            widthDimension: .absolute(64),
            heightDimension: .estimated(100)
        ))
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: .init(
            widthDimension: .absolute(64),
            heightDimension: .estimated(100)
        ), subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.orthogonalScrollingBehavior = .continuous
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 12, bottom: 8, trailing: 12)
        section.interGroupSpacing = 4

        let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(32))
        section.boundarySupplementaryItems = [
            NSCollectionLayoutBoundarySupplementaryItem(layoutSize: headerSize, elementKind: UICollectionView.elementKindSectionHeader, alignment: .top)
        ]
        return section
    }

    private static func makeDailySection() -> NSCollectionLayoutSection {
        let item = NSCollectionLayoutItem(layoutSize: .init(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .absolute(48)
        ))
        let group = NSCollectionLayoutGroup.vertical(layoutSize: .init(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .absolute(48)
        ), subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 16, trailing: 0)

        let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(32))
        section.boundarySupplementaryItems = [
            NSCollectionLayoutBoundarySupplementaryItem(layoutSize: headerSize, elementKind: UICollectionView.elementKindSectionHeader, alignment: .top)
        ]
        return section
    }
}
