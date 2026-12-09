import XCTest
@testable import SNSLogin

@MainActor
final class KakaoAuthenticationServiceTests: XCTestCase {
    func testLoginFallsBackToAccountWhenKakaoTalkIsUnavailable() async throws {
        let client = KakaoAuthenticationClientSpy(isTalkLoginAvailable: false)
        let service = KakaoAuthenticationService(client: client)

        try await service.login()

        XCTAssertEqual(client.actions, [.accountLogin])
    }
}

@MainActor
private final class KakaoAuthenticationClientSpy: KakaoAuthenticationClient {
    enum Action: Equatable {
        case talkLogin
        case accountLogin
        case logout
        case disconnect
    }

    let isTalkLoginAvailable: Bool
    private(set) var actions: [Action] = []

    init(isTalkLoginAvailable: Bool) {
        self.isTalkLoginAvailable = isTalkLoginAvailable
    }

    func loginWithTalk(completion: @escaping (Bool, Error?) -> Void) {
        actions.append(.talkLogin)
        completion(true, nil)
    }

    func loginWithAccount(completion: @escaping (Bool, Error?) -> Void) {
        actions.append(.accountLogin)
        completion(true, nil)
    }

    func logout(completion: @escaping (Error?) -> Void) {
        actions.append(.logout)
        completion(nil)
    }

    func disconnect(completion: @escaping (Error?) -> Void) {
        actions.append(.disconnect)
        completion(nil)
    }
}
