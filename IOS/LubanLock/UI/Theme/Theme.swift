import SwiftUI

enum AppColors {
    static let brand = Color(red: 0.31, green: 0.79, blue: 0.76) // #50C9C3
    static let brandDark = Color(red: 0.0, green: 0.42, blue: 0.40) // #006A66
    static let complementary = Color(red: 0.79, green: 0.31, blue: 0.34) // #c95056
    static let warning = Color(red: 0.82, green: 0.49, blue: 0.18)

    static let lightBackground = Color(red: 0.973, green: 0.992, blue: 1.0)
    static let darkBackground = Color(red: 0.0, green: 0.12, blue: 0.15)
}

struct AppTheme {
    static func colorScheme(for mode: AppThemeMode) -> ColorScheme? {
        switch mode {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

struct AppNameView: View {
    var body: some View {
        Text(L10n.appName)
            .font(.custom("Lobster-Regular", size: 28))
            .foregroundStyle(AppColors.brand)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding()
            .background(AppColors.brandDark)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.secondarySystemBackground))
            .foregroundStyle(.primary)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

struct PasswordField: View {
    let placeholder: String
    @Binding var text: String

    var body: some View {
        SecureField(placeholder, text: $text)
            .textContentType(.password)
            .padding()
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct ProcessSheet: View {
    let title: String
    let progress: Double
    let status: String
    let isFinished: Bool
    let onClose: () -> Void
    var onCancel: (() -> Void)? = nil

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                ProgressView(value: progress)
                    .progressViewStyle(.linear)
                Text(status)
                    .foregroundStyle(.secondary)
                if isFinished {
                    Button(L10n.close, action: onClose)
                        .buttonStyle(PrimaryButtonStyle())
                } else if let onCancel {
                    Button(L10n.cancel, role: .cancel, action: onCancel)
                        .buttonStyle(.bordered)
                }
            }
            .padding()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.medium])
    }
}
