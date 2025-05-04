import Orion
import AniTimeC

class SBFLockScreenDateViewControllerHook: ClassHook<SBFLockScreenDateViewController> {
    typealias Group = Main

    @Property(.nonatomic, .retain) var aniTimeView: AniTimeView? = nil
    @Property(.assign) var lastLookEnabled = false

    func viewWillAppear(_ animated: Bool) {
        orig.viewWillAppear(animated)

        // return if aniTimeView already exists
        guard aniTimeView == nil else {
            aniTimeView?.resumeTimer()
            aniTimeView?.isHidden = false
            return 
        }

        if NSClassFromString("LastLookManager") != nil {
            if let lastLookManager = Dynamic.LastLookManager.as(interface:LastLookManager.self).sharedInstance() as? LastLookManager {
                globalLastLookEnabled = Ivars<Bool>(lastLookManager)[safelyAccessing: "enabled"] ?? false
            }
        }

        #if DEBUG
            log("lastLookEnabled: \(globalLastLookEnabled)")
        #endif
        
        if #available(iOS 16, *) {
            setupAniTimeView()
        } else {
            setupAniTimeViewLegacy()
        }
    }

    func viewDidDisappear(_ animated: Bool) {
        orig.viewDidDisappear(animated)
        
        if let view = aniTimeView, view.isHidden == false {
            view.stopTimer()
            view.isHidden = true
        }
    }

    // orion: new
    func setupAniTimeView() {
        guard let prominentDisplayView = target.view.subviews.first, prominentDisplayView.isKind(of: NSClassFromString("CSProminentDisplayView")!) else {
            return
        }

        guard let effectView = prominentDisplayView.subviews.first(where: {
            $0.isKind(of: NSClassFromString("BSUIVibrancyEffectView")!)
        }) ?? (prominentDisplayView.subviews.count > 1 ? prominentDisplayView.subviews[1] : nil) else {
            return
        }

        guard let containerView = effectView.subviews.first, let timeView = containerView.subviews.first(where: {
            $0.isKind(of: NSClassFromString("CSProminentTimeView")!)
        }) else {
            return
        }

        var frame = timeView.frame

        timeView.removeFromSuperview()

        frame.origin.y += 3
        let convertedFrame = containerView.convert(frame, to: prominentDisplayView)

        let aniTimeView = AniTimeView(frame: convertedFrame)
        prominentDisplayView.addSubview(aniTimeView)
        self.aniTimeView = aniTimeView
        globalAniTimeView = aniTimeView

        if !AniTimePreferences.shared.settings.hideDate { return }

        if AniTimePreferences.shared.settings.hideDate {
            containerView.subviews.first(where: { 
                $0.isKind(of: NSClassFromString("CSProminentSubtitleDateView")!)
            })?.isHidden = true
        }
    }

    // orion: new
    func setupAniTimeViewLegacy() {
        let frame = CGRect(
            x: 0,
            y: 0,
            width: target.dateView().frame.width * 0.8,
            height: target.dateView().frame.height
        )

        target.dateView().subviews.forEach { $0.removeFromSuperview() }
        // hide clock
        // target.dateView().subviews.first?.isHidden = true


        let aniTimeView = AniTimeView(frame: CGRect(x: 0, y: 0, width: frame.width, height: frame.height))
        aniTimeView.center = CGPoint(x: target.dateView().frame.width / 2, y: aniTimeView.center.y)
        target.dateView().addSubview(aniTimeView)

        self.aniTimeView = aniTimeView

        globalAniTimeView = aniTimeView
    }
}