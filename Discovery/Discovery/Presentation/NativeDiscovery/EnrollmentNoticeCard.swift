import SwiftUI
import Core
import Theme

/// Shown instead of the Enroll button when the learner can't enroll
/// (enrollment closed, or invite-only). A soft amber card with a (!) icon.
///
/// When `onHelp` is set, a (?) section is attached on the right of the card;
/// tapping it opens more information (e.g. "How to get an invite").
struct EnrollmentNoticeCard: View {

    let text: String
    var helpAccessibilityLabel: String?
    var isHelpLoading: Bool = false
    var onHelp: (() -> Void)?

    private let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
    private var borderColor: Color { Theme.Colors.warning.opacity(0.55) }

    var body: some View {
        HStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Image(systemName: "exclamationmark.circle.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Theme.Colors.warning)
                    .accessibilityHidden(true)
                Text(text)
                    .font(Theme.Fonts.bodyLarge)
                    .foregroundColor(Theme.Colors.textPrimary)
                    .lineSpacing(2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .accessibilityElement(children: .combine)

            if let onHelp {
                Rectangle()
                    .fill(borderColor)
                    .frame(width: 1)
                    .accessibilityHidden(true)

                Button(action: onHelp) {
                    ZStack {
                        if isHelpLoading {
                            ProgressBar(size: 20, lineWidth: 3)
                        } else {
                            Image(systemName: "questionmark.circle")
                                .font(.system(size: 22, weight: .medium))
                                .foregroundColor(Theme.Colors.accentColor)
                        }
                    }
                    .frame(width: 56)
                    .frame(maxHeight: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(isHelpLoading)
                .accessibilityLabel(helpAccessibilityLabel ?? "")
                .accessibilityAddTraits(.isButton)
                .accessibilityIdentifier("enrollment_notice_help_button")
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(minHeight: 52)
        .background(shape.fill(Theme.Colors.warning.opacity(0.12)))
        .overlay(shape.stroke(borderColor, lineWidth: 1))
        .clipShape(shape)
    }
}

#if DEBUG
struct EnrollmentNoticeCard_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            EnrollmentNoticeCard(
                text: "Enrollment in this course is by invitation only.",
                helpAccessibilityLabel: "How to get an invite",
                onHelp: {}
            )
            EnrollmentNoticeCard(
                text: "Enrollment in this course is by invitation only.",
                helpAccessibilityLabel: "How to get an invite",
                isHelpLoading: true,
                onHelp: {}
            )
            EnrollmentNoticeCard(text: "Enrollment date is over")
        }
        .padding(16)
    }
}
#endif
