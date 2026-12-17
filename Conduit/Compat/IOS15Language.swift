// IOS15Language.swift
// Foundation 16's Locale.Language / Locale.region (languageCode, script,
// region, maximalIdentifier) for iOS 15. A plain tag parser over
// `Locale.identifier`; the substitutions are the ones SwiftUI's own locale
// data would make for the app's uses (speech-voice matching, formatting).

import Foundation

public struct IOS15Language: Equatable, Hashable {
    public struct Subtag: Equatable, Hashable {
        public var identifier: String
        public init(_ identifier: String) { self.identifier = identifier }
    }

    public var identifier: String

    public init(identifier: String) {
        self.identifier = identifier.replacingOccurrences(of: "_", with: "-")
    }

    public init(identifier: String?) {
        self.init(identifier: identifier ?? "en")
    }

    private var parts: [String] {
        identifier.split(separator: "-").map(String.init)
    }

    public var languageCode: Subtag? {
        guard let first = parts.first, !first.isEmpty else { return nil }
        return Subtag(first.lowercased())
    }

    public var script: Subtag? {
        for part in parts.dropFirst() {
            if part.count == 4, part.first?.isUppercase == true, part.allSatisfy({ $0.isLetter }) {
                return Subtag(part)
            }
        }
        return nil
    }

    public var region: Subtag? {
        for part in parts.dropFirst() {
            if part.count == 2, part.allSatisfy({ $0.isLetter }) {
                return Subtag(part.uppercased())
            }
            if part.count == 3, part.allSatisfy({ $0.isNumber }) {
                return Subtag(part)
            }
        }
        return nil
    }

    /// No CLDR likely-subtags data here: the identifier as given.
    public var maximalIdentifier: String { identifier }
}

extension Locale {
    public var ios15Language: IOS15Language { IOS15Language(identifier: identifier) }
    public var ios15Region: IOS15Language.Subtag? { ios15Language.region }
}
