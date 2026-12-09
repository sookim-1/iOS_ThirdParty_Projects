import RxCocoa
import RxSwift
import UIKit

final class RxLoginViewController: UIViewController {
    private typealias Request = (action: AuthenticationAction, provider: SocialProvider)

    private let coordinator: AuthenticationCoordinator
    private let adapter: RxAuthenticationAdapter
    private let contentView = AuthenticationUIKitView()
    private let disposeBag = DisposeBag()

    init(coordinator: AuthenticationCoordinator) {
        self.coordinator = coordinator
        adapter = RxAuthenticationAdapter(coordinator: coordinator)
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
        title = "UIKit + RxSwift"
        bindState()
        bindActions()
    }

    private func bindState() {
        adapter.stateDriver()
            .drive(onNext: { [weak self] state in
                guard let self else { return }
                contentView.render(state, coordinator: coordinator)
            })
            .disposed(by: disposeBag)
    }

    private func bindActions() {
        let requests: [Observable<Request>] = [
            contentView.kakaoLoginButton.rx.tap.map { (.login, .kakao) },
            contentView.kakaoLogoutButton.rx.tap.map { (.logout, .kakao) },
            contentView.kakaoDisconnectButton.rx.tap.map { (.disconnect, .kakao) },
            contentView.naverLoginButton.rx.tap.map { (.login, .naver) },
            contentView.naverLogoutButton.rx.tap.map { (.logout, .naver) },
            contentView.naverDisconnectButton.rx.tap.map { (.disconnect, .naver) }
        ]

        Observable.merge(requests)
            .flatMapFirst { [adapter] request in
                adapter.perform(request.action, for: request.provider)
                    .asObservable()
            }
            .observe(on: MainScheduler.instance)
            .subscribe()
            .disposed(by: disposeBag)
    }
}
