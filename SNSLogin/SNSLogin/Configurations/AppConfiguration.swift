import Foundation

struct AppConfiguration: Equatable {
    enum Key: String, CaseIterable {
        case kakaoNativeAppKey
        case naverClientID
        case naverClientSecret
        case naverURLScheme
        case naverAppName

        var buildSettingName: String {
            switch self {
            case .kakaoNativeAppKey: "KAKAO_NATIVE_APP_KEY"
            case .naverClientID: "NAVER_CLIENT_ID"
            case .naverClientSecret: "NAVER_CLIENT_SECRET"
            case .naverURLScheme: "NAVER_APP_URL_SCHEME"
            case .naverAppName: "NAVER_SERVICE_APP_NAME"
            }
        }
    }

    static let infoDictionaryKey = "SocialLoginConfiguration"

    private let values: [Key: String]

    init(values: [String: String]) {
        self.values = Dictionary(uniqueKeysWithValues: Key.allCases.compactMap { key in
            guard let value = Self.normalized(values[key.rawValue]) else { return nil }
            return (key, value)
        })
    }

    init(bundle: Bundle = .main) {
        let dictionary = bundle.object(forInfoDictionaryKey: Self.infoDictionaryKey) as? [String: String] ?? [:]
        self.init(values: dictionary)
    }

    var kakaoNativeAppKey: String? {
        values[.kakaoNativeAppKey]
    }

    var naverConfiguration: NaverConfiguration? {
        guard
            let clientID = values[.naverClientID],
            let clientSecret = values[.naverClientSecret],
            let urlScheme = values[.naverURLScheme],
            let appName = values[.naverAppName]
        else {
            return nil
        }

        return NaverConfiguration(
            clientID: clientID,
            clientSecret: clientSecret,
            urlScheme: urlScheme,
            appName: appName
        )
    }

    func missingKeys(for provider: SocialProvider) -> [String] {
        let requiredKeys: [Key]
        switch provider {
        case .kakao:
            requiredKeys = [.kakaoNativeAppKey]
        case .naver:
            requiredKeys = [.naverClientID, .naverClientSecret, .naverURLScheme, .naverAppName]
        }

        return requiredKeys
            .filter { values[$0] == nil }
            .map(\.buildSettingName)
    }

    func isConfigured(for provider: SocialProvider) -> Bool {
        missingKeys(for: provider).isEmpty
    }

    private static func normalized(_ rawValue: String?) -> String? {
        guard let rawValue else { return nil }

        let value = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard
            !value.isEmpty,
            !value.contains("$("),
            !value.uppercased().hasPrefix("YOUR_"),
            !value.uppercased().contains("PLACEHOLDER")
        else {
            return nil
        }

        return value
    }
}

struct NaverConfiguration: Equatable {
    let clientID: String
    let clientSecret: String
    let urlScheme: String
    let appName: String
}
