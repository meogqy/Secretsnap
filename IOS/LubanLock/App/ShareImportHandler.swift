import SwiftUI

struct ScreenshotProtectionModifier: ViewModifier {
    @ObservedObject private var config = AppConfig.shared

    func body(content: Content) -> some View {
        content
            .privacySensitive(!config.securityAllowScreenshots)
    }
}

extension View {
    func screenshotProtection() -> some View {
        modifier(ScreenshotProtectionModifier())
    }
}
