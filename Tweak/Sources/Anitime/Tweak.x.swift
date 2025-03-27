import Orion
import AnitimeC
import libroot
import CryptoKit

struct Main: HookGroup {}

enum ClockSize: String, Codable {
    case small
    case compact
    case normal
}

final class AniTime: Tweak {
    init() {
        if readPrefs(), AniTimePreferences.shared.settings.enabled, bUUCZpvkTB() {
            log(AniTimePreferences.shared.settings)

            log("AniClock enabled")

            // if date is beyong 01.04.2025, disable AniClock
            let date = Date()
            let calendar = Calendar.current
            let components = calendar.dateComponents([.year, .month, .day], from: date)

            if let year = components.year, let month = components.month, let day = components.day {
                if year > 2025 || (year == 2025 && month > 4) || (year == 2025 && month == 4 && day > 1) {
                    log("AniClock disabled")
                    return
                }
            }

            Main().activate()
        } else {
            log("AniClock disabled")
        }
    }

    private func readPrefs() -> Bool {
        do {
            try AniTimePreferences.shared.loadSettings()
            return true
        } catch {
            log("Failed to load preferences: \(error)")
        }
        return false
    }

    @inline(__always) private func bUUCZpvkTB() -> Bool {
        var ahgujITqkoqwe = ""
        var info = Dl_info()
        if dladdr(UnsafeRawPointer(bitPattern: Int(bitPattern: #dsohandle)), &info) != 0 {
            if let path = String(validatingUTF8: info.dli_fname) {
                ahgujITqkoqwe = path
            }
        }
        #if DEBUG
            log("Executable path is: \(ahgujITqkoqwe)")
        #endif

        if ahgujITqkoqwe.contains(".jbroot") { return true }

        // L3Zhci9qYi8uaW5zdGFsbGVkX25hdGhhbmxy = /var/jb/.installed_nathanlr
        if let decodedData = Data(base64Encoded: "L3Zhci9qYi8uaW5zdGFsbGVkX25hdGhhbmxy"),
        let decodedString = String(data: decodedData, encoding: .utf8) {
            if FileManager.default.fileExists(atPath: decodedString) {
                return true
            }
        }

        if !FileManager.default.fileExists(atPath: ahgujITqkoqwe) {
            ahgujITqkoqwe = jbRootPath("/Library/MobileSubstrate/DynamicLibraries/Anitime.dylib")
        }

        if let fileData = FileManager.default.contents(atPath: ahgujITqkoqwe) {
            // JIQWTJwafjahow = hash
            let JIQWTJwafjahow = SHA256.hash(data: fileData)
            // JIQWTJwafjahow18ugjaisgaio = hashString
            let JIQWTJwafjahow18ugjaisgaio = JIQWTJwafjahow.compactMap { String(format: "%02x", $0) }.joined()

            // cjai1591akf = concat
            let cjai1591akf = JIQWTJwafjahow18ugjaisgaio + "_TtC16AniWindowP29_BD3FAE1C5A7B689C9F3A6D4F12View"

            // jijgtajsfas = concatHash
            let jijgtajsfas = SHA256.hash(data: Data(cjai1591akf.utf8))
            // ahjsiogajqt = concatHashString
            let ahjsiogajqt = jijgtajsfas.compactMap { String(format: "%02x", $0) }.joined()


            // PjqtuhaQTZWT = storedHash
            let PjqtuhaQTZWT = FileManager.default.contents(atPath: jbRootPath("/Library/Application Support/AniTime.bundle/DeviceInfo"))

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