// IOS15TipKitCompat.swift
// TipKit arrived in iOS 17. The iOS 15 build gets a minimal, inert stand-in:
// no tip ever displays (shouldDisplayUpdates is an empty stream), invalidation
// does nothing and TipView draws nothing. The files that imported TipKit use
// these types through the Conduit module instead.

import SwiftUI

enum TipInvalidationReason {
    case actionPerformed
    case tipClosed
    case displayDurationExceeded
    case appRestart
}

protocol Tip {
    var title: Text { get }
    var message: Text? { get }
    var image: Image? { get }
    var shouldDisplayUpdates: AsyncStream<Bool> { get }
    func invalidate(reason: TipInvalidationReason)
}

extension Tip {
    var image: Image? { nil }
    var id: String { String(describing: Self.self) }
    /// Tips never display on iOS 15: the stream ends at once.
    var shouldDisplayUpdates: AsyncStream<Bool> { AsyncStream { $0.finish() } }
    func invalidate(reason: TipInvalidationReason) {}
}

struct TipView<TipType: Tip>: View {
    let tip: TipType

    init(_ tip: TipType, arrowEdge: Edge? = nil) {
        self.tip = tip
    }

    var body: some View {
        EmptyView()
    }
}

struct TipViewStyleTip {
    func invalidate(reason: TipInvalidationReason) {}
}

struct TipViewStyleConfiguration {
    var title: Text = Text(verbatim: "")
    var message: Text?
    var image: Image?
    var tip = TipViewStyleTip()
}

protocol TipViewStyle {
    associatedtype Body: View
    typealias Configuration = TipViewStyleConfiguration
    func makeBody(configuration: Configuration) -> Body
}

extension View {
    func tipViewStyle<S: TipViewStyle>(_ style: S) -> some View { self }
}

enum Tips {
    static func configure() throws {}
    static func hideAllTipsForTesting() {}
}
