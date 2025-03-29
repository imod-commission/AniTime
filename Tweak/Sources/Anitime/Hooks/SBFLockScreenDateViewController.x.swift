import Orion
import AniTimeC

var globalAniTimeView: AniTimeView?

class SBFLockScreenDateViewControllerHook: ClassHook<SBFLockScreenDateViewController> {
    typealias Group = Main

    @Property(.nonatomic, .retain) var aniTimeView: AniTimeView? = nil

    func viewWillAppear(_ animated: Bool) {
        orig.viewWillAppear(animated)

        // return if aniTimeView already exists
        guard aniTimeView == nil else { 
            //log("AniTimeView already exists")
            aniTimeView?.resumeTimer()
            aniTimeView?.isHidden = false
            return 
        }
        
        if #available(iOS 16, *), let prominentDisplayView = target.view.subviews.first, prominentDisplayView.isKind(of: NSClassFromString("CSProminentDisplayView")!) {
            guard let effectView = prominentDisplayView.subviews.first(where: {
                $0.isKind(of: NSClassFromString("BSUIVibrancyEffectView")!)
            }) ?? (prominentDisplayView.subviews.count > 1 ? prominentDisplayView.subviews[1] : nil) else {
                //log("Could not find BSUIVibrancyEffectView")
                return
            }

            guard let containerView = effectView.subviews.first, let timeView = containerView.subviews.first(where: {
                $0.isKind(of: NSClassFromString("CSProminentTimeView")!)
            }) else {
                //log("Could not find CSProminentTimeView")
                return
            }

            var frame = timeView.frame

            // remove timeView from view
            timeView.removeFromSuperview()

            frame.origin.y += 3
            let convertedFrame = containerView.convert(frame, to: prominentDisplayView)

            let aniTimeView = AniTimeView(frame: convertedFrame)
            prominentDisplayView.addSubview(aniTimeView)
            self.aniTimeView = aniTimeView

            globalAniTimeView = aniTimeView

            if !AniTimePreferences.shared.settings.hideDate { return }

            if let dateView = containerView.subviews.first(where: { 
                $0.isKind(of: NSClassFromString("CSProminentSubtitleDateView")!) 
            }) {
                dateView.isHidden = true
            }
        } else {
            fallbackToiOS15()
        }
    }
    
    func viewDidDisappear(_ animated: Bool) {
        orig.viewDidDisappear(animated)

        //log("View will disappear!")

        aniTimeView?.stopTimer()
        aniTimeView?.isHidden = true
    }

    // orion: new
    func fallbackToiOS15() {
        //var frame = target.dateView().subviews.first?.frame ?? target.dateView().frame
        var frame = target.dateView().frame
        frame.size.width *= 0.8

        target.dateView().subviews.forEach { $0.removeFromSuperview() }
        // hide clock
        //target.dateView().subviews.first?.isHidden = true


        let aniTimeView = AniTimeView(frame: CGRect(x: 0, y: 0, width: frame.width, height: frame.height))
        aniTimeView.center = CGPoint(x: target.dateView().frame.width / 2, y: aniTimeView.center.y)
        target.dateView().addSubview(aniTimeView)

        self.aniTimeView = aniTimeView

        globalAniTimeView = aniTimeView
    }
}