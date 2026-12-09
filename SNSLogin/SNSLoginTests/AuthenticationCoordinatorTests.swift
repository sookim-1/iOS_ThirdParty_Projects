import XCTest
import RxCocoa
import RxSwift
@testable import SNSLogin

@MainActor
final class AuthenticationCoordinatorTests: XCTestCase {
    func testLoginSuccessUpdatesStateAndCallsProvider() async {
        let service = ProviderServiceSpy()
        let coordinator = AuthenticationCoordinator(services: [.kakao: service])

        let state = await coordinator.perform(.login, for: .kakao)

        XCTAssertEqual(state, .succeeded(provider: .kakao, action: .login))
        XCTAssertEqual(service.actions, [.login])
    }

    func testMissingConfigurationDoesNotCallProvider() async {
        let service = ProviderServiceSpy()
        let coordinator = AuthenticationCoordinator(
            services: [.naver: service],
            missingConfiguration: [.naver: ["NAVER_CLIENT_ID"]]
        )

        let state = await coordinator.perform(.login, for: .naver)

        guard case let .failed(provider, action, message) = state else {
            return XCTFail("Expected a failed state")
        }
        XCTAssertEqual(provider, .naver)
        XCTAssertEqual(action, .login)
        XCTAssertTrue(message.contains("NAVER_CLIENT_ID"))
        XCTAssertTrue(service.actions.isEmpty)
    }

    func testCancellationIsNotExposedAsFailure() async {
        let service = ProviderServiceSpy(error: SocialAuthenticationError.cancelled)
        let coordinator = AuthenticationCoordinator(services: [.kakao: service])

        let state = await coordinator.perform(.login, for: .kakao)

        XCTAssertEqual(state, .cancelled(provider: .kakao))
    }

    func testProviderFailurePreservesActionAndMessage() async {
        let service = ProviderServiceSpy(error: TestError.expected)
        let coordinator = AuthenticationCoordinator(services: [.naver: service])

        let state = await coordinator.perform(.login, for: .naver)

        XCTAssertEqual(
            state,
            .failed(provider: .naver, action: .login, message: "Expected failure")
        )
    }

    func testLogoutAndDisconnectCallDifferentProviderOperations() async {
        let service = ProviderServiceSpy()
        let coordinator = AuthenticationCoordinator(services: [.kakao: service])

        _ = await coordinator.perform(.logout, for: .kakao)
        _ = await coordinator.perform(.disconnect, for: .kakao)

        XCTAssertEqual(service.actions, [.logout, .disconnect])
        XCTAssertEqual(
            coordinator.state,
            .succeeded(provider: .kakao, action: .disconnect)
        )
    }

    func testRxAdapterObservesSharedCoordinatorState() async {
        let service = ProviderServiceSpy()
        let coordinator = AuthenticationCoordinator(services: [.kakao: service])
        let adapter = RxAuthenticationAdapter(coordinator: coordinator)
        var observedStates: [AuthenticationState] = []

        let disposable = adapter.stateDriver()
            .drive(onNext: { observedStates.append($0) })

        _ = await coordinator.perform(.login, for: .kakao)
        disposable.dispose()

        XCTAssertEqual(
            observedStates,
            [
                .idle,
                .loading(provider: .kakao, action: .login),
                .succeeded(provider: .kakao, action: .login)
            ]
        )
    }
}

private enum TestError: LocalizedError {
    case expected

    var errorDescription: String? {
        "Expected failure"
    }
}

@MainActor
private final class ProviderServiceSpy: ProviderAuthenticationService {
    private(set) var actions: [AuthenticationAction] = []
    private let error: Error?

    init(error: Error? = nil) {
        self.error = error
    }

    func login() async throws {
        actions.append(.login)
        if let error { throw error }
    }

    func logout() async throws {
        actions.append(.logout)
        if let error { throw error }
    }

    func disconnect() async throws {
        actions.append(.disconnect)
        if let error { throw error }
    }
}
