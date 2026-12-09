import SwiftUI
import UIKit

final class ExampleMenuViewController: UIViewController {
    private let coordinator: AuthenticationCoordinator

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .largeTitle)
        label.adjustsFontForContentSizeCategory = true
        label.text = "SNS Login Patterns"
        label.numberOfLines = 0
        return label
    }()

    private lazy var descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .body)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        label.text = "공통 인증 코어를 세 가지 UI 패턴에 연결합니다. 실제 키가 없어도 화면과 설정 진단을 확인할 수 있습니다."
        return label
    }()

    init(coordinator: AuthenticationCoordinator) {
        self.coordinator = coordinator
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "예제 선택"
        view.backgroundColor = .systemGroupedBackground
        configureLayout()
    }

    private func configureLayout() {
        let UIKitButton = makeMenuButton(
            title: "UIKit",
            subtitle: "Task + Combine 상태 관찰",
            identifier: "menu.uikit"
        ) { [weak self] in
            guard let self else { return }
            navigationController?.pushViewController(
                UIKitLoginViewController(coordinator: coordinator),
                animated: true
            )
        }

        let rxButton = makeMenuButton(
            title: "UIKit + RxSwift",
            subtitle: "Single 요청 + Driver 상태",
            identifier: "menu.rx"
        ) { [weak self] in
            guard let self else { return }
            navigationController?.pushViewController(
                RxLoginViewController(coordinator: coordinator),
                animated: true
            )
        }

        let swiftUIButton = makeMenuButton(
            title: "SwiftUI",
            subtitle: "ObservableObject + async/await",
            identifier: "menu.swiftui"
        ) { [weak self] in
            guard let self else { return }
            let hostingController = UIHostingController(
                rootView: SwiftUILoginView(coordinator: coordinator)
            )
            hostingController.title = "SwiftUI"
            navigationController?.pushViewController(hostingController, animated: true)
        }

        let stack = UIStackView(arrangedSubviews: [
            titleLabel,
            descriptionLabel,
            UIKitButton,
            rxButton,
            swiftUIButton
        ])
        stack.axis = .vertical
        stack.spacing = 16
        stack.setCustomSpacing(28, after: descriptionLabel)
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 28)
        ])
    }

    private func makeMenuButton(
        title: String,
        subtitle: String,
        identifier: String,
        action: @escaping () -> Void
    ) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.subtitle = subtitle
        configuration.image = UIImage(systemName: "chevron.right")
        configuration.imagePlacement = .trailing
        configuration.imagePadding = 12
        configuration.cornerStyle = .large
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 18, leading: 18, bottom: 18, trailing: 18)

        let button = UIButton(configuration: configuration, primaryAction: UIAction { _ in action() })
        button.contentHorizontalAlignment = .fill
        button.accessibilityIdentifier = identifier
        return button
    }
}
