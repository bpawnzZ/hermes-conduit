// IOS15CoreLocationCompat.swift
// CLMonitor (iOS 17) and CLServiceSession (iOS 18) stand-ins for the iOS 15
// build. Saved-place and Pulse-spot geofences come from CLMonitor on iOS 17+;
// here the monitor exists, is empty, and its event stream ends at once, so
// the app's region signals are simply off on iOS 15.

import CoreLocation
import Foundation

public final class CLMonitor {
    public struct CircularGeographicCondition {
        public init(center: CLLocationCoordinate2D, radius: CLLocationDistance) {}
    }

    public struct Event {
        public enum State {
            case satisfied, unsatisfied, unknown
        }

        public var identifier: String = ""
        public var state: State = .unknown
        public var date: Date = Date()
    }

    public init(_ name: String) async {}

    public var identifiers: Set<String> {
        get async { [] }
    }

    public func add(_ condition: CircularGeographicCondition, identifier: String) async {}
    public func remove(_ identifier: String) async {}

    public var events: AsyncThrowingStream<Event, Error> {
        get async {
            AsyncThrowingStream { continuation in continuation.finish() }
        }
    }
}

public final class CLServiceSession {
    public enum Authorization {
        case always, whenInUse
    }

    public init(authorization: Authorization) {}

    public func invalidate() {}
}
