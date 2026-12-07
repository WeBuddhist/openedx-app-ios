import SwiftUI
import Core
import Theme

/// Shown instead of the Enroll button when the learner can't enroll
/// (enrollment not open yet, closed, or invite-only). Matches the website:
/// a light grey card with an amber icon.
///
/// When `onHelp` is set, a separate square (?) card sits to the right;
/// tapping it opens more information (e.g. "How to get an invite").
struct EnrollmentNoticeCard: View {

    let text: String
    var systemImage: String = "exclamationmark.octagon"
    var helpAccessibilityLabel: String?
    var isHelpLoading: Bool = false
    var onHelp: (() -> Void)?

    var body: some View {
        HStack(spacing: 12) {
            HStack(alignment: .center, spacing: 14) {
                Image(systemName: systemImage)
                    .font(.system(size: 20))
                    .foregroundColor(Theme.Colors.warning)
                    .accessibilityHidden(true)
                Text(text)
                    .font(Theme.Fonts.bodyLarge)
                    .foregroundColor(Theme.Colors.textSecondaryDark)
                    .lineSpacing(2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .modifier(NoticeCardBackground())
            .accessibilityElement(children: .combine)

            if let onHelp {
                Button(action: onHelp) {
                    ZStack {
                        if isHelpLoading {
                            ProgressBar(size: 20, lineWidth: 3)
                        } else {
                            Image(systemName: "questionmark.circle")
                                .font(.system(size: 22))
                                .foregroundColor(Theme.Colors.warning)
                        }
                    }
                    .frame(width: 64)
                    .frame(maxHeight: .infinity)
                    .modifier(NoticeCardBackground())
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(isHelpLoading)
                .accessibilityLabel(helpAccessibilityLabel ?? "")
                .accessibilityIdentifier("enrollment_notice_help_button")
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Light grey fill with a thin grey border, like the website's notice cards.
private struct NoticeCardBackground: ViewModifier {
    private let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)

    private static let fill = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(Theme.Colors.cardViewBackground)
            : UIColor(red: 0.969, green: 0.973, blue: 0.980, alpha: 1) // #F7F8FA
    })

    func body(content: Content) -> some View {
        content
            .background(shape.fill(Self.fill))
            .overlay(shape.stroke(Theme.Colors.cardViewStroke, lineWidth: 1))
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
            EnrollmentNoticeCard(text: "Enrollment in this course opens on 15 January 2027.", systemImage: "calendar")
            EnrollmentNoticeCard(text: "You cannot enroll in this course because the enrollment date is over.")
        }
        .padding(16)
    }
}
#endif
