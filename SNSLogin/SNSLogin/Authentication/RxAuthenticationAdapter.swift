import Combine
import RxCocoa
import RxSwift

@MainActor
final class RxAuthenticationAdapter {
    private let coordinator: AuthenticationCoordinator

    init(coordinator: AuthenticationCoordinator) {
        self.coordinator = coordinator
    }

    func stateDriver() -> Driver<AuthenticationState> {
        Observable.create { [weak coordinator] observer in
            guard let coordinator else {
                observer.onCompleted()
                return Disposables.create()
            }

            let cancellable = coordinator.$state.sink { state in
                observer.onNext(state)
            }

            return Disposables.create {
                cancellable.cancel()
            }
        }
        .asDriver(onErrorJustReturn: .idle)
    }

    func perform(_ action: AuthenticationAction, for provider: SocialProvider) -> Single<AuthenticationState> {
        Single.create { [weak coordinator] observer in
            guard let coordinator else {
                observer(.failure(SocialAuthenticationError.provider("인증 코디네이터가 해제되었습니다.")))
                return Disposables.create()
            }

            let task = Task { @MainActor in
                let state = await coordinator.perform(action, for: provider)
                observer(.success(state))
            }

            return Disposables.create {
                task.cancel()
            }
        }
    }
}
