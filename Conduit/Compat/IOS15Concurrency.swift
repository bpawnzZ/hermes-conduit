// IOS15Concurrency.swift
// Backports of the Swift 5.7+ clock/sleep API (`Duration`, `ContinuousClock`,
// `Task.sleep(for:)`) which are marked iOS 16 on the SDK. They are pure
// Swift types, so supplying them for an iOS 15 target is just a small
// wall-clock implementation over `Task.sleep(nanoseconds:)`.

import Foundation

// MARK: - Duration

public struct Duration: Comparable, Hashable, Sendable {
    /// Seconds, as a Double (the resolution the app's timeouts need).
    public var seconds: Double

    public init(seconds: Double) { self.seconds = seconds }

    public static func seconds(_ value: Double) -> Duration { Duration(seconds: value) }
    public static func seconds<T: BinaryInteger>(_ value: T) -> Duration { Duration(seconds: Double(value)) }
    public static func milliseconds(_ value: Double) -> Duration { Duration(seconds: value / 1000) }
    public static func milliseconds<T: BinaryInteger>(_ value: T) -> Duration { Duration(seconds: Double(value) / 1000) }
    public static func microseconds(_ value: Double) -> Duration { Duration(seconds: value / 1_000_000) }
    public static func microseconds<T: BinaryInteger>(_ value: T) -> Duration { Duration(seconds: Double(value) / 1_000_000) }
    public static func nanoseconds(_ value: Double) -> Duration { Duration(seconds: value / 1_000_000_000) }
    public static func nanoseconds<T: BinaryInteger>(_ value: T) -> Duration { Duration(seconds: Double(value) / 1_000_000_000) }
    public static let zero = Duration(seconds: 0)

    public static func + (lhs: Duration, rhs: Duration) -> Duration { Duration(seconds: lhs.seconds + rhs.seconds) }
    public static func - (lhs: Duration, rhs: Duration) -> Duration { Duration(seconds: lhs.seconds - rhs.seconds) }
    public static func * (lhs: Duration, rhs: Double) -> Duration { Duration(seconds: lhs.seconds * rhs) }
    public static func * (lhs: Double, rhs: Duration) -> Duration { Duration(seconds: lhs * rhs.seconds) }
    public static func / (lhs: Duration, rhs: Double) -> Duration { Duration(seconds: lhs.seconds / rhs) }
    public static func < (lhs: Duration, rhs: Duration) -> Bool { lhs.seconds < rhs.seconds }
    public static prefix func - (value: Duration) -> Duration { Duration(seconds: -value.seconds) }

    public static func == (lhs: Duration, rhs: Duration) -> Bool { lhs.seconds == rhs.seconds }
    public func hash(into hasher: inout Hasher) { hasher.combine(seconds) }

    public var nanoseconds: UInt64 { UInt64(max(0, seconds) * 1_000_000_000) }
}

extension Task where Success == Never, Failure == Never {
    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public static func sleep(for duration: Duration) async throws {
        try await Task.sleep(nanoseconds: duration.nanoseconds)
    }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public static func sleep(for duration: Duration, tolerance: Duration?) async throws {
        try await Task.sleep(nanoseconds: duration.nanoseconds)
    }
}

// MARK: - ContinuousClock

public struct ContinuousClock: Sendable {
    public struct Instant: Comparable, Hashable, Sendable {
        public var time: TimeInterval
        public static func < (lhs: Instant, rhs: Instant) -> Bool { lhs.time < rhs.time }
        public static func - (lhs: Instant, rhs: Instant) -> Duration {
            Duration(seconds: lhs.time - rhs.time)
        }
        public static func + (lhs: Instant, rhs: Duration) -> Instant {
            Instant(time: lhs.time + rhs.seconds)
        }
        public func advanced(by duration: Duration) -> Instant {
            Instant(time: time + duration.seconds)
        }
        public func duration(to other: Instant) -> Duration {
            Duration(seconds: other.time - time)
        }
    }

    public init() {}

    public static var now: Instant { Instant(time: ProcessInfo.processInfo.systemUptime) }
    public var now: Instant { ContinuousClock.now }

    public func sleep(until deadline: Instant, tolerance: Duration? = nil) async throws {
        while true {
            let remaining = deadline.time - ContinuousClock.now.time
            if remaining <= 0 { return }
            try await Task.sleep(nanoseconds: UInt64(remaining * 1_000_000_000))
        }
    }

    public func measure(_ block: () throws -> Void) rethrows -> Duration {
        let start = ContinuousClock.now
        try block()
        return ContinuousClock.now - start
    }

    public func measure<T>(_ block: () throws -> T) rethrows -> (duration: Duration, value: T) {
        let start = ContinuousClock.now
        let value = try block()
        return (ContinuousClock.now - start, value)
    }
}
