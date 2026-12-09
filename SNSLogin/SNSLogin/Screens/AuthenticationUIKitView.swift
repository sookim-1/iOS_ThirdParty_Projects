import UIKit

final class AuthenticationUIKitView: UIView {
    let kakaoLoginButton = PrimaryButton(
        title: "카카오 로그인",
        color: .systemYellow,
        foregroundColor: .black,
        accessibilityIdentifier: "auth.kakao.login"
    )
    let kakaoLogoutButton = PrimaryButton(
        title: "로그아웃",
        color: .systemGray,
        accessibilityIdentifier: "auth.kakao.logout"
    )
    let kakaoDisconnectButton = PrimaryButton(
        title: "연동 해제",
        color: .systemRed,
        accessibilityIdentifier: "auth.kakao.disconnect"
    )
    let naverLoginButton = PrimaryButton(
        title: "네이버 로그인",
        color: .systemGreen,
        accessibilityIdentifier: "auth.naver.login"
    )
    let naverLogoutButton = PrimaryButton(
        title: "로그아웃",
        color: .systemGray,
        accessibilityIdentifier: "auth.naver.logout"
    )
    let naverDisconnectButton = PrimaryButton(
        title: "연동 해제",
        color: .systemRed,
        accessibilityIdentifier: "auth.naver.disconnect"
    )

    private let statusImageView = UIImageView()
    private let statusTitleLabel = UILabel()
    private let statusDetailLabel = UILabel()
    private let activityIndicator = UIActivityIndicatorView(style: .medium)
    private let kakaoConfigurationLabel = UILabel()
    private let naverConfigurationLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func render(_ state: AuthenticationState, coordinator: AuthenticationCoordinator) {
        statusImageView.image = UIImage(systemName: state.systemImageName)
        statusTitleLabel.text = state.title
        statusDetailLabel.text = state.detail
        statusTitleLabel.accessibilityIdentifier = "auth.status"

        if state.isLoading {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }

        configureProvider(
            .kakao,
            coordinator: coordinator,
            label: kakaoConfigurationLabel,
            buttons: [kakaoLoginButton, kakaoLogoutButton, kakaoDisconnectButton],
            globalLoading: state.isLoading
        )
        configureProvider(
            .naver,
            coordinator: coordinator,
            label: naverConfigurationLabel,
            buttons: [naverLoginButton, naverLogoutButton, naverDisconnectButton],
            globalLoading: state.isLoading
        )
    }

    private func configureView() {
        backgroundColor = .systemGroupedBackground

        statusImageView.tintColor = .label
        statusImageView.contentMode = .scaleAspectFit
        statusImageView.setContentHuggingPriority(.required, for: .horizontal)
        statusImageView.widthAnchor.constraint(equalToConstant: 28).isActive = true

        statusTitleLabel.font = .preferredFont(forTextStyle: .headline)
        statusTitleLabel.adjustsFontForContentSizeCategory = true
        statusTitleLabel.numberOfLines = 0

        statusDetailLabel.font = .preferredFont(forTextStyle: .subheadline)
        statusDetailLabel.adjustsFontForContentSizeCategory = true
        statusDetailLabel.textColor = .secondaryLabel
        statusDetailLabel.numberOfLines = 0

        let statusTextStack = UIStackView(arrangedSubviews: [statusTitleLabel, statusDetailLabel])
        statusTextStack.axis = .vertical
        statusTextStack.spacing = 4

        let statusHeader = UIStackView(arrangedSubviews: [statusImageView, statusTextStack, activityIndicator])
        statusHeader.alignment = .center
        statusHeader.spacing = 12

        let statusCard = card(containing: statusHeader)
        let kakaoCard = providerCard(
            title: "카카오",
            configurationLabel: kakaoConfigurationLabel,
            buttons: [kakaoLoginButton, kakaoLogoutButton, kakaoDisconnectButton]
        )
        let naverCard = providerCard(
            title: "네이버",
            configurationLabel: naverConfigurationLabel,
            buttons: [naverLoginButton, naverLogoutButton, naverDisconnectButton]
        )

        let contentStack = UIStackView(arrangedSubviews: [statusCard, kakaoCard, naverCard])
        contentStack.axis = .vertical
        contentStack.spacing = 18
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        let scrollView = UIScrollView()
        scrollView.alwaysBounceVertical = true
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(scrollView)
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -20),
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 20),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -20)
        ])
    }

    private func providerCard(
        title: String,
        configurationLabel: UILabel,
        buttons: [UIButton]
    ) -> UIView {
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .preferredFont(forTextStyle: .title2)
        titleLabel.adjustsFontForContentSizeCategory = true

        configurationLabel.font = .preferredFont(forTextStyle: .footnote)
        configurationLabel.adjustsFontForContentSizeCategory = true
        configurationLabel.numberOfLines = 0

        let secondaryActions = UIStackView(arrangedSubviews: Array(buttons.dropFirst()))
        secondaryActions.axis = .horizontal
        secondaryActions.distribution = .fillEqually
        secondaryActions.spacing = 10

        let stack = UIStackView(arrangedSubviews: [titleLabel, configurationLabel, buttons[0], secondaryActions])
        stack.axis = .vertical
        stack.spacing = 12
        return card(containing: stack)
    }

    private func card(containing content: UIView) -> UIView {
        let container = UIView()
        container.backgroundColor = .secondarySystemGroupedBackground
        container.layer.cornerRadius = 16
        content.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(content)
        NSLayoutConstraint.activate([
            content.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            content.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            content.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            content.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -16)
        ])
        return container
    }

    private func configureProvider(
        _ provider: SocialProvider,
        coordinator: AuthenticationCoordinator,
        label: UILabel,
        buttons: [UIButton],
        globalLoading: Bool
    ) {
        let missingKeys = coordinator.missingKeys(for: provider)
        let isConfigured = coordinator.isConfigured(provider)
        label.text = isConfigured
            ? "설정됨"
            : "누락: \(missingKeys.joined(separator: ", "))"
        label.textColor = isConfigured ? .systemGreen : .systemOrange
        buttons.forEach { $0.isEnabled = isConfigured && !globalLoading }
    }
}
