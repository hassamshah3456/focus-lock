import SwiftUI

enum Theme {
    static let bg       = Color(red: 0.05, green: 0.05, blue: 0.07)
    static let card     = Color(red: 0.11, green: 0.11, blue: 0.14)
    static let accent   = Color(red: 1.00, green: 0.72, blue: 0.30)
    static let danger   = Color(red: 0.95, green: 0.40, blue: 0.38)
    static let subtle   = Color.white.opacity(0.55)
}

/// Standard padded card used throughout the app.
struct Card<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

extension View {
    func screenBackground() -> some View {
        self.background(Theme.bg.ignoresSafeArea())
    }
}
