import Orion
import AnitimeC

class SBBacklightControllerHook: ClassHook<SBBacklightController> {

    func turnOnScreenFully(withBacklightSource arg1: Int64) {
        orig.turnOnScreenFully(withBacklightSource: arg1)
        
        if let aniTimeView = globalAniTimeView {
            aniTimeView.resumeTimer()
            aniTimeView.isHidden = false
        }
    }
}