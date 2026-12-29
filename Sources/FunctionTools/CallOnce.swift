import Foundation



/// Wraps a callback so that it is invoked at most once.
///
/// Copies share the same pending callback. Even a call from inside the
/// callback itself has no effect once the first invocation begins.
///
/// For example:
/// ```swift
/// let initializeOnce = callOnce { print("Initializing…") }
/// initializeOnce()
/// initializeOnce() // Does nothing
/// ```
public func callOnce(_ callback: @escaping BlindCallback) -> BlindCallback {
    let lock = NSLock()
    var pending: BlindCallback? = callback

    return {
        let action = lock.withLock {
            defer { pending = nil }
            return pending
        }

        action?()
    }
}
