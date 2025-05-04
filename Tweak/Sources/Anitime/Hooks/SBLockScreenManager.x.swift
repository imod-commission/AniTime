import Orion
import AniTimeC

class SBLockScreenManagerHook: ClassHook<SBLockScreenManager> {
    typealias Group = Main

    func lockUI(fromSource source: Int, withOptions options: Any?) {
        orig.lockUI(fromSource: source, withOptions: options)
        
        if globalLastLookEnabled { return }
        
        if let aniTimeView = globalAniTimeView, aniTimeView.isHidden == false {
            aniTimeView.stopTimer()
            aniTimeView.isHidden = true
        }
    }
}