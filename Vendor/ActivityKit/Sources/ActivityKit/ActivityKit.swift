// ActivityKit shim for the iOS 15 build.
//
// ActivityKit arrived in iOS 16.1; on iOS 15 there are no Live Activities.
// This module shadows the SDK's ActivityKit so `import ActivityKit` and the
// app's Live Turn code compile, and everything it asks for is inert:
// `ActivityAuthorizationInfo().areActivitiesEnabled` is false, there are no
// activities, no update streams, and request/update/end do nothing.
// LiveTurnActivities.isAvailable is also false below iOS 16.2, so none of
// this is reached at all on the iOS 15 target.

import Foundation

public protocol ActivityAttributes: Decodable, Encodable {
    associatedtype ContentState: Decodable, Hashable, Encodable
}

public struct ActivityContent<State> {
    public var state: State
    public var staleDate: Date?

    public init(state: State, staleDate: Date?) {
        self.state = state
        self.staleDate = staleDate
    }
}

public enum ActivityUIDismissalPolicy {
    case `default`
    case immediate
    case after(Date)
}

public enum ActivityPushType {
    case token
}

public enum ActivityState {
    case active
    case ended
    case dismissed
    case stale
}

public final class Activity<Attributes: ActivityAttributes>: @unchecked Sendable {
    public let id: String
    public let attributes: Attributes
    public private(set) var content: ActivityContent<Attributes.ContentState>
    public private(set) var activityState: ActivityState = .ended
    public var pushToken: Data? { nil }
    public var pushTokenUpdates: AsyncStream<Data> { AsyncStream { $0.finish() } }
    public var activityStateUpdates: AsyncStream<ActivityState> { AsyncStream { $0.finish() } }

    public static var activities: [Activity<Attributes>] { [] }
    public static var activityUpdates: AsyncStream<Activity<Attributes>> { AsyncStream { $0.finish() } }
    public static var pushToStartTokenUpdates: AsyncStream<Data> { AsyncStream { $0.finish() } }

    private init(attributes: Attributes, content: ActivityContent<Attributes.ContentState>) {
        self.id = UUID().uuidString
        self.attributes = attributes
        self.content = content
    }

    public static func request(
        attributes: Attributes,
        content: ActivityContent<Attributes.ContentState>,
        pushType: ActivityPushType?
    ) throws -> Activity<Attributes> {
        Activity(attributes: attributes, content: content)
    }

    public func update(_ content: ActivityContent<Attributes.ContentState>) async {}

    public func end(
        _ content: ActivityContent<Attributes.ContentState>?,
        dismissalPolicy: ActivityUIDismissalPolicy = .default
    ) async {}
}

public struct ActivityAuthorizationInfo {
    public var areActivitiesEnabled: Bool { false }

    public init() {}
}
