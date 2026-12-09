import NidThirdPartyLogin

@MainActor
final class NaverAuthenticationService: ProviderAuthenticationService {
    func login() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            NidOAuth.shared.requestLogin { result in
                switch result {
                case .success:
                    continuation.resume(returning: ())
                case let .failure(error):
                    continuation.resume(throwing: Self.map(error))
                }
            }
        }
    }

    func logout() async throws {
        NidOAuth.shared.logout()
    }

    func disconnect() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            NidOAuth.shared.disconnect { result in
                switch result {
                case .success:
                    continuation.resume(returning: ())
                case let .failure(error):
                    continuation.resume(throwing: Self.map(error))
                }
            }
        }
    }

    private static func map(_ error: NidError) -> Error {
        if case .clientError(.canceledByUser) = error {
            return SocialAuthenticationError.cancelled
        }
        return SocialAuthenticationError.provider(error.localizedDescription)
    }
}
