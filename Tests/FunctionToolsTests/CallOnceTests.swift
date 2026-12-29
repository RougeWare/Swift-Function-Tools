import Testing

import FunctionTools



@Suite("`callOnce`")
struct CallOnceTests {

    @Test("The wrapper and its copies run the callback only on the first call")
    func repeatedCalls() {
        var callCount = 0
        let wrapped = callOnce { callCount += 1 }
        let copied = wrapped

        #expect(callCount == 0)
        copied()
        #expect(callCount == 1)
        copied()
        wrapped()
        #expect(callCount == 1)
    }


    @Test("Wrapping the same callback twice gives each wrapper one invocation")
    func independentWrappers() {
        var callCount = 0
        let callback: BlindCallback = { callCount += 1 }
        let first = callOnce(callback)
        let second = callOnce(callback)

        first()
        second()

        #expect(callCount == 2)
    }


    @Test("Reentrant calls are ignored while the callback is running")
    func safeReentry() {
        var callCount = 0
        var wrapped: BlindCallback?
        wrapped = callOnce {
            callCount += 1
            if callCount == 1 {
                wrapped?()
            }
        }

        wrapped?()

        #expect(callCount == 1)
    }


    @Test("Releases the stored callback after its one invocation")
    func releasesCallback() {
        final class Token {}
        weak var weakToken: Token?

        let wrapped: BlindCallback
        do {
            let token = Token()
            weakToken = token
            wrapped = callOnce { #expect(token === weakToken) }
        }

        #expect(weakToken != nil)
        wrapped()
        withExtendedLifetime(wrapped) {
            #expect(weakToken == nil)
        }
    }
}
