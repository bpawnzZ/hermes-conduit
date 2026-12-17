// IOS15Compat.swift
// Compile-time backports of the SwiftUI API Conduit uses from iOS 16+ so the
// app can keep its iOS 15 deployment target. Each member is obsoleted on the
// OS that ships the real API, or is only used when the real one is missing.
//
// Nothing here reimplements system frameworks: it is small SwiftUI glue that
// maps the newer modifier signatures onto iOS 15 primitives.

import SwiftUI
import UIKit

// MARK: - onChange(of:initial:_:) (iOS 17)

extension View {
    /// iOS 17's two-argument `onChange`. The iOS 14 `onChange(of:perform:)`
    /// takes a one-argument closure, so the arity picks the right overload.
    @available(iOS, introduced: 13.0, obsoleted: 17.0)
    @warn_unqualified_access
    public func onChange<V: Equatable>(
        of value: V,
        initial: Bool = false,
        _ action: @escaping (_ oldValue: V, _ newValue: V) -> Void
    ) -> some View {
        modifier(IOS15OnChangeModifier(value: value, initial: initial, action: action))
    }

    /// iOS 17 also has a one-argument `onChange`; without it the compiler ranks
    /// the deprecated iOS 14 `onChange(of:perform:)` below SwiftUI's iOS 17
    /// overload and errors on the availability.
    @available(iOS, introduced: 13.0, obsoleted: 17.0)
    @warn_unqualified_access
    public func onChange<V: Equatable>(
        of value: V,
        initial: Bool = false,
        _ action: @escaping (_ newValue: V) -> Void
    ) -> some View {
        modifier(IOS15OnChangeModifier(value: value, initial: initial, action: { _, new in action(new) }))
    }
}

private struct IOS15OnChangeModifier<V: Equatable>: ViewModifier {
    let value: V
    let initial: Bool
    let action: (V, V) -> Void
    @State private var last: V?

    func body(content: Content) -> some View {
        content
            .onAppear {
                if last == nil {
                    last = value
                    if initial { action(value, value) }
                }
            }
            .onChange(of: value) { newValue in
                let old = last ?? newValue
                last = newValue
                if old != newValue { action(old, newValue) }
            }
    }
}

// MARK: - onGeometryChange(for:of:action:) (iOS 18)

extension View {
    @available(iOS, introduced: 13.0, obsoleted: 18.0)
    @warn_unqualified_access
    public func onGeometryChange<T: Equatable>(
        for type: T.Type,
        of transform: @escaping (GeometryProxy) -> T,
        action: @escaping (T) -> Void
    ) -> some View {
        modifier(IOS15GeometryChangeModifier(transform: transform, action: action))
    }
}

private struct IOS15GeometryChangeModifier<T: Equatable>: ViewModifier {
    let transform: (GeometryProxy) -> T
    let action: (T) -> Void

    func body(content: Content) -> some View {
        content.background(
            GeometryReader { proxy in
                Color.clear.task(id: transform(proxy)) {
                    action(transform(proxy))
                }
            }
        )
    }
}

// MARK: - ContentUnavailableView (iOS 17)

public struct ContentUnavailableView<Label: View, Description: View, Actions: View>: View {
    private let label: Label
    private let description: Description
    private let actions: Actions

    public init(
        @ViewBuilder label: () -> Label,
        @ViewBuilder description: () -> Description = { EmptyView() },
        @ViewBuilder actions: () -> Actions = { EmptyView() }
    ) {
        self.label = label()
        self.description = description()
        self.actions = actions()
    }

    public init(
        _ title: LocalizedStringKey,
        systemImage name: String,
        description: Text? = nil
    ) where Label == SwiftUI.Label<Text, Image>, Description == Text?, Actions == EmptyView {
        self.init(label: { SwiftUI.Label { SwiftUI.Text(title) } icon: { SwiftUI.Image(systemName: name) } }, description: { description })
    }

    public init<S: StringProtocol>(
        _ title: S,
        systemImage name: String,
        description: Text? = nil
    ) where Label == SwiftUI.Label<Text, Image>, Description == Text?, Actions == EmptyView {
        self.init(label: { SwiftUI.Label { SwiftUI.Text(title) } icon: { SwiftUI.Image(systemName: name) } }, description: { description })
    }

