import Foundation
import KakaoSDKAuth
import KakaoSDKCommon
import NidThirdPartyLogin

@MainActor
final class AppContainer {
    static let shared = AppContainer()

    let configuration: AppConfiguration
    let authenticationCoordinator: AuthenticationCoordinator

    private let usesMockAuthentication: Bool
    private var isKakaoInitialized = false
    private var isNaverInitialized = false
    private var didConfigureSDKs = false

    init(
        configuration: AppConfiguration = AppConfiguration(),
        arguments: [String] = ProcessInfo.processInfo.arguments
    ) {
        self.configuration = configuration
        usesMockAuthentication = arguments.contains("--use-mock-auth")

        if usesMockAuthentication {
            authenticationCoordinator = AuthenticationCoordinator(
                services: [
                    .kakao: MockAuthenticationService(),
                    .naver: MockAuthenticationService()
                ]
            )
        } else {
            var services: [SocialProvider: any ProviderAuthenticationService] = [:]
            var missingConfiguration: [SocialProvider: [String]] = [:]

            for provider in SocialProvider.allCases {
                let missingKeys = configuration.missingKeys(for: provider)
                if missingKeys.isEmpty {
                    switch provider {
                    case .kakao:
                        services[provider] = KakaoAuthenticationService()
                    case .naver:
                        services[provider] = NaverAuthenticationService()
                    }
                } else {
                    missingConfiguration[provider] = missingKeys
                }
            }

            authenticationCoordinator = AuthenticationCoordinator(
                services: services,
                missingConfiguration: missingConfiguration
            )
        }
    }

    func configureSDKs() {
        guard !didConfigureSDKs else { return }
        didConfigureSDKs = true

        guard !usesMockAuthentication else { return }

        if let appKey = configuration.kakaoNativeAppKey {
            KakaoSDK.initSDK(appKey: appKey)
            isKakaoInitialized = true
        }

        if let naver = configuration.naverConfiguration {
            NidOAuth.shared.initialize(
                appName: naver.appName,
                clientId: naver.clientID,
                clientSecret: naver.clientSecret,
                urlScheme: naver.urlScheme
            )
            NidOAuth.shared.setLoginBehavior(.appPreferredWithInAppBrowserFallback)
            isNaverInitialized = true
        }
    }

    @discardableResult
    func handleOpenURL(_ url: URL) -> Bool {
        if isKakaoInitialized, AuthApi.isKakaoTalkLoginUrl(url) {
            return AuthController.handleOpenUrl(url: url)
        }

        if isNaverInitialized, NidOAuth.shared.handleURL(url) {
            return true
        }

        return false
    }
}
