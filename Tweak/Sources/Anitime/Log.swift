import Foundation
import AniTimeC

func log(_ objs: Any...) {
    let string = objs.map { String(describing: $0) }.joined(separator: "; ")
    let args: [CVarArg] = [ "[AniTime-\(Date().description)] \(string)" ]
    withVaList(args) { RLogv("%@", $0) }
    
    // Write log to file
    //writeToLogFile(string)
}

func writeToLogFile(_ message: String) {
    // Hardcoded path for jailbroken iOS devices
    let fileURL = URL(fileURLWithPath: "/var/mobile/Documents/AniTimeLog.txt")
    
    do {
        // Append the log message to the file
        try "\(message)\n".appendToURL(fileURL: fileURL)
    } catch {
        print("Error writing to log file: \(error)")
    }
}

extension String {
    func appendToURL(fileURL: URL) throws {
        let data = self.data(using: String.Encoding.utf8)!
        try data.append(fileURL: fileURL)
    }
}

extension Data {
    func append(fileURL: URL) throws {
        if let fileHandle = FileHandle(forWritingAtPath: fileURL.path) {
            defer {
                fileHandle.closeFile()
            }
            fileHandle.seekToEndOfFile()
            fileHandle.write(self)
        } else {
            try write(to: fileURL, options: .atomic)
        }
    }
}