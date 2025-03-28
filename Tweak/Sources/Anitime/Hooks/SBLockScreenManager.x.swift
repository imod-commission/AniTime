import Orion
import AniTimeC

class SBLockScreenManagerHook: ClassHook<SBLockScreenManager> {
    typealias Group = Main

    func lockUI(fromSource source: Int, withOptions options: Any?) {
        orig.lockUI(fromSource: source, withOptions: options)
        
        if let aniTimeView = globalAniTimeView {
            aniTimeView.stopTimer()
            aniTimeView.isHidden = true
        }
    }
}