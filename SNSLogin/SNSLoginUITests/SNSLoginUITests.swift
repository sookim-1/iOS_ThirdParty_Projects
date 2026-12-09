import XCTest

final class SNSLoginUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--use-mock-auth"]
        app.launch()
    }

    func testAllThreePatternsUseTheSharedAuthenticationFlow() {
        XCTAssertTrue(app.buttons["menu.uikit"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["menu.rx"].exists)
        XCTAssertTrue(app.buttons["menu.swiftui"].exists)

        app.buttons["menu.uikit"].tap()
        app.buttons["auth.kakao.login"].tap()
        XCTAssertTrue(app.staticTexts["카카오 로그인 완료"].waitForExistence(timeout: 3))
        navigateBack()

        app.buttons["menu.rx"].tap()
        app.buttons["auth.naver.login"].tap()
        XCTAssertTrue(app.staticTexts["네이버 로그인 완료"].waitForExistence(timeout: 3))
        navigateBack()

        app.buttons["menu.swiftui"].tap()
        app.buttons["auth.kakao.disconnect"].tap()
        XCTAssertTrue(app.staticTexts["카카오 연동 해제 완료"].waitForExistence(timeout: 3))
    }

    private func navigateBack() {
        let backButton = app.navigationBars.buttons.element(boundBy: 0)
        XCTAssertTrue(backButton.waitForExistence(timeout: 2))
        backButton.tap()
    }
}
