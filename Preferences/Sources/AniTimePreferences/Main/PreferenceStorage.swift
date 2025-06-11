import Foundation
import Comet
import libroot

// MARK: - Internal

final class PreferenceStorage: ObservableObject {
    private static let registry: String = jbRootPath("/var/mobile/Library/Preferences/com.yan.anitime.prefs.plist")

    @Published(key: "enabled", registry: registry) var enabled = true
    @Published(key: "clockSize", registry: registry) var clockSize = "normal"
    @Published(key: "showSeconds", registry: registry) var showSeconds = false
    @Published(key: "hideDate", registry: registry) var hideDate = false
    @Published(key: "timeFormat", registry: registry) var timeFormat = 0
    @Published(key: "style", registry: registry) var style = "animated"
    @Published(key: "spacing", registry: registry) var spacing = "tight"
    
    @Published(key: "colorTint", registry: registry) var colorTint = false
    @Published(key: "colorTintColor", registry: registry) var colorTintColor = "#F779C6"
}
