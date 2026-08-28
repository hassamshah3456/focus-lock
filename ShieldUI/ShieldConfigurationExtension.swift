import ManagedSettings
import ManagedSettingsUI
import UIKit

/// Draws the screen the user hits instead of the blocked app.
final class ShieldConfigurationExtension: ShieldConfigurationDataSource {

    private var shield: ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: UIColor(red: 0.05, green: 0.05, blue: 0.07, alpha: 0.92),
            icon: UIImage(systemName: "moon.stars.fill"),
            title: .init(text: "Not right now", color: .white),
            subtitle: .init(text: subtitleText, color: UIColor.white.withAlphaComponent(0.65)),
            primaryButtonLabel: .init(text: "Back to what I was doing", color: .black),
            primaryButtonBackgroundColor: UIColor(red: 1.0, green: 0.72, blue: 0.30, alpha: 1.0)
        )
    }

    /// Tells the user how long is left rather than just refusing.
    private var subtitleText: String {
        guard let end = SharedState.sessionEnd, end > Date() else {
            return "Focus Lock is holding this app shut."
        }
        let minutes = Int(end.timeIntervalSinceNow / 60) + 1
        return minutes <= 1
            ? "Less than a minute left of your focus session."
            : "\(minutes) minutes left of your focus session."
    }

    override func configuration(shielding application: Application) -> ShieldConfiguration { shield }

    override func configuration(shielding application: Application,
                                in category: ActivityCategory) -> ShieldConfiguration { shield }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration { shield }

    override func configuration(shielding webDomain: WebDomain,
                                in category: ActivityCategory) -> ShieldConfiguration { shield }
}
