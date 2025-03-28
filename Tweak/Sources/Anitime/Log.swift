import Foundation
import AniTimeC

func log(_ objs: Any...) {
    let string = objs.map { String(describing: $0) }.joined(separator: "; ")
    let args: [CVarArg] = [ "[AniClock-\(Date().description)] \(string)" ]
    withVaList(args) { RLogv("%@", $0) }
    
    // Write log to file
    #if LOG
        writeToLogFile(string)
    #endif
}