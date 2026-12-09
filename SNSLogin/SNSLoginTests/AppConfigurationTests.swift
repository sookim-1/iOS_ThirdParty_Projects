import XCTest
@testable import SNSLogin

final class AppConfigurationTests: XCTestCase {
    func testPlaceholderValuesAreReportedAsMissing() {
        let configuration = AppConfiguration(values: [
            "kakaoNativeAppKey": "YOUR_KAKAO_NATIVE_APP_KEY",
            "naverClientID": "$(NAVER_CLIENT_ID)",
            "naverClientSecret": "PLACEHOLDER",
            "naverURLScheme": "com.example.app.naver",
            "naverAppName": "Example"
        ])

        XCTAssertEqual(configuration.missingKeys(for: .kakao), ["KAKAO_NATIVE_APP_KEY"])
        XCTAssertEqual(
            configuration.missingKeys(for: .naver),
            ["NAVER_CLIENT_ID", "NAVER_CLIENT_SECRET"]
        )
    }

    func testCompleteValuesCreateProviderConfigurations() {
        let configuration = AppConfiguration(values: [
            "kakaoNativeAppKey": "kakao-key",
            "naverClientID": "naver-id",
            "naverClientSecret": "naver-secret",
            "naverURLScheme": "com.example.app.naver",
            "naverAppName": "Example"
        ])

        XCTAssertTrue(configuration.isConfigured(for: .kakao))
        XCTAssertTrue(configuration.isConfigured(for: .naver))
        XCTAssertEqual(configuration.kakaoNativeAppKey, "kakao-key")
        XCTAssertEqual(configuration.naverConfiguration?.clientID, "naver-id")
    }

    func testEmptyAndWhitespaceValuesAreReportedAsMissing() {
        let configuration = AppConfiguration(values: [
            "kakaoNativeAppKey": "   ",
            "naverClientID": "",
            "naverClientSecret": "\n",
            "naverURLScheme": "com.example.app.naver",
            "naverAppName": "Example"
        ])

        XCTAssertEqual(configuration.missingKeys(for: .kakao), ["KAKAO_NATIVE_APP_KEY"])
        XCTAssertEqual(
            configuration.missingKeys(for: .naver),
            ["NAVER_CLIENT_ID", "NAVER_CLIENT_SECRET"]
        )
    }
}
