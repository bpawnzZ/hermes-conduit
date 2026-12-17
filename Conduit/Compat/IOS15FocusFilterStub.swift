// IOS15FocusFilterStub.swift
// AppIntents is iOS 16. The real HermesFocusFilter (a SetFocusFilterIntent)
// and the widget/control intents in Shared/Widgets are left out of the iOS 15
// target; the app-side hooks they satisfy are kept here as plain types so the
// callers compile. Focus filter state and Siri Shortcuts are unavailable on
// iOS 15 (they were introduced with iOS 16).

import Foundation

enum HermesFocusFilter {
    static let shareTimeout: TimeInterval = 6

    /// iOS's Focus filter is unavailable on iOS 15: nothing to read.
    static func currentReading() async -> PhoneFocusSnapshot? { nil }

    /// Same semantics as the real one: run `work` but stop waiting after
    /// `timeout`.
    static func bounded(timeout: TimeInterval, work: @escaping @MainActor () async -> Void) async {
        guard timeout > 0 else { return }
        await withCheckedContinuation { (cont: CheckedContinuation<Void, Never>) in
            if Task.isCancelled {
                cont.resume()
                return
            }
            let state = BoundedRunState(continuation: cont)
            state.workTask = Task { @MainActor in
                await work()
                state.complete()
            }
            state.timerTask = Task { @MainActor in
                try? await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
                state.complete()
            }
        }
    }
}

private final class BoundedRunState: @unchecked Sendable {
    let continuation: CheckedContinuation<Void, Never>
    var workTask: Task<Void, Never>?
    var timerTask: Task<Void, Never>?
    private var finished = false

    init(continuation: CheckedContinuation<Void, Never>) {
        self.continuation = continuation
    }

    @MainActor func complete() {
        guard !finished else { return }
        finished = true
        workTask?.cancel()
        timerTask?.cancel()
        continuation.resume()
    }
}

// MARK: - widget/control intents the app hooks into (Shared/Widgets)

enum PulseWidgetAction: String, Codable {
    case done
    case doIt = "do_it"
    case later
}

enum LauncherSmallAction: String {
    case conversation
    case newChat
    case talk
}

enum NewChatControlRequests {
    @MainActor static var handler: (@MainActor () -> Void)?
}

enum TalkControlRequests {
    @MainActor static var talk: (@MainActor () -> Void)?
    @MainActor static var voiceMessage: (@MainActor () -> Void)?
}
