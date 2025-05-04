import Orion
import AniTimeC

class SBBacklightControllerHook: ClassHook<SBBacklightController> {

    func turnOnScreenFully(withBacklightSource arg1: Int64) {
        orig.turnOnScreenFully(withBacklightSource: arg1)
        
        if let aniTimeView = globalAniTimeView, aniTimeView.isHidden {
            aniTimeView.resumeTimer()
            aniTimeView.isHidden = false
        }
    }
}