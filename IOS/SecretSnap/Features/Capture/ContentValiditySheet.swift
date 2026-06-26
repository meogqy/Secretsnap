import SwiftUI

/// Required before in-app camera or audio capture — user picks how many days until auto-destruction.
struct ContentValiditySheet: View {
    @Binding var validityDays: Int
    let onConfirm: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    private let dayPresets = [1, 7, 30, 90, 180, 365, 720]

    private var accentColor: Color { VaultPalette.accentPrimary(for: colorScheme) }
    private var isPermanent: Bool { AppConfig.isPermanentCaptureValidity(validityDays) }
    private var dayRange: ClosedRange<Int> {
        AppConfig.minCaptureValidityDays...AppConfig.maxCaptureValidityDays
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            if UITestLaunchSupport.isEnabled {
                HStack {
                    Spacer()
                    Button(L10n.cancel) { dismiss() }
                        .accessibilityIdentifier("capture.validity.dismiss")
                }
            }
            headerSection
            validityControlSection
            presetGrid
            confirmButton
        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
        .padding(.bottom, 12)
        .safeAreaPadding(.bottom, 8)
        .accessibilityIdentifier("capture.validity.sheet")
    }

    // MARK: - Sections

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L10n.contentValidityTitle)
                .font(.title2.bold())
                .foregroundStyle(.primary)

            Text(L10n.contentValiditySummary)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var validityControlSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L10n.contentValidityDaysLabel)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            HStack(alignment: .center, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.contentValidityLabel(days: validityDays))
                        .font(.title.bold().monospacedDigit())
                        .foregroundStyle(.primary)
                        .contentTransition(.numericText())
                        .animation(.snappy(duration: 0.2), value: validityDays)

                    Text(isPermanent ? L10n.contentValidityNeverExpires : L10n.contentValidityMaxDays)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }

                Spacer(minLength: 8)

                if !isPermanent {
                    Stepper(
                        L10n.contentValidityLabel(days: validityDays),
                        value: Binding(
                            get: { validityDays },
                            set: { newValue in
                                guard newValue != validityDays else { return }
                                HapticFeedback.lightImpact(throttled: true)
                                validityDays = newValue
                            }
                        ),
                        in: dayRange
                    )
                    .labelsHidden()
                    .accessibilityIdentifier("capture.validity.stepper")
                }
            }
            .padding(16)
            .background(
                Color(.secondarySystemGroupedBackground),
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
        }
    }

    private var presetGrid: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 76), spacing: 10)],
            spacing: 10
        ) {
            permanentChip
            ForEach(dayPresets, id: \.self) { days in
                presetChip(days: days)
            }
        }
    }

    private var permanentChip: some View {
        presetChip(
            label: L10n.contentValidityPermanent,
            isSelected: isPermanent
        ) {
            validityDays = AppConfig.permanentCaptureValidityDays
        }
        .accessibilityIdentifier("capture.validity.permanent")
    }

    private func presetChip(days: Int) -> some View {
        presetChip(
            label: L10n.contentValidityDaysFormat(days),
            isSelected: validityDays == days
        ) {
            validityDays = days
        }
        .accessibilityIdentifier(String(format: "capture.validity.preset.%03d", days))
    }

    private func presetChip(
        label: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            HapticFeedback.selectionChanged()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                action()
            }
        } label: {
            Text(label)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(isSelected ? accentColor : .primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(chipBackground(isSelected: isSelected), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(isSelected ? accentColor : Color.clear, lineWidth: 1.5)
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func chipBackground(isSelected: Bool) -> Color {
        if isSelected {
            return accentColor.opacity(colorScheme == .dark ? 0.22 : 0.14)
        }
        return Color(.tertiarySystemGroupedBackground)
    }

    private var confirmButton: some View {
        Button {
            HapticFeedback.mediumImpact()
            onConfirm()
        } label: {
            Text(L10n.contentValidityConfirm)
        }
        .buttonStyle(PrimaryButtonStyle())
        .padding(.top, 4)
        .accessibilityIdentifier("capture.validity.confirm")
    }
}
