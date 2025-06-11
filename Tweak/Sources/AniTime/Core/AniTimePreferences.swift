import Foundation
import libroot

/// Manages preferences for the Ani Clock tweak
final class AniTimePreferences {
    static let shared = AniTimePreferences()
    private(set) var settings: AniTimeSettings
    private let preferencesFilePath: String
    
    private init() {
        preferencesFilePath = jbRootPath("/var/mobile/Library/Preferences/com.yan.anitime.prefs.plist")
        settings = AniTimeSettings()

        do {
            try loadSettings()
        } catch {
            #if DEBUG
            log("[Ani] Failed to load preferences: \(error)")
            #endif
        }
    }
    
    func loadSettings() throws {
        let fileManager = FileManager.default
        
        guard fileManager.fileExists(atPath: preferencesFilePath),
              let data = fileManager.contents(atPath: preferencesFilePath) else {
            settings = AniTimeSettings()
            return
        }
        
        do {
            settings = try PropertyListDecoder().decode(AniTimeSettings.self, from: data)
        } catch {
            settings = AniTimeSettings()
            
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

final class AniTimeSettings: Codable {
     enum SpacingOption: String, Codable, CaseIterable {
        case veryTight = "veryTight"
        case tight = "tight"
        case normal = "normal"
        case wide = "wide"
        
        var spacingFactor: CGFloat {
            switch self {
            case .veryTight: return 0.5  // 50% tighter
            case .tight:     return 0.7  // 30% tighter
            case .normal:    return 0.9  // 10% tighter
            case .wide:      return 1.1  // 10% wider
            }
        }
        
        // For UI display
        var displayName: String {
            switch self {
            case .veryTight: return "Very Tight"
            case .tight:     return "Tight"
            case .normal:    return "Normal"
            case .wide:      return "Wide"
            }
        }
    }

    enum TimeFormat: Int, Codable {
        case system = 0 
        case twelveHour = 1
        case twentyFourHour = 2
        
        static var currentSystemFormat: TimeFormat {
            let formatter = DateFormatter()
            formatter.locale = Locale.current
            formatter.dateStyle = .none
            formatter.timeStyle = .short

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
    var spacing: SpacingOption = .tight

    var colorTint: Bool = false
    var colorTintColor: String = "#F779C6"
    
    init() { }
    
    private enum CodingKeys: String, CodingKey {
        case enabled, clockSize, showSeconds, hideDate, timeFormat, style, spacing, colorTint, colorTintColor
    }
    
    /// Custom decoder implementation for backward compatibility
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // Decode with default values if keys don't exist
        enabled = try container.decodeIfPresent(Bool.self, forKey: .enabled) ?? true
        clockSize = try container.decodeIfPresent(ClockSize.self, forKey: .clockSize) ?? .compact
        showSeconds = try container.decodeIfPresent(Bool.self, forKey: .showSeconds) ?? false
        hideDate = try container.decodeIfPresent(Bool.self, forKey: .hideDate) ?? false
        timeFormat = try container.decodeIfPresent(TimeFormat.self, forKey: .timeFormat) ?? .system
        style = try container.decodeIfPresent(String.self, forKey: .style) ?? "animated"

        colorTint = try container.decodeIfPresent(Bool.self, forKey: .colorTint) ?? false
        colorTintColor = try container.decodeIfPresent(String.self, forKey: .colorTintColor) ?? "#FFFFFF"
        
        if let spacingString = try container.decodeIfPresent(String.self, forKey: .spacing),
           let spacingOption = SpacingOption(rawValue: spacingString) {
            spacing = spacingOption
        } else {
            spacing = .tight // Default value
        }
    }
}