// IOS15Concurrency.swift
// Backports of the Swift 5.7+ clock/sleep API (`Duration`, `ContinuousClock`,
// `Task.sleep(for:)`, `Task.sleep(until:clock:)`) which are marked iOS 16 on
// the SDK. They are pure Swift types, so supplying them for an iOS 15 target
// is just a small wall-clock implementation over `Task.sleep(nanoseconds:)`.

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
    public static func * (lhs: Duration, rhs: Int) -> Duration { Duration(seconds: lhs.seconds * Double(rhs)) }
    public static func * (lhs: Int, rhs: Duration) -> Duration { Duration(seconds: Double(lhs) * rhs.seconds) }
    public static func / (lhs: Duration, rhs: Double) -> Duration { Duration(seconds: lhs.seconds / rhs) }
    public static func / (lhs: Duration, rhs: Int) -> Duration { Duration(seconds: lhs.seconds / Double(rhs)) }
    public static func / (lhs: Duration, rhs: Duration) -> Double { lhs.seconds / rhs.seconds }
    public static func < (lhs: Duration, rhs: Duration) -> Bool { lhs.seconds < rhs.seconds }
    public static prefix func - (value: Duration) -> Duration { Duration(seconds: -value.seconds) }

    public static func == (lhs: Duration, rhs: Duration) -> Bool { lhs.seconds == rhs.seconds }
    public func hash(into hasher: inout Hasher) { hasher.combine(seconds) }

    public static func += (lhs: inout Duration, rhs: Duration) { lhs = lhs + rhs }
    public static func -= (lhs: inout Duration, rhs: Duration) { lhs = lhs - rhs }

    public var nanoseconds: UInt64 { UInt64(max(0, seconds) * 1_000_000_000) }

    /// The signed whole seconds and the attoseconds left over, as the SDK's
    /// `components` reports them.
    public var components: (seconds: Int64, attoseconds: Int64) {
        let whole = Int64(seconds.rounded(.towardZero))
        let remainder = Int64(((seconds - Double(whole)) * 1e18).rounded())
        return (whole, remainder)
    }

    // MARK: Formatting (the `.units(...)` / `.time(...)` styles the app uses)

    public struct UnitsFormatStyle: Sendable {
        public enum Unit: Sendable { case hours, minutes, seconds }
        public enum UnitWidth: Sendable { case wide, abbreviated, narrow }

        var allowed: Set<Unit>
        var width: UnitWidth
        var usedLocale: Locale?

        public static func units(allowed: Set<Unit> = [.hours, .minutes, .seconds], width: UnitWidth = .wide) -> UnitsFormatStyle {
            UnitsFormatStyle(allowed: allowed, width: width, usedLocale: nil)
        }

        public func locale(_ locale: Locale) -> UnitsFormatStyle {
            UnitsFormatStyle(allowed: allowed, width: width, usedLocale: locale)
        }

        func format(_ duration: Duration) -> String {
            let total = Int(duration.seconds.rounded())
            let hours = total / 3600
            let minutes = (total % 3600) / 60
            let secs = total % 60
            var parts: [String] = []
            if allowed.contains(.hours), hours > 0 || (allowed.count == 1) {
                parts.append(unit(hours, "hour", "h"))
            }
            if allowed.contains(.minutes), minutes > 0 || parts.isEmpty {
                parts.append(unit(minutes, "minute", "m"))
            }
            if allowed.contains(.seconds), secs > 0 || parts.isEmpty {
                parts.append(unit(secs, "second", "s"))
            }
            let separator = width == .wide ? ", " : " "
            return parts.joined(separator: separator)
        }

        private func unit(_ value: Int, _ wide: String, _ short: String) -> String {
            switch width {
            case .wide: return value == 1 ? "1 \(wide)" : "\(value) \(wide)s"
            case .abbreviated: return "\(value) \(short)"
            case .narrow: return "\(value)\(short)"
            }
        }
    }

    public struct TimeFormatStyle: Sendable {
        public struct Pattern: Sendable {
            enum Kind: Sendable { case minuteSecond }
            let kind: Kind
            public static let minuteSecond = Pattern(kind: .minuteSecond)
        }

        var pattern: Pattern
        var usedLocale: Locale?

        public static func time(pattern: Pattern) -> TimeFormatStyle {
            TimeFormatStyle(pattern: pattern, usedLocale: nil)
        }

        public func locale(_ locale: Locale) -> TimeFormatStyle {
            TimeFormatStyle(pattern: pattern, usedLocale: locale)
        }

        func format(_ duration: Duration) -> String {
            let total = Int(duration.seconds.rounded())
            let minutes = total / 60
            let secs = total % 60
            return String(format: "%d:%02d", minutes, secs)
        }
    }

    public func formatted(_ style: UnitsFormatStyle) -> String { style.format(self) }
    public func formatted(_ style: TimeFormatStyle) -> String { style.format(self) }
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

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public static func sleep(
        until deadline: ContinuousClock.Instant,
        tolerance: Duration? = nil,
        clock: ContinuousClock = ContinuousClock()
    ) async throws {
        try await clock.sleep(until: deadline, tolerance: tolerance)
    }
}

// MARK: - ContinuousClock

public struct ContinuousClock: Sendable {
    public struct Instant: Comparable, Hashable, Sendable {
        public var time: TimeInterval
        public static var now: Instant { ContinuousClock.now }
        public static func < (lhs: Instant, rhs: Instant) -> Bool { lhs.time < rhs.time }
        public static func - (lhs: Instant, rhs: Instant) -> Duration {
            Duration(seconds: lhs.time - rhs.time)
        }
        public static func + (lhs: Instant, rhs: Duration) -> Instant {
            Instant(time: lhs.time + rhs.seconds)
        }
        public static func - (lhs: Instant, rhs: Duration) -> Instant {
            Instant(time: lhs.time - rhs.seconds)
        }
        public static func += (lhs: inout Instant, rhs: Duration) {
            lhs.time += rhs.seconds
        }
        public func advanced(by duration: Duration) -> Instant {
            Instant(time: time + duration.seconds)
        }
        public func duration(to other: Instant) -> Duration {
            Duration(seconds: other.time - time)
        }
    }

    public init() {}

    public static var continuous: ContinuousClock { ContinuousClock() }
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
