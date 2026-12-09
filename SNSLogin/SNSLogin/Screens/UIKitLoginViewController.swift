import Combine
import UIKit

final class UIKitLoginViewController: UIViewController {
    private let coordinator: AuthenticationCoordinator
    private let contentView = AuthenticationUIKitView()
    private var stateCancellable: AnyCancellable?

    init(coordinator: AuthenticationCoordinator) {
        self.coordinator = coordinator
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadView() {
        view = contentView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "UIKit"
        bindState()
        bindActions()
    }

    private func bindState() {
        stateCancellable = coordinator.$state
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self else { return }
                contentView.render(state, coordinator: coordinator)
            }
    }

    private func bindActions() {
        addAction(to: contentView.kakaoLoginButton, action: .login, provider: .kakao)
        addAction(to: contentView.kakaoLogoutButton, action: .logout, provider: .kakao)
        addAction(to: contentView.kakaoDisconnectButton, action: .disconnect, provider: .kakao)
        addAction(to: contentView.naverLoginButton, action: .login, provider: .naver)
        addAction(to: contentView.naverLogoutButton, action: .logout, provider: .naver)
        addAction(to: contentView.naverDisconnectButton, action: .disconnect, provider: .naver)
    }

    private func addAction(
        to button: UIButton,
        action: AuthenticationAction,
        provider: SocialProvider
    ) {
        button.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                await self.coordinator.perform(action, for: provider)
            }
        }, for: .touchUpInside)
    }
}
