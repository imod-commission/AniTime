import UIKit

enum ClockSize: String, Codable {
    case small
    case compact
    case normal
}

class AniTimeView: UIView {
    private var timer: Timer?
    private var imageViews: [UIImageView] = []
    private var previousTimeString: String?
    private var containerView: UIView?
    private let settings = AniTimePreferences.shared.settings
    private let style = AniTimePreferences.shared.settings.style
    private var currentDigits: [Character] = []
    
    private var tintColorFilter: CIFilter?

    // Constants for sizing
    private let colonWidthRatio: CGFloat = 0.4 // Colon width relative to digit width
    private let sizeScaleFactors: [ClockSize: CGFloat] = [
        .normal: 1.0,
        .compact: 0.85,
        .small: 0.7
    ]
    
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
        configureTimeFormatter() // Configure formatter once during setup
        setupColorTint()
        GIFCache.shared.loadGIFs { [weak self] in
            self?.updateClock()
        }
        startTimer()
    }

    private func setupColorTint() {
        if !settings.colorTint {
            tintColorFilter = nil
            return
        }

        guard let color = UIColor(hex: settings.colorTintColor) else {
            tintColorFilter = nil
            return
        }

        tintColorFilter = CIFilter(name: "CIColorMonochrome")
        tintColorFilter?.setValue(CIColor(color: color), forKey: kCIInputColorKey)
        tintColorFilter?.setValue(1.0, forKey: kCIInputIntensityKey)
    }

    private func applyTintFilter(to image: UIImage) -> UIImage? {
        guard let filter = tintColorFilter,
            let ciImage = CIImage(image: image) else { return image }
        
        filter.setValue(ciImage, forKey: kCIInputImageKey)
        
        // Create context directly without using optional binding
        let context = CIContext(options: nil)
        
        if let outputImage = filter.outputImage,
        let cgImage = context.createCGImage(outputImage, from: outputImage.extent) {
            return UIImage(cgImage: cgImage)
        }
        
        return image
    }
    
    // Configure the formatter based on settings - call this only when settings change
    private func configureTimeFormatter() {
        // Reset formatter state
        dateFormatter = DateFormatter()
        dateFormatter.locale = Locale.current
        
        switch settings.timeFormat {
        case .system:
            // Detect if system uses 24-hour format
            let template = "j"
            let format = DateFormatter.dateFormat(fromTemplate: template, options: 0, locale: Locale.current)
            let is24Hour = format?.contains("a") == false
            
            dateFormatter.dateFormat = is24Hour ?
                (settings.showSeconds ? "HH:mm:ss" : "HH:mm") :
                (settings.showSeconds ? "h:mm:ss" : "h:mm")
            
        case .twelveHour:
            dateFormatter.dateFormat = settings.showSeconds ? "h:mm:ss" : "h:mm"
            
        case .twentyFourHour:
            dateFormatter.dateFormat = settings.showSeconds ? "HH:mm:ss" : "HH:mm"
        }
    }

    private func getCurrentTimeString() -> String {
        return dateFormatter.string(from: Date())
    }
    
    @objc private func updateClock() {
        let timeString = getCurrentTimeString()
        
        if containerView == nil || previousTimeString?.count != timeString.count {
            rebuildClockView(for: timeString)
        } else if let previousTimeString = previousTimeString {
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
    
    func updateSettings() {
        configureTimeFormatter()
        setupColorTint()
        updateClock()
    }
    
    private func rebuildClockView(for timeString: String) {
        containerView?.removeFromSuperview()
        imageViews.removeAll()

        let clockSize = settings.clockSize
        let scaleFactor = sizeScaleFactors[clockSize] ?? 1.0
        
        let contentWidth = frame.width * scaleFactor
        let contentHeight = frame.height * scaleFactor
        
        let spacingFactor: CGFloat = settings.spacing.spacingFactor

        let colonNegativeOverlap: CGFloat = -3.0
        
        let verticalPadding: CGFloat = 4.0
        let adjustedHeight = contentHeight - (verticalPadding * 2)
        
        let colonCount = timeString.filter { $0 == ":" }.count
        let digitCount = timeString.count - colonCount
        
        let totalUnits = CGFloat(digitCount) + CGFloat(colonCount) * colonWidthRatio

        let digitWidth = (contentWidth / totalUnits) * spacingFactor
        let colonWidth = digitWidth * colonWidthRatio
        
        var actualTotalWidth: CGFloat = 0
        for (i, char) in timeString.enumerated() {
            if char == ":" {
                actualTotalWidth += colonWidth
                if i < timeString.count - 1 {
                    actualTotalWidth += colonNegativeOverlap
                }
            } else if i > 0 && timeString[timeString.index(timeString.startIndex, offsetBy: i-1)] == ":" {
                actualTotalWidth += digitWidth + colonNegativeOverlap
            } else {
                actualTotalWidth += digitWidth
            }
        }
        
        // Create the container view
        containerView = UIView(frame: CGRect(
            x: (frame.width - actualTotalWidth) / 2,
            y: (frame.height - contentHeight) / 2,
            width: actualTotalWidth,
            height: contentHeight
        ))
        containerView?.backgroundColor = .clear
        addSubview(containerView!)
        
        // Create image views for each character
        var xOffset: CGFloat = 0
        var previousWasColon = false
        
        for char in timeString {
            let width = (char == ":") ? colonWidth : digitWidth
            
            // Apply negative spacing for colons and characters after colons
            if previousWasColon || char == ":" {
                xOffset += colonNegativeOverlap
            }
            
            // Apply increased vertical padding
            let imageView = UIImageView(frame: CGRect(
                x: xOffset,
                y: verticalPadding,
                width: width,
                height: adjustedHeight
            ))
            
            imageView.contentMode = .scaleAspectFit
            containerView?.addSubview(imageView)
            imageViews.append(imageView)
            
            // Set image immediately
            updateImageView(at: imageViews.count - 1, with: char)
            
            xOffset += width
            previousWasColon = (char == ":")
        }
    }
    
    private func updateImageView(at index: Int, with char: Character) {
        guard index < imageViews.count else {
            return
        }
        
        while currentDigits.count <= index {
            currentDigits.append(" ")
        }
        
        let fileName = (char == ":") ? "colon.gif" : "\(char).gif"
        
        // Reset image state completely
        imageViews[index].image = nil
        imageViews[index].animationImages = nil
        imageViews[index].stopAnimating()
        
        if style == "animated" {
            // Animated GIF handling
            if let gifImages = GIFCache.shared.images[fileName] {
                if settings.colorTint {
                    let tintedFrames = gifImages.map { applyTintFilter(to: $0) ?? $0 }
                    imageViews[index].animationImages = tintedFrames
                } else {
                    imageViews[index].animationImages = gifImages
                }

                //imageViews[index].animationImages = gifImages
                imageViews[index].animationDuration = 1.0
                imageViews[index].startAnimating()
                currentDigits[index] = char
            } else {
                // Explicitly try to load the specific file again
                GIFCache.shared.loadSingleGIF(fileName: fileName) { [weak self] success in
                    if success, let gifImages = GIFCache.shared.images[fileName] {
                        self?.imageViews[index].animationImages = gifImages
                        self?.imageViews[index].animationDuration = 1.0
                        self?.imageViews[index].startAnimating()
                        self?.currentDigits[index] = char
                    } else {
                        // Fallback
                        if let firstImage = GIFCache.shared.images.values.first?.first {
                            self?.imageViews[index].image = firstImage
                        }
                    }
                }
            }
        } else {
            // Static image handling
            if let staticImage = GIFCache.shared.staticImages[fileName] {
                if settings.colorTint {
                    imageViews[index].image = applyTintFilter(to: staticImage)
                } else {
                    imageViews[index].image = staticImage
                }
                currentDigits[index] = char
            } else {
                // Explicitly try to load the specific file again
                GIFCache.shared.loadSingleStaticImage(fileName: fileName) { [weak self] success in
                    if success, let staticImage = GIFCache.shared.staticImages[fileName] {
                        self?.imageViews[index].image = staticImage
                        self?.currentDigits[index] = char
                    } else {
                        // Fallback
                        if let anyImage = GIFCache.shared.staticImages.values.first {
                            self?.imageViews[index].image = anyImage
                        }
                    }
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