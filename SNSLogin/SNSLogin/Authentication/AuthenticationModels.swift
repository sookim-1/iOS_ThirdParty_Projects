import Foundation

enum SocialProvider: String, CaseIterable, Hashable, Identifiable {
    case kakao
    case naver

    var id: Self { self }

    var displayName: String {
        switch self {
        case .kakao: "카카오"
        case .naver: "네이버"
        }
    }
}

enum AuthenticationAction: String, CaseIterable, Equatable {
    case login
    case logout
    case disconnect

    var displayName: String {
        switch self {
        case .login: "로그인"
        case .logout: "로그아웃"
        case .disconnect: "연동 해제"
        }
    }
}

enum AuthenticationState: Equatable {
    case idle
    case loading(provider: SocialProvider, action: AuthenticationAction)
    case succeeded(provider: SocialProvider, action: AuthenticationAction)
    case cancelled(provider: SocialProvider)
    case failed(provider: SocialProvider, action: AuthenticationAction, message: String)

    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }

    var title: String {
        switch self {
        case .idle:
            "작업을 선택해 주세요"
        case let .loading(provider, action):
            "\(provider.displayName) \(action.displayName) 처리 중"
        case let .succeeded(provider, action):
            "\(provider.displayName) \(action.displayName) 완료"
        case let .cancelled(provider):
            "\(provider.displayName) 로그인을 취소했습니다"
        case let .failed(provider, action, _):
            "\(provider.displayName) \(action.displayName) 실패"
        }
    }

    var detail: String {
        switch self {
        case .idle:
            "같은 인증 코어를 UIKit, RxSwift, SwiftUI에서 서로 다르게 연결합니다."
        case .loading:
            "공급자 앱 또는 브라우저의 응답을 기다리고 있습니다."
        case .succeeded(_, .login):
            "공급자 인증이 완료되었습니다. 실제 서비스에서는 이 다음에 백엔드 세션을 발급해야 합니다."
        case .succeeded(_, .logout):
            "클라이언트에 저장된 로그인 토큰을 정리했습니다."
        case .succeeded(_, .disconnect):
            "공급자와 서비스의 연결을 해제했습니다."
        case .cancelled:
            "사용자 취소는 정상적인 흐름이며 오류로 기록하지 않습니다."
        case let .failed(_, _, message):
            message
        }
    }

    var systemImageName: String {
        switch self {
        case .idle: "person.crop.circle.badge.questionmark"
        case .loading: "clock.arrow.circlepath"
        case .succeeded: "checkmark.circle.fill"
        case .cancelled: "xmark.circle"
        case .failed: "exclamationmark.triangle.fill"
        }
    }
}

enum SocialAuthenticationError: LocalizedError {
    case cancelled
    case missingOAuthToken
    case provider(String)

    var errorDescription: String? {
        switch self {
        case .cancelled:
            "사용자가 인증을 취소했습니다."
        case .missingOAuthToken:
            "공급자가 성공 응답을 보냈지만 OAuth 토큰이 없습니다."
        case let .provider(message):
            message
        }
    }
}

@MainActor
protocol ProviderAuthenticationService: AnyObject {
    func login() async throws
    func logout() async throws
    func disconnect() async throws
}
