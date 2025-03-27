import SwiftUI
import libroot

struct RootView: View {
    @StateObject private var preferenceStorage = PreferenceStorage()
    
    var body: some View {
        ZStack(alignment: .top) {
            Form {
                generalSection
                customizationSection
                timeFormatSection
            }
        }
    }

    private var generalSection: some View {
        Section(header: Text("General")) {
            Toggle("Enabled", isOn: $preferenceStorage.enabled)
        }
    }

    private var customizationSection: some View {
        Section(header: Text("Customization")) {
            // picker between 3 options 
            Picker("Size", selection: $preferenceStorage.clockSize) {
                Text("Small").tag("small")
                Text("Compact").tag("compact")
                Text("Normal").tag("normal")
            }
            .pickerStyle(SegmentedPickerStyle())
            Toggle("Show seconds", isOn: $preferenceStorage.showSeconds)
            Toggle("Hide date", isOn: $preferenceStorage.hideDate)
        }
    }

    private var timeFormatSection: some View {
        Section(header: Text("Time Format")) {
            Picker("Time Format", selection: $preferenceStorage.timeFormat) {
                Text("System").tag(0)
                Text("12-hour").tag(1)
                Text("24-hour").tag(2)
            }
            .pickerStyle(SegmentedPickerStyle())
            
            if preferenceStorage.timeFormat == 0 {
                HStack {
                    Text("Current system format:")
                    Spacer()
                    Text(isSystem24Hour ? "24-hour" : "12-hour")
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    // Helper to check current system time format
    private var isSystem24Hour: Bool {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        
        let testDate = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: Date())!
        let timeString = formatter.string(from: testDate)
        
        return !(timeString.contains("AM") || timeString.contains("PM"))
    }
}
