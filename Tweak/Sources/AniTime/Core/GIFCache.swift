import UIKit
import libroot

internal final class GIFCache {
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
        images.removeAll()
        staticImages.removeAll()
        
        let style = AniTimePreferences.shared.settings.style
        let isAnimated = style == "animated"
        let dispatchGroup = DispatchGroup()
        
        DispatchQueue.global(qos: .utility).async { [weak self] in
            guard let self = self else { return }
            
            for char in "0123456789:" {
                dispatchGroup.enter()
                let fileName = (char == ":") ? "colon.gif" : "\(char).gif"
                
                if isAnimated {
                    self.loadAnimatedImage(fileName: fileName) { _ in 
                        dispatchGroup.leave() 
                    }
                } else {
                    self.loadStaticImage(fileName: fileName) { _ in 
                        dispatchGroup.leave() 
                    }
                }
            }
            
            dispatchGroup.notify(queue: .main) {
                completion?()
            }
        }
    }
    
    func loadSingleGIF(fileName: String, completion: @escaping (Bool) -> Void) {
        loadAnimatedImage(fileName: fileName, completion: completion)
    }
    
    func loadSingleStaticImage(fileName: String, completion: @escaping (Bool) -> Void) {
        loadStaticImage(fileName: fileName, completion: completion)
    }
    
    private func loadAnimatedImage(fileName: String, completion: @escaping (Bool) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { 
                completion(false)
                return 
            }
            
            let gifPath = "\(self.path)/\(fileName)"
            
            if let gifData = try? Data(contentsOf: URL(fileURLWithPath: gifPath)),
               let source = CGImageSourceCreateWithData(gifData as CFData, nil),
               CGImageSourceGetCount(source) > 0 {
                
                var frames = [UIImage]()
                let count = CGImageSourceGetCount(source)
                
                for i in 0..<count {
                    if let cgImage = CGImageSourceCreateImageAtIndex(source, i, nil) {
                        frames.append(UIImage(cgImage: cgImage))
                    }
                }
                
                DispatchQueue.main.async {
                    if !frames.isEmpty {
                        self.images[fileName] = frames
                        completion(true)
                    } else {
                        completion(false)
                    }
                }
            } else {
                DispatchQueue.main.async {
                    completion(false)
                }
            }
        }
    }
    
    private func loadStaticImage(fileName: String, completion: @escaping (Bool) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { 
                completion(false)
                return 
            }
            
            // Try PNG version first
            let staticName = fileName.replacingOccurrences(of: ".gif", with: ".png")
            let staticPath = "\(self.path)/\(staticName)"
            
            if let image = UIImage(contentsOfFile: staticPath) {
                DispatchQueue.main.async {
                    self.staticImages[fileName] = image
                    completion(true)
                }
                return
            }
            
            // Fall back to first frame of GIF
            let gifPath = "\(self.path)/\(fileName)"
            if let gifData = try? Data(contentsOf: URL(fileURLWithPath: gifPath)),
               let source = CGImageSourceCreateWithData(gifData as CFData, nil),
               let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil) {
                
                DispatchQueue.main.async {
                    self.staticImages[fileName] = UIImage(cgImage: cgImage)
                    completion(true)
                }
            } else {
                DispatchQueue.main.async {
                    completion(false)
                }
            }
        }
    }
}