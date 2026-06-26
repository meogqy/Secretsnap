import Foundation

/// UI-layer concurrency gate for biometric prompts. Pair with
/// `BiometricVaultProtectionHandler`'s process-wide lock so SwiftUI view
/// re-renders and `.task` re-fires cannot start overlapping Face ID sheets.
@MainActor
final class BiometricAuthenticationGate {
    private(set) var isAuthenticating = false
    private(set) var didAutoPrompt = false

    /// Returns `false` when another authentication attempt is already running.
    @discardableResult
    func begin() -> Bool {
        guard !isAuthenticating else { return false }
        isAuthenticating = true
        return true
    }

    func end() {
        isAuthenticating = false
    }

    /// Idempotent auto-prompt guard for `.task` / `.onAppear` triggers.
    @discardableResult
    func claimAutoPrompt() -> Bool {
        guard !didAutoPrompt else { return false }
        didAutoPrompt = true
        return true
    }

    func resetAutoPrompt() {
        didAutoPrompt = false
    }
}
