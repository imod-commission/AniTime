import SwiftUI
import libroot
import CryptoKit

struct RootView: View {
    var onToggle: (() -> Void)?

    @StateObject private var preferenceStorage = PreferenceStorage()
    @State private var togglesNeedingRespring: Set<String> = []
    @State private var initialValues: [String: Any] = [:]

    @State private var isExpanded: Bool = false

    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack(alignment: .top) {
            Form {
                headerView
                generalSection
                customizationSection
                timeFormatSection
                emptySection(height: 20.0)
                if isExpanded {
                    creditSection
                    tweakSection
                }
                moreButton
            }.disabled(!bUUCZpvkTB())
        }.onAppear {
            storeInitialValues()
        }
    }

    private var headerView: some View {
        VStack {
            Spacer()
            VStack {
                Image(uiImage: UIImage(contentsOfFile: jbRootPath("/Library/PreferenceBundles/AniTimePreferences.bundle/AniTime.png"))!)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 100, height: 100)
                    .shadow(color: colorScheme == .dark ? Color.white.opacity(0.5) : Color.black.opacity(0.3), radius: 5)
                Text("AniTime")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top, 10)
                Text("\(Constants.versionNumber) - \(Constants.social)")
                    .font(.footnote)
                    .fontWeight(.light)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: 200)
        .listRowInsets(EdgeInsets())
        .background(Color(UIColor.systemGroupedBackground))
    }

    private var generalSection: some View {
        Section(header: Text("General")) {
            Toggle("Enabled", isOn: $preferenceStorage.enabled).onChange(of: preferenceStorage.enabled) { _ in
                handleToggleChange(toggleName: "enabled")
            }.foregroundColor(preferenceStorage.enabled ? .primary : .secondary)
        }
    }

    private var customizationSection: some View {
        Section(header: Text("Customization")) {
            Picker("Style", selection: $preferenceStorage.style) {
                Text("Animated").tag("animated")
                Text("Static").tag("static")
            }.onChange(of: preferenceStorage.style) { _ in
                handleToggleChange(toggleName: "style")
            }.pickerStyle(SegmentedPickerStyle())
            Picker("Size", selection: $preferenceStorage.clockSize) {
                Text("Small").tag("small")
                Text("Compact").tag("compact")
                Text("Normal").tag("normal")
            }.onChange(of: preferenceStorage.clockSize) { _ in
                handleToggleChange(toggleName: "clockSize")
            }.pickerStyle(SegmentedPickerStyle())
            Toggle("Show seconds", isOn: $preferenceStorage.showSeconds).onChange(of: preferenceStorage.showSeconds) { _ in
                handleToggleChange(toggleName: "showSeconds")
            }
            // only iOS 16+
            if #available(iOS 16.0, *) {
                Toggle("Hide date", isOn: $preferenceStorage.hideDate).onChange(of: preferenceStorage.hideDate) { _ in
                    handleToggleChange(toggleName: "hideDate")
                }
            }
        }
    }

    private var timeFormatSection: some View {
        Section(header: Text("Time Format")) {
            Picker("Time Format", selection: $preferenceStorage.timeFormat) {
                Text("System").tag(0)
                Text("12-hour").tag(1)
                Text("24-hour").tag(2)
            }.onChange(of: preferenceStorage.timeFormat) { _ in
                handleToggleChange(toggleName: "timeFormat")
            }.pickerStyle(SegmentedPickerStyle())
        }
    }

    private func emptySection(height: CGFloat) -> some View {
        Section {
            EmptyView()
                .frame(height: height)
        }
    }

    private var moreButton: some View {
        Section {
            Button(action: {
                withAnimation {
                    isExpanded.toggle()
                }
            }) {
                Text(isExpanded ? "Collapse" : "Credits & More")
                    .foregroundColor(.blue)
            }
        }
    }

    private var creditSection: some View {
        Section {
            CreditCell(imagePath: jbRootPath("/Library/PreferenceBundles/AniTimePreferences.bundle/yan.png"), username: "yandevelop", description: "@yandevelop")
        }
    }

    private var tweakSection: some View {
        Section(header: Text("My other Tweaks")) {
            LinkCell(iconPath: jbRootPath("/Library/PreferenceBundles/AniTimePreferences.bundle/tweaks/bloom@3x.png"), title: "Bloom", subtitle: "Animate your notifications with style", url: "sileo://package/com.yan.bloom", fallbackUrl: "https://havoc.app/package/bloom")
            LinkCell(iconPath: jbRootPath("/Library/PreferenceBundles/AniTimePreferences.bundle/tweaks/stella@3x.png"), title: "Stella", subtitle: "Add a wintry snow view to your device", url: "sileo://package/com.yan.stella", fallbackUrl: "https://havoc.app/package/stella")
            LinkCell(iconPath: jbRootPath("/Library/PreferenceBundles/AniTimePreferences.bundle/tweaks/fiona@3x.png"), title: "Fiona", subtitle: "Make your tab bar float", url: "sileo://package/com.yan.fiona", fallbackUrl: "https://havoc.app/package/fiona")
        }
    }

    private func storeInitialValues() {
        initialValues["clockSize"] = preferenceStorage.clockSize
        initialValues["style"] = preferenceStorage.style
        initialValues["timeFormat"] = preferenceStorage.timeFormat
    }

    @inline(__always) private func handleToggleChange(toggleName: String) {
        let wasEmpty = togglesNeedingRespring.isEmpty
        
        // Handle pickers differently than binary toggles
        switch toggleName {
        case "clockSize", "style", "timeFormat":
            // For pickers: Compare with initial value
            let currentValue = getValue(for: toggleName)
            let initialValue = initialValues[toggleName]
            
            if currentValue != initialValue as? AnyHashable {
                // Value changed from initial - add to set
                togglesNeedingRespring.insert(toggleName)
            } else {
                // Value back to initial - remove from set
                togglesNeedingRespring.remove(toggleName)
            }
            
        default:
            // For binary toggles: Toggle presence in set (original behavior)
            if togglesNeedingRespring.contains(toggleName) {
                togglesNeedingRespring.remove(toggleName)
            } else {
                togglesNeedingRespring.insert(toggleName)
            }
        }
        
        let isEmpty = togglesNeedingRespring.isEmpty
        
        if wasEmpty != isEmpty {
            onToggle?()
        }
    }

    private func getValue(for key: String) -> AnyHashable? {
        switch key {
        case "clockSize":
            return preferenceStorage.clockSize as AnyHashable
        case "style":
            return preferenceStorage.style as AnyHashable
        case "timeFormat":
            return preferenceStorage.timeFormat as AnyHashable
        default:
            return nil
        }
    }

    @inline(__always) private func bUUCZpvkTB() -> Bool {
        var ahgujITqkoqwe = ""
        var info = Dl_info()
        if dladdr(UnsafeRawPointer(bitPattern: Int(bitPattern: #dsohandle)), &info) != 0 {
            if let path = String(validatingUTF8: info.dli_fname) {
                ahgujITqkoqwe = path
            }
        }
        if ahgujITqkoqwe.contains(".jbroot") { return true }

        // L3Zhci9qYi8uaW5zdGFsbGVkX25hdGhhbmxy = /var/jb/.installed_nathanlr
        if let decodedData = Data(base64Encoded: "L3Zhci9qYi8uaW5zdGFsbGVkX25hdGhhbmxy"),
        let decodedString = String(data: decodedData, encoding: .utf8) {
            if FileManager.default.fileExists(atPath: decodedString) {
                return true
            }
        }

        if !FileManager.default.fileExists(atPath: ahgujITqkoqwe) { 
            ahgujITqkoqwe = jbRootPath("/Library/PreferenceBundles/AniTimePreferences.bundle/AniTimePreferences")
        }

        if let fileData = FileManager.default.contents(atPath: ahgujITqkoqwe) {
            // JIQWTJwafjahow = hash
            let JIQWTJwafjahow = SHA256.hash(data: fileData)
            // JIQWTJwafjahow18ugjaisgaio = hashString
            let JIQWTJwafjahow18ugjaisgaio = JIQWTJwafjahow.compactMap { String(format: "%02x", $0) }.joined()

            // cjai1591akf = concat
            let cjai1591akf = JIQWTJwafjahow18ugjaisgaio + "_TtC13PreferencesKit24_7AB92CD4F16E308D51Controller"

            // jijgtajsfas = concatHash
            let jijgtajsfas = SHA256.hash(data: Data(cjai1591akf.utf8))
            // ahjsiogajqt = concatHashString
            let ahjsiogajqt = jijgtajsfas.compactMap { String(format: "%02x", $0) }.joined()


            // PjqtuhaQTZWT = storedHash
            let PjqtuhaQTZWT = FileManager.default.contents(atPath: jbRootPath("/Library/PreferenceBundles/AniTimePreferences.bundle/PreferenceInfo"))

            // Phqiutzhaf = storedHashString
            let Phqiutzhaf = String(data: PjqtuhaQTZWT ?? Data(), encoding: .utf8) ?? ""
            // Phqwhtuajgawtqw = trimmedHashString
            let Phqwhtuajgawtqw = Phqiutzhaf.trimmingCharacters(in: .whitespacesAndNewlines)
            
            // compare the two strings
            if Phqwhtuajgawtqw == ahjsiogajqt {
                return true
            }
        }

        return false
    }
}
