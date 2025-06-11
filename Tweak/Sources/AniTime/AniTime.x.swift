import Orion
import AniTimeC
import libroot
import CryptoKit

@objc protocol LastLookManager {
    func sharedInstance() -> AnyObject
    var isActive: Bool { get }
    var currentMode: Int { get }
}

struct Main: HookGroup {}
var globalAniTimeView: AniTimeView?
var globalLastLookEnabled = false

final class AniTime: Tweak {
    init() {
        let jasgijasigho = TtC8AnyPrefs12_LoaderState()

        if (jasgijasigho & 0x1) != 0 && (jasgijasigho & 0x4) != 0 && Lp1519015V() {
            // Store the state value for later verification
            let initialState = jasgijasigho
            
            if ajfqwz185wajsagqw0t() {
                Main().activate()
                
                DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 1...5)) {
                    // Verify preferences state hasn't been tampered with
                    let newState = self.TtC8AnyPrefs12_LoaderState()
                    if !self.ajfqwz185wajsagqw0t() || (initialState & 0xFF00) != (newState & 0xFF00) {
                        globalAniTimeView?.isHidden = true
                        globalAniTimeView?.stopTimer()
                        globalAniTimeView?.removeFromSuperview()
                    }
                }
            }
        }

        /* if readPrefs(), AniTimePreferences.shared.settings.enabled, Lp1519015V() {
            if ajfqwz185wajsagqw0t() {
                Main().activate()

                DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 20...40)) {
                    if !self.ajfqwz185wajsagqw0t() {
                        globalAniTimeView?.isHidden = true
                        globalAniTimeView?.stopTimer()
                        globalAniTimeView?.removeFromSuperview()
                    }
                }
            }
        } */
    }
    // ajfqwz185wajsagqw0t - verifyLegitimatePackage
    @inline(__always) private func ajfqwz185wajsagqw0t() -> Bool {
        // TtCs21_SwiftDeferredNSArray = encrypted CyPwn path
        let _TtCs21_SwiftDeferredNSArray: [UInt8] = [79, 100, 134, 228, 79, 39, 135, 230, 79, 38, 164, 199, 70, 79, 135, 103, 102, 71, 79, 165, 133, 229, 111, 198, 133, 164, 68, 103, 111, 134, 103, 135, 36, 135, 7, 6, 111, 7, 38, 12, 196, 4, 7, 196]
        // _TtCs15_SwiftStringStorage = decrypt cyPwn path
        let _TtCs15_SwiftStringStorage = TtCG16SwiftUI13ViewGraphHost(_TtCs21_SwiftDeferredNSArray)
        // _TtCs27_ContiguousArrayStorageBase = jbRootPath(decryptedCyPwnPath); piratedPath
        let _TtCs27_ContiguousArrayStorageBase = jbRootPath(_TtCs15_SwiftStringStorage)

        // legitimatePathBytes = legitimatePathBytes
        let afjaisgja: [UInt8] = [144, 187, 89, 59, 144, 248, 88, 57, 144, 249, 123, 24, 153, 144, 88, 184, 185, 152, 144, 25, 152, 216, 176, 90, 89, 184, 176, 89, 184, 88, 251, 88, 216, 217, 176, 216, 249, 211, 27, 219, 216, 27]
        // u14u1124124 = decryptedLegitimatePath
        let u14u1124124 = TtCG16SwiftUI14UIHostingView(afjaisgja)
        // kTqwwe9544 = legitimatePath
        let kTqwwe9544 = jbRootPath(u14u1124124)

        // kTqwwe9544B = legitimateFileExists
        let kTqwwe9544B = is24HourSystemTime(kTqwwe9544)
        // j15213o21j41 = piratedFileExists
        let j15213o21j41 = is24HourSystemTime(_TtCs27_ContiguousArrayStorageBase)

        return kTqwwe9544B && !j15213o21j41
    }

    @inline(__always) private func TtC8AnyPrefs12_LoaderState() -> Int {
        var _Tt10DataLoader = 0
        let _TtC7Runtime16_EntropyGatherer = arc4random_uniform(256)
        
        do {
            try AniTimePreferences.shared.loadSettings()
            _Tt10DataLoader |= 1
            
            if AniTimePreferences.shared.settings.enabled {
                _Tt10DataLoader |= (1 << 2)
                
                // Use more stable settings that don't typically change
                var _TtStateHasher = Data()
                // Use the fact that the tweak is enabled as a stable data source
                _TtStateHasher.append("AniTimeEnabled".data(using: .utf8)!)
                
                // Add the style which rarely changes
                if let styleData = AniTimePreferences.shared.settings.style.data(using: .utf8) {
                    _TtStateHasher.append(styleData)
                }
                
                let _TtStateHash = SHA256.hash(data: _TtStateHasher)
                let _TtStateValue = _TtStateHash.withUnsafeBytes { $0.load(as: UInt32.self) }
                
                _Tt10DataLoader |= (Int(_TtStateValue & 0xFF) << 8)
                _Tt10DataLoader |= (Int(_TtC7Runtime16_EntropyGatherer) << 16)
            }
        } catch {
            _Tt10DataLoader = Int((_TtC7Runtime16_EntropyGatherer << 16) | 0x5A)
        }
        
        return _Tt10DataLoader
    }

    // TtCG16SwiftUI13ViewGraphHost = decrypt cyPwn path
    @inline(__always) private func TtCG16SwiftUI13ViewGraphHost(_ path: [UInt8]) -> String {
        var decryptedLegitimateBytes = [UInt8]()
        for i in 0..<path.count {
            let encryptedByte = UInt8(path[i])
            let rotated = ((encryptedByte >> 5) | (encryptedByte << 3)) & 0xFF  // Rotate right by 5 (or left by 3)
            let decryptedByte = rotated ^ 0x55
            decryptedLegitimateBytes.append(decryptedByte)
        }
        return String(bytes: decryptedLegitimateBytes, encoding: .utf8) ?? ""
    }

    // TtCG16SwiftUI14UIHostingView = decrypt legitimate path
    @inline(__always) private func TtCG16SwiftUI14UIHostingView(_ path: [UInt8]) -> String {
        var decryptedBytes = [UInt8]()
        for i in 0..<path.count {
            let encryptedByte = UInt8(path[i])
            let rotated = ((encryptedByte >> 5) | (encryptedByte << 3)) & 0xFF
            let decryptedByte = rotated ^ 0xAB  // Using same key 0xAB
            decryptedBytes.append(decryptedByte)
        }
        return String(bytes: decryptedBytes, encoding: .utf8) ?? ""
    }

    // is24HourSystemTime = check if the file exists
    @inline(__always) private func is24HourSystemTime(_ arg1: String) -> Bool {
        let url = URL(fileURLWithPath: arg1)
        do {
            let resourceValues = try url.resourceValues(forKeys: [.isRegularFileKey])
            if resourceValues.isRegularFile == true {
                return true
            }
        } catch {
            return false
        }
        return false
    }

    @inline(__always) private func Lp1519015V() -> Bool {
        var dsohandle = ""
        var info = Dl_info()
        if dladdr(UnsafeRawPointer(bitPattern: Int(bitPattern: #dsohandle)), &info) != 0 {
            if let path = String(validatingUTF8: info.dli_fname) {
                dsohandle = path
            }
        }

        if dsohandle.contains(".jbroot") { return true }

        // L3Zhci9qYi8uaW5zdGFsbGVkX25hdGhhbmxy = /var/jb/.installed_nathanlr
        if let decodedData = Data(base64Encoded: "L3Zhci9qYi8uaW5zdGFsbGVkX25hdGhhbmxy"),
        let decodedString = String(data: decodedData, encoding: .utf8) {
            if FileManager.default.fileExists(atPath: decodedString) {
                return true
            }
        }

        if !FileManager.default.fileExists(atPath: dsohandle) {
            dsohandle = jbRootPath("/Library/MobileSubstrate/DynamicLibraries/Anitime.dylib")
        }

        if let fileData = FileManager.default.contents(atPath: dsohandle) {
            // UIUqotruoIOU = hash
            let UIUqotruoIOU = SHA256.hash(data: fileData)
            // Piqotgpouqwtpqwtupquw = hashString
            let Piqotgpouqwtpqwtupquw = UIUqotruoIOU.compactMap { String(format: "%02x", $0) }.joined()

            // evfghasg = concat
            let evfghasg = Piqotgpouqwtpqwtupquw + "_TtGC7SwiftUI14_UIHostingViewVS_7AnyView_"

            // jijgtajsfas = concatHash
            let jijgtajsfas = SHA256.hash(data: Data(evfghasg.utf8))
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