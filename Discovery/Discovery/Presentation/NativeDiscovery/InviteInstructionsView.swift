import SwiftUI
import Core
import Theme

/// "How to get an invite" popup for invite-only courses.
/// Shows the partner's instructions (HTML from the server) with tappable links,
/// or a default message when there are none.
struct InviteInstructionsView: View {

    let onDismiss: () -> Void

    private let message: AttributedString

    /// - Parameter message: The partner's instructions, already parsed with
    ///   `attributedText(fromHTML:)`; `nil` shows a default message.
    init(message: AttributedString?, onDismiss: @escaping () -> Void) {
        self.onDismiss = onDismiss
        self.message = message
            ?? AttributedString(DiscoveryLocalization.Details.InviteOnly.defaultInstructions)
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    Image(systemName: "envelope.open.fill")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Theme.Colors.accentColor)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Theme.Colors.accentColor.opacity(0.12)))
                        .accessibilityHidden(true)
                    Spacer()
                    Button(action: onDismiss) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Theme.Colors.textSecondaryDark)
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(Theme.Colors.textSecondaryDark.opacity(0.08)))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(CoreLocalization.close)
                    .accessibilityIdentifier("invite_instructions_dismiss_button")
                }

                Text(DiscoveryLocalization.Details.InviteOnly.howToGetInvite)
                    .font(Theme.Fonts.titleLarge)
                    .foregroundColor(Theme.Colors.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 16)

                ScrollView {
                    Text(message)
                        .font(Theme.Fonts.bodyLarge)
                        .foregroundColor(Theme.Colors.textSecondaryDark)
                        .tint(Theme.Colors.accentColor)
                        .multilineTextAlignment(.leading)
                        .lineSpacing(5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityIdentifier("invite_instructions_text")
                }
                .frame(maxHeight: 320)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)

                StyledButton(DiscoveryLocalization.Details.InviteOnly.gotIt, action: onDismiss)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 24)
                    .accessibilityIdentifier("invite_instructions_got_it_button")
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Theme.Colors.background)
                    .shadow(color: .black.opacity(0.18), radius: 24, x: 0, y: 8)
            )
            .padding(.horizontal, 24)
            .frame(maxWidth: 480)
            .accessibilityAddTraits(.isModal)
        }
    }

    /// Turns the server's HTML into plain text, keeping only http(s) and mailto links
    /// so they can be tapped. Fonts and colours come from the app theme, not the HTML.
    static func attributedText(fromHTML html: String) -> AttributedString? {
        guard let data = html.data(using: .utf8),
              let parsed = try? NSAttributedString(
                data: data,
                options: [
                    .documentType: NSAttributedString.DocumentType.html,
                    .characterEncoding: String.Encoding.utf8.rawValue
                ],
                documentAttributes: nil
              ) else {
            return nil
        }

        var result = AttributedString()
        parsed.enumerateAttribute(
            .link,
            in: NSRange(location: 0, length: parsed.length)
        ) { value, range, _ in
            let text = parsed.attributedSubstring(from: range).string
            var part = AttributedString(text)
            let url = (value as? URL) ?? (value as? String).flatMap(URL.init(string:))
            if let url, ["http", "https", "mailto"].contains(url.scheme?.lowercased() ?? "") {
                // A bare link (its text is the address itself) reads better without
                // "https://www." and the trailing slash; it still opens the full address.
                if isBareLink(text: text, url: url) {
                    part = AttributedString(shortDisplay(of: text))
                }
                part.link = url
                part.underlineStyle = .single
            }
            result += part
        }

        while let first = result.characters.first, first.isWhitespace {
            result.characters.removeFirst()
        }
        while let last = result.characters.last, last.isWhitespace {
            result.characters.removeLast()
        }
        return result.characters.isEmpty ? nil : result
    }

    private static func isBareLink(text: String, url: URL) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard url.scheme?.lowercased() != "mailto" else { return false }
        return shortDisplay(of: trimmed) == shortDisplay(of: url.absoluteString)
    }

    /// "https://www.palpung.org/english/" -> "palpung.org/english"
    private static func shortDisplay(of address: String) -> String {
        var text = address.trimmingCharacters(in: .whitespacesAndNewlines)
        for prefix in ["https://", "http://"] where text.lowercased().hasPrefix(prefix) {
            text.removeFirst(prefix.count)
        }
        if text.lowercased().hasPrefix("www.") {
            text.removeFirst(4)
        }
        while text.hasSuffix("/") {
            text.removeLast()
        }
        return text
    }
}

#if DEBUG
struct InviteInstructionsView_Previews: PreviewProvider {
    static var previews: some View {
        InviteInstructionsView(
            message: InviteInstructionsView.attributedText(
                fromHTML: "<p>To join these online courses, you need to attend the course in person "
                + "first. For all available courses, see "
                + "<a href=\"https://palpung.org/english/pspc/default.asp\">palpung.org</a>.</p>"
            ),
            onDismiss: {}
        )
        InviteInstructionsView(message: nil, onDismiss: {})
            .previewDisplayName("Default message")
    }
}
#endif
