import SwiftUI

struct SwiftUILoginView: View {
    @ObservedObject var coordinator: AuthenticationCoordinator

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                statusCard

                ForEach(SocialProvider.allCases) { provider in
                    providerCard(provider)
                }
            }
            .padding(20)
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }

    private var statusCard: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: coordinator.state.systemImageName)
                .font(.title2)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 6) {
                Text(coordinator.state.title)
                    .font(.headline)
                    .accessibilityIdentifier("auth.status")
                Text(coordinator.state.detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            if coordinator.state.isLoading {
                ProgressView()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func providerCard(_ provider: SocialProvider) -> some View {
        let configured = coordinator.isConfigured(provider)
        let missingKeys = coordinator.missingKeys(for: provider)

        return VStack(alignment: .leading, spacing: 12) {
            Text(provider.displayName)
                .font(.title2.bold())

            Text(configured ? "설정됨" : "누락: \(missingKeys.joined(separator: ", "))")
                .font(.footnote)
                .foregroundStyle(configured ? Color.green : Color.orange)

            actionButton(.login, provider: provider, prominent: true)

            HStack(spacing: 10) {
                actionButton(.logout, provider: provider, prominent: false)
                actionButton(.disconnect, provider: provider, prominent: false)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder
    private func actionButton(
        _ action: AuthenticationAction,
        provider: SocialProvider,
        prominent: Bool
    ) -> some View {
        let button = Button {
            Task { @MainActor in
                await coordinator.perform(action, for: provider)
            }
        } label: {
            Text(action == .login ? "\(provider.displayName) 로그인" : action.displayName)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .foregroundColor(action == .login && provider == .kakao ? .black : nil)
        }
        .tint(buttonColor(for: action, provider: provider))
        .disabled(!coordinator.isConfigured(provider) || coordinator.state.isLoading)
        .accessibilityIdentifier("auth.\(provider.rawValue).\(action.rawValue)")

        if prominent {
            button.buttonStyle(.borderedProminent)
        } else {
            button.buttonStyle(.bordered)
        }
    }

    private func buttonColor(for action: AuthenticationAction, provider: SocialProvider) -> Color {
        switch action {
        case .login:
            provider == .kakao ? .yellow : .green
        case .logout:
            .gray
        case .disconnect:
            .red
        }
    }
}

#if DEBUG
struct SwiftUILoginView_Previews: PreviewProvider {
    static var previews: some View {
        SwiftUILoginView(
            coordinator: AuthenticationCoordinator(
                services: [
                    .kakao: MockAuthenticationService(),
                    .naver: MockAuthenticationService()
                ]
            )
        )
    }
}
#endif
