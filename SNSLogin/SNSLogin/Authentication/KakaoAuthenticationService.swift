import KakaoSDKCommon
import KakaoSDKAuth
import KakaoSDKUser

@MainActor
protocol KakaoAuthenticationClient: AnyObject {
    var isTalkLoginAvailable: Bool { get }
    func loginWithTalk(completion: @escaping (Bool, Error?) -> Void)
    func loginWithAccount(completion: @escaping (Bool, Error?) -> Void)
    func logout(completion: @escaping (Error?) -> Void)
    func disconnect(completion: @escaping (Error?) -> Void)
}

@MainActor
final class LiveKakaoAuthenticationClient: KakaoAuthenticationClient {
    var isTalkLoginAvailable: Bool {
        UserApi.isKakaoTalkLoginAvailable()
    }

    func loginWithTalk(completion: @escaping (Bool, Error?) -> Void) {
        UserApi.shared.loginWithKakaoTalk(launchMethod: .CustomScheme) { token, error in
            completion(token != nil, error)
        }
    }

    func loginWithAccount(completion: @escaping (Bool, Error?) -> Void) {
        UserApi.shared.loginWithKakaoAccount { token, error in
            completion(token != nil, error)
        }
    }

    func logout(completion: @escaping (Error?) -> Void) {
        UserApi.shared.logout(completion: completion)
    }

    func disconnect(completion: @escaping (Error?) -> Void) {
        UserApi.shared.unlink(completion: completion)
    }
}

@MainActor
final class KakaoAuthenticationService: ProviderAuthenticationService {
    private let client: any KakaoAuthenticationClient

    convenience init() {
        self.init(client: LiveKakaoAuthenticationClient())
    }

    init(client: any KakaoAuthenticationClient) {
        self.client = client
    }

    func login() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            let completion: (Bool, Error?) -> Void = { hasToken, error in
                if let error {
                    continuation.resume(throwing: Self.map(error))
                } else if !hasToken {
                    continuation.resume(throwing: SocialAuthenticationError.missingOAuthToken)
                } else {
                    continuation.resume(returning: ())
                }
            }

            if client.isTalkLoginAvailable {
                client.loginWithTalk(completion: completion)
            } else {
                client.loginWithAccount(completion: completion)
            }
        }
    }

    func logout() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            client.logout { error in
                if let error {
                    continuation.resume(throwing: Self.map(error))
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }

    func disconnect() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            client.disconnect { error in
                if let error {
                    continuation.resume(throwing: Self.map(error))
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }

    private static func map(_ error: Error) -> Error {
        guard let sdkError = error as? SdkError else {
            return SocialAuthenticationError.provider(error.localizedDescription)
        }

        switch sdkError {
        case .ClientFailed(reason: .Cancelled, errorMessage: _),
             .AuthFailed(reason: .AccessDenied, errorInfo: _):
            return SocialAuthenticationError.cancelled
        default:
            return SocialAuthenticationError.provider(error.localizedDescription)
        }
    }
}
