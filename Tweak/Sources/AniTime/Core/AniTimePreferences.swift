import Foundation
import libroot

/// Manages preferences for the Ani Clock tweak
final class AniTimePreferences {
    static let shared = AniTimePreferences()
    private(set) var settings: AniClockSettings
    private let preferencesFilePath: String
    
    private init() {
        preferencesFilePath = jbRootPath("/var/mobile/Library/Preferences/com.yan.anitime.prefs.plist")
        settings = AniClockSettings()

        do {
            try loadSettings()
        } catch {
            NSLog("[Ani] Failed to load preferences: \(error)")
        }
    }
    
    func loadSettings() throws {
        let fileManager = FileManager.default
        
        guard fileManager.fileExists(atPath: preferencesFilePath),
              let data = fileManager.contents(atPath: preferencesFilePath) else {
            settings = AniClockSettings()
            return
        }
        
        do {
            settings = try PropertyListDecoder().decode(AniClockSettings.self, from: data)
        } catch {
            NSLog("[Ani] Error decoding preferences: \(error)")
            settings = AniClockSettings()
            
            try? fileManager.copyItem(
                at: URL(fileURLWithPath: preferencesFilePath), 
                to: URL(fileURLWithPath: "\(preferencesFilePath).bak")
            )
        }
    }
    
    func saveSettings() throws {
        let encoder = PropertyListEncoder()
        encoder.outputFormat = .xml
        
        let data = try encoder.encode(settings)
        
        let fileURL = URL(fileURLWithPath: preferencesFilePath)
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        
        try data.write(to: fileURL, options: .atomic)
    }
}

final class AniClockSettings: Codable {
    enum TimeFormat: Int, Codable {
        case system = 0  // Use iOS system setting
        case twelveHour = 1
        case twentyFourHour = 2
        
        // Helper to get current system time format
        static var currentSystemFormat: TimeFormat {
            let formatter = DateFormatter()
            formatter.locale = Locale.current
            formatter.dateStyle = .none
            formatter.timeStyle = .short
            
            // Check if formatter string for noon contains "PM" to determine 12h vs 24h
            let testDate = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: Date())!
            let timeString = formatter.string(from: testDate)
            
            return timeString.contains("PM") || timeString.contains("AM") ? .twelveHour : .twentyFourHour
        }
    }

    var enabled: Bool = true
    var clockSize: ClockSize = .normal
    var showSeconds: Bool = false
    var hideDate: Bool = false
    var timeFormat: TimeFormat = .system
    var style: String = "animated"
    
    init() { }
    
    private enum CodingKeys: String, CodingKey {
        case enabled, clockSize, showSeconds, hideDate, timeFormat, style
    }
    
    /// Custom decoder implementation for backward compatibility
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // Decode with default values if keys don't exist
        enabled = try container.decodeIfPresent(Bool.self, forKey: .enabled) ?? true
        clockSize = try container.decodeIfPresent(ClockSize.self, forKey: .clockSize) ?? .normal
        showSeconds = try container.decodeIfPresent(Bool.self, forKey: .showSeconds) ?? false
        hideDate = try container.decodeIfPresent(Bool.self, forKey: .hideDate) ?? false
        timeFormat = try container.decodeIfPresent(TimeFormat.self, forKey: .timeFormat) ?? .system
        style = try container.decodeIfPresent(String.self, forKey: .style) ?? "animated"
    }

    var shouldUse24HourFormat: Bool {
        switch timeFormat {
            case .system:
                return TimeFormat.currentSystemFormat == .twentyFourHour
            case .twelveHour:
                return false
            case .twentyFourHour:
                return true
        }
    }
}