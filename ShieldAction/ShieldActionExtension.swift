import ManagedSettings

/// Handles taps on the shield screen's buttons.
/// Both buttons simply close the blocked app — there is no "just 5 more
/// minutes" here on purpose.
final class ShieldActionExtension: ShieldActionDelegate {

    private func respond(_ action: ShieldAction,
                         _ completionHandler: @escaping (ShieldActionResponse) -> Void) {
        // iOS 26.4 added extra submenu actions that cannot be named at a
        // 17.0 deployment target, so anything that is not the primary
        // button falls through to leaving the shield up.
        switch action {
        case .primaryButtonPressed: completionHandler(.close)
        default:                    completionHandler(.defer)
        }
    }

    override func handle(action: ShieldAction,
                         for application: ApplicationToken,
                         completionHandler: @escaping (ShieldActionResponse) -> Void) {
        respond(action, completionHandler)
    }

    override func handle(action: ShieldAction,
                         for webDomain: WebDomainToken,
                         completionHandler: @escaping (ShieldActionResponse) -> Void) {
        respond(action, completionHandler)
    }

    override func handle(action: ShieldAction,
                         for category: ActivityCategoryToken,
                         completionHandler: @escaping (ShieldActionResponse) -> Void) {
        respond(action, completionHandler)
    }
}
