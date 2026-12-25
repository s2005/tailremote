import Dispatch

extension MainActor {
    // MainActor.assumeIsolated needs macOS 14 with the Swift 5.9 SDK.
    static func compatAssumeIsolated<T>(_ operation: @MainActor () throws -> T) rethrows -> T {
        dispatchPrecondition(condition: .onQueue(.main))
        return try withoutActuallyEscaping(operation) { fn in
            try unsafeBitCast(fn, to: (() throws -> T).self)()
        }
    }
}
