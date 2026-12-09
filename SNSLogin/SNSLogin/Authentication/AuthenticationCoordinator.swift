import Combine
import Foundation

@MainActor
final class AuthenticationCoordinator: ObservableObject {
    @Published private(set) var state: AuthenticationState = .idle

    private let services: [SocialProvider: any ProviderAuthenticationService]
    private let missingConfiguration: [SocialProvider: [String]]

    init(
        services: [SocialProvider: any ProviderAuthenticationService],
        missingConfiguration: [SocialProvider: [String]] = [:]
    ) {
        self.services = services
        self.missingConfiguration = missingConfiguration
    }

    func isConfigured(_ provider: SocialProvider) -> Bool {
        missingKeys(for: provider).isEmpty && services[provider] != nil
    }

    func missingKeys(for provider: SocialProvider) -> [String] {
        missingConfiguration[provider] ?? []
    }

    @discardableResult
    func perform(_ action: AuthenticationAction, for provider: SocialProvider) async -> AuthenticationState {
        guard !state.isLoading else { return state }

        let missingKeys = missingKeys(for: provider)
        guard missingKeys.isEmpty, let service = services[provider] else {
            let message = missingKeys.isEmpty
                ? "\(provider.displayName) 인증 서비스를 준비하지 못했습니다."
                : "Secrets.xcconfig에 \(missingKeys.joined(separator: ", ")) 값을 설정해 주세요."
            state = .failed(provider: provider, action: action, message: message)
            return state
        }

        state = .loading(provider: provider, action: action)

        do {
            switch action {
            case .login:
                try await service.login()
            case .logout:
                try await service.logout()
            case .disconnect:
                try await service.disconnect()
            }

            state = .succeeded(provider: provider, action: action)
        } catch SocialAuthenticationError.cancelled {
            state = .cancelled(provider: provider)
        } catch is CancellationError {
            state = .cancelled(provider: provider)
        } catch {
            state = .failed(
                provider: provider,
                action: action,
                message: error.localizedDescription
            )
        }

        return state
    }
}
