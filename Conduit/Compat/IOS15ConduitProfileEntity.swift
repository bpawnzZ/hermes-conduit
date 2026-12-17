// IOS15ConduitProfileEntity.swift
// ConduitProfileEntity / ConduitProfileEntityQuery carried out of
// Conduit/Intents/StartVoiceConversationIntent.swift (excluded with the rest
// of AppIntents for the iOS 15 target). Without the AppEntity/EntityQuery
// conformances — the app only uses the far-ID parsing helpers and the profile
// list — the rest is plain Foundation code kept verbatim.

import Foundation

struct ConduitProfileEntity: Identifiable, Hashable {
    let id: String
    let displayName: String

    /// Another combined dashboard's profile has an id of its own, the
    /// profile and that dashboard's id ("atlas@<uuid>"), so "Start Atlas
    /// voice" reaches it from the dashboard on screen. A bare id is the
    /// dashboard in use's profile, as every saved shortcut's is.
    static func farID(profile: String, dashboardID: UUID) -> String {
        "\(profile)@\(dashboardID.uuidString)"
    }

    /// The profile an id names, and the other combined dashboard it's on
    /// (nil: the dashboard in use). A profile name holding an "@" not
    /// followed by a dashboard id is bare.
    static func parts(of id: String) -> (profile: String, dashboardID: UUID?) {
        guard let at = id.lastIndex(of: "@"),
              let dashboardID = UUID(uuidString: String(id[id.index(after: at)...])) else { return (id, nil) }
        let profile = String(id[..<at])
        return profile.isEmpty ? (id, nil) : (profile, dashboardID)
    }

    /// The list AppState keeps of the other combined dashboards' profiles,
    /// each `[farIDKey: id, farNameKey: name]`.
    static let combinedProfilesKey = "conduit.combinedProfiles.v1"
    static let farIDKey = "id"
    static let farNameKey = "name"
}

struct ConduitProfileEntityQuery {
    /// The other combined dashboards' profiles, as AppState last listed
    /// them; none outside a group.
    static func combinedProfiles(_ defaults: UserDefaults = .standard) -> [ConduitProfileEntity] {
        let rows = defaults.array(forKey: ConduitProfileEntity.combinedProfilesKey) as? [[String: String]] ?? []
        return rows.compactMap { row in
            guard let id = row[ConduitProfileEntity.farIDKey],
                  ConduitProfileEntity.parts(of: id).dashboardID != nil else { return nil }
            return ConduitProfileEntity(id: id, displayName: row[ConduitProfileEntity.farNameKey] ?? ConduitProfileEntity.parts(of: id).profile)
        }
    }

    /// The dashboard in use's profiles, named as in Conduit.
    static func localProfiles() -> [ConduitProfileEntity] {
        let values = UserDefaults.standard.stringArray(forKey: "conduit.knownProfiles.v1") ?? ["default"]
        let unique = values.reduce(into: [String]()) { result, value in
            let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)
            if !normalized.isEmpty, !result.contains(normalized) { result.append(normalized) }
        }
        // Named as in Conduit, renames included (AppState keeps the map).
        let names = UserDefaults.standard.dictionary(forKey: "conduit.knownProfileNames.v1") as? [String: String] ?? [:]
        return (unique.isEmpty ? ["default"] : unique).map {
            ConduitProfileEntity(id: $0, displayName: names[$0] ?? ($0 == "default" ? AppLocalization.string("Default") : $0))
        }
    }
}
