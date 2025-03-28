import UIKit
import libroot

enum ClockSize: String, Codable {
    case small
    case compact
    case normal
}

private final class GIFCache {
    static let shared = GIFCache()
    var images: [String: [UIImage]] = [:]
    var staticImages: [String: UIImage] = [:]
    private var basePathString = "/Library/Application Support/AniTime.bundle/"

    var path: String {
        let style = AniTimePreferences.shared.settings.style
        let stylePath = "\(basePathString)\(style)/"
        return jbRootPath(stylePath)
    }
    
    func loadGIFs(completion: (() -> Void)? = nil) {
        // Load images only once
        guard images.isEmpty && staticImages.isEmpty else { completion?(); return }
        
        DispatchQueue.global(qos: .utility).async { [weak self] in
            guard let self = self else { return }
            let style = AniTimePreferences.shared.settings.style
            
            for char in "0123456789:" {
                let fileName = (char == ":") ? "colon.gif" : "\(char).gif"
                let gifPath = "\(self.path)/\(fileName)"
                
                if style == "animated" {
                    // Load animated GIFs
                    if let gifData = try? Data(contentsOf: URL(fileURLWithPath: gifPath)),
                       let source = CGImageSourceCreateWithData(gifData as CFData, nil) {
                        var frames = [UIImage]()
                        let count = CGImageSourceGetCount(source)
                        
                        for i in 0..<count {
                            if let cgImage = CGImageSourceCreateImageAtIndex(source, i, nil) {
                                frames.append(UIImage(cgImage: cgImage))
                            }
                        }
                        
                        if !frames.isEmpty {
                            self.images[fileName] = frames
                        }
                    }
                } else {
                    // Load static images (either PNG or first frame of GIF)
                    // Try PNG first
                    let staticName = (char == ":") ? "colon.png" : "\(char).png"
                    let staticPath = "\(self.path)/\(staticName)"
                    
                    if let image = UIImage(contentsOfFile: staticPath) {
                        self.staticImages[fileName] = image
                    } else if let gifData = try? Data(contentsOf: URL(fileURLWithPath: gifPath)),
                              let source = CGImageSourceCreateWithData(gifData as CFData, nil),
                              let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil) {
                        // Fall back to first frame of GIF
                        self.staticImages[fileName] = UIImage(cgImage: cgImage)
                    }
                }
            }
            
            DispatchQueue.main.async { completion?() }
        }
    }
}

class AniTimeView: UIView {
    private var timer: Timer?
    private var imageViews: [UIImageView] = []
    private var previousTimeString: String?
    private var containerView: UIView?
    
    // Reuse one formatter
    private lazy var dateFormatter = DateFormatter()
    
    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        backgroundColor = .clear
        
        // Load GIFs once
        GIFCache.shared.loadGIFs { [weak self] in
            self?.updateClock()
        }
        
        startTimer()
    }
    
    @objc private func updateClock() {
        let timeString = getCurrentTimeString()
        
        // First run or format changed
        if containerView == nil || previousTimeString?.count != timeString.count {
            rebuildClockView(for: timeString)
        } else if let previousTimeString = previousTimeString {
            // Only update digits that changed
            for (index, char) in timeString.enumerated() {
                if index < previousTimeString.count {
                    let prevChar = previousTimeString[previousTimeString.index(previousTimeString.startIndex, offsetBy: index)]
                    if prevChar != char && index < imageViews.count {
                        updateImageView(at: index, with: char)
                    }
                }
            }
        }
        
        previousTimeString = timeString
    }
    
    private func rebuildClockView(for timeString: String) {
        // Clear existing views
        containerView?.removeFromSuperview()
        imageViews.removeAll()
        
        // Calculate sizes
        let clockSize = AniTimePreferences.shared.settings.clockSize
        let baseWidth = frame.width / CGFloat(timeString.count)
        let scaleFactor: CGFloat = timeString.count > 5 ? 
            (clockSize == .small ? 0.6 : clockSize == .compact ? 0.8 : 0.95) :
            (clockSize == .small ? 0.4 : clockSize == .compact ? 0.5 : 0.7)
        
        let digitWidth = baseWidth * scaleFactor
        let colonWidth = digitWidth * 0.4
        let imageHeight = frame.height
        
        // Calculate total width
        var totalWidth: CGFloat = 0
        for char in timeString {
            totalWidth += (char == ":") ? colonWidth : digitWidth
        }
        
        // Create new container
        containerView = UIView(frame: CGRect(x: 0, y: 0, width: totalWidth, height: imageHeight))
        containerView?.backgroundColor = .clear
        containerView?.center = CGPoint(x: frame.width / 2, y: frame.height / 2)
        addSubview(containerView!)
        
        // Create image views
        var xOffset: CGFloat = 0
        for char in timeString {
            let width = (char == ":") ? colonWidth : digitWidth
            let imageView = UIImageView(frame: CGRect(x: xOffset, y: 0, width: width, height: imageHeight))
            imageView.contentMode = .scaleAspectFit
            containerView?.addSubview(imageView)
            imageViews.append(imageView)
            
            // Set image immediately
            updateImageView(at: imageViews.count - 1, with: char)
            
            xOffset += width
        }
    }
    
    private func getCurrentTimeString() -> String {
        let settings = AniTimePreferences.shared.settings
        
        // Configure formatter based on settings
        dateFormatter.dateFormat = settings.shouldUse24HourFormat ?
            (settings.showSeconds ? "HH:mm:ss" : "HH:mm") :
            (settings.showSeconds ? "h:mm:ss" : "h:mm")
        
        return dateFormatter.string(from: Date())
    }
    
    private var currentDigits: [Character] = []

    private func updateImageView(at index: Int, with char: Character) {
        guard index < imageViews.count else { return }
        
        // Ensure our tracking array is large enough
        while currentDigits.count <= index {
            currentDigits.append(" ") // Space as placeholder
        }
        
        // Only update if digit changed
        if currentDigits[index] != char {
            let fileName = (char == ":") ? "colon.gif" : "\(char).gif"
            let style = AniTimePreferences.shared.settings.style
            
            if style == "animated" {
                // Animated GIF handling
                if let gifImages = GIFCache.shared.images[fileName] {
                    imageViews[index].image = nil
                    imageViews[index].animationImages = gifImages
                    imageViews[index].animationDuration = 1.0
                    imageViews[index].startAnimating()
                    currentDigits[index] = char
                }
            } else {
                // Static image handling
                if let staticImage = GIFCache.shared.staticImages[fileName] {
                    imageViews[index].animationImages = nil
                    imageViews[index].stopAnimating()
                    imageViews[index].image = staticImage
                    currentDigits[index] = char
                }
            }
        }
    }
    
    // MARK: - Timer Management
    func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateClock), userInfo: nil, repeats: true)
        RunLoop.main.add(timer!, forMode: .common)
    }
    
    func stopTimer(function: String = #function) {
        timer?.invalidate()
        timer = nil
    }
    
    func resumeTimer(function: String = #function) {
        startTimer()
        updateClock()
    }
    
    deinit {
        stopTimer()
    }
}