    public init(
        _ title: LocalizedStringKey,
        image name: String,
        description: Text? = nil
    ) where Label == SwiftUI.Label<Text, Image>, Description == Text?, Actions == EmptyView {
        self.init(label: { SwiftUI.Label { SwiftUI.Text(title) } icon: { SwiftUI.Image(name) } }, description: { description })
    }

    public init<S: StringProtocol>(
        _ title: S,
        image name: String,
        description: Text? = nil
    ) where Label == SwiftUI.Label<Text, Image>, Description == Text?, Actions == EmptyView {
        self.init(label: { SwiftUI.Label { SwiftUI.Text(title) } icon: { SwiftUI.Image(name) } }, description: { description })
    }

    public var body: some View {
        VStack(spacing: 12) {
            label
                .font(.title2)
                .foregroundStyle(.secondary)
            // Optional<Text> is itself a View in SwiftUI, so nil renders nothing.
            description
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            actions
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - presentationDetents (iOS 16)

public struct PresentationDetent: Hashable {
    public enum Kind: Hashable {
        case medium
        case large
        case fraction(CGFloat)
        case height(CGFloat)
        case custom(String)
    }

    public let kind: Kind
    public init(kind: Kind) { self.kind = kind }

    public static let medium = PresentationDetent(kind: .medium)
    public static let large = PresentationDetent(kind: .large)
    public static func fraction(_ value: CGFloat) -> PresentationDetent { .init(kind: .fraction(value)) }
    public static func height(_ value: CGFloat) -> PresentationDetent { .init(kind: .height(value)) }
    public static func custom(_ value: String) -> PresentationDetent { .init(kind: .custom(value)) }
}

extension View {
    /// No-op: iOS 15 sheets are always full height.
    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func presentationDetents(_ detents: Set<PresentationDetent>) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func presentationDetents(_ detents: Set<PresentationDetent>, selection: Binding<PresentationDetent>) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func presentationDragIndicator(_ visibility: Visibility) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func presentationBackground<S: ShapeStyle>(_ style: S) -> some View { self }
}

// MARK: - LabeledContent (iOS 16)

public struct LabeledContent<Label: View, Content: View>: View {
    private let label: Label
    private let content: Content

    public init(
        @ViewBuilder label: () -> Label,
        @ViewBuilder content: () -> Content
    ) {
        self.label = label()
        self.content = content()
    }

    public init(
        _ title: LocalizedStringKey,
        @ViewBuilder content: () -> Content
    ) where Label == Text {
        self.label = Text(title)
        self.content = content()
    }

    public init<S: StringProtocol>(
        _ title: S,
        @ViewBuilder content: () -> Content
    ) where Label == Text {
        self.label = Text(title)
        self.content = content()
    }

    public init(_ title: LocalizedStringKey, value: String) where Label == Text, Content == Text {
        self.label = Text(title)
        self.content = Text(value)
    }

    public init<S: StringProtocol>(_ title: S, value: String) where Label == Text, Content == Text {
        self.label = Text(title)
        self.content = Text(value)
    }

    public var body: some View {
        HStack {
            label
                .foregroundStyle(.secondary)
            Spacer(minLength: 8)
            content
        }
    }
}

// MARK: - ShareLink (iOS 16)

public struct ShareLink<Item, Label: View>: View {
    private let item: Item
    private let subject: Text?
    private let message: Text?
    private let label: Label

    public init(item: Item, subject: Text? = nil, message: Text? = nil, @ViewBuilder label: () -> Label) {
        self.item = item
        self.subject = subject
        self.message = message
        self.label = label()
    }

    public var body: some View {
        Button(action: present) { label }
    }

    private func present() {
        if let url = item as? URL {
            MediaPreviewPresenter.shared.presentShare(link: url)
        } else if let text = item as? String {
            if let staged = MediaPreviewPresenter.stage(text: text, filename: "Share.txt") {
                MediaPreviewPresenter.shared.presentShare(fileURL: staged.file)
            }
        }
    }
}

