import Foundation

@MainActor
final class MockAuthenticationService: ProviderAuthenticationService {
    func login() async throws {
        try await simulateLatency()
    }

    func logout() async throws {
        try await simulateLatency()
    }

    func disconnect() async throws {
        try await simulateLatency()
    }

    private func simulateLatency() async throws {
        try await Task.sleep(nanoseconds: 80_000_000)
    }
}
