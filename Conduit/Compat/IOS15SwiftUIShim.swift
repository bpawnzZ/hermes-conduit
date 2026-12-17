// IOS15SwiftUIShim.swift
// SwiftUI 16/17/18 modifiers and small types the app uses, backported for an
// iOS 15 deployment target. Each member is `obsoleted` on the OS that ships
// the real API, so a future build for iOS 16+ would pick SwiftUI's instead.
// Most of these are visual refinements with no iOS 15 equivalent (scroll
// behaviour, toolbar visibility, symbol effects): they compile to no-ops or to
// the closest iOS 15 primitive and the layout still works.

import SwiftUI
import UIKit
import AVFAudio

// MARK: - supporting types

public struct ToolbarPlacement: Equatable, Sendable {
    public let name: String
    public static let automatic = ToolbarPlacement(name: "automatic")
    public static let navigationBar = ToolbarPlacement(name: "navigationBar")
    public static let tabBar = ToolbarPlacement(name: "tabBar")
    public static let bottomBar = ToolbarPlacement(name: "bottomBar")
}

public struct ScrollBounceBehavior: Equatable, Sendable {
    public let name: String
    public static let automatic = ScrollBounceBehavior(name: "automatic")
    public static let always = ScrollBounceBehavior(name: "always")
    public static let basedOnSize = ScrollBounceBehavior(name: "basedOnSize")
}

public enum ScrollDismissesKeyboardMode: Equatable, Sendable {
    case automatic, immediately, interactively, never
}

public struct ScrollTargetBehavior: Equatable, Sendable {
    public let name: String
    public static let paging = ScrollTargetBehavior(name: "paging")
    public static let viewAligned = ScrollTargetBehavior(name: "viewAligned")
}

public struct ScrollIndicatorVisibility: Equatable, Sendable {
    public let name: String
    public static let automatic = ScrollIndicatorVisibility(name: "automatic")
    public static let visible = ScrollIndicatorVisibility(name: "visible")
    public static let hidden = ScrollIndicatorVisibility(name: "hidden")
    public static let never = ScrollIndicatorVisibility(name: "never")
}

public struct MenuOrder: Equatable, Sendable {
    public let name: String
    public static let automatic = MenuOrder(name: "automatic")
    public static let fixed = MenuOrder(name: "fixed")
    public static let priority = MenuOrder(name: "priority")
}

public struct MenuActionDismissBehavior: Equatable, Sendable {
    public let name: String
    public static let automatic = MenuActionDismissBehavior(name: "automatic")
    public static let disabled = MenuActionDismissBehavior(name: "disabled")
    public static let enabled = MenuActionDismissBehavior(name: "enabled")
}

public struct PresentationAdaptation: Equatable, Sendable {
    public let name: String
    public static let automatic = PresentationAdaptation(name: "automatic")
    public static let none = PresentationAdaptation(name: "none")
    public static let popover = PresentationAdaptation(name: "popover")
    public static let fullScreenCover = PresentationAdaptation(name: "fullScreenCover")
    public static let sheet = PresentationAdaptation(name: "sheet")
}

public struct AnimationCompletionCriteria: Equatable, Sendable {
    public static let logicallyComplete = AnimationCompletionCriteria()
    public static let removed = AnimationCompletionCriteria()
}

public struct KeyPress: Equatable, Sendable {
    public struct Result: Equatable, Sendable {
        public let handled: Bool
        public static let handled = Result(handled: true)
        public static let ignored = Result(handled: false)
    }
    public static let handled = Result.handled
    public static let ignored = Result.ignored
}

public struct IOS15SymbolEffect: Equatable, Sendable {
    public let name: String
    public static let pulse = IOS15SymbolEffect(name: "pulse")
    public static let replace = IOS15SymbolEffect(name: "replace")
    public static let bounce = IOS15SymbolEffect(name: "bounce")
}

public struct IOS15SymbolEffectOptions: Equatable, Sendable {
    public let name: String
    public static let `default` = IOS15SymbolEffectOptions(name: "default")
    public static let repeating = IOS15SymbolEffectOptions(name: "repeating")
    public static let nonRepeating = IOS15SymbolEffectOptions(name: "nonRepeating")
}

public struct ContentTransition: Equatable, Sendable {
    public let name: String
    public static let identity = ContentTransition(name: "identity")
    public static let opacity = ContentTransition(name: "opacity")
    public static let interpolate = ContentTransition(name: "interpolate")
    public static func symbolEffect(_ effect: IOS15SymbolEffect) -> ContentTransition {
        ContentTransition(name: "symbolEffect:\(effect.name)")
    }
    public static func numericText(value: Double = 0) -> ContentTransition {
        ContentTransition(name: "numericText")
    }
    public static func numericText(countsDown: Bool) -> ContentTransition {
        ContentTransition(name: "numericText")
    }
}

// MARK: - scrolling

extension View {
    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func scrollContentBackground(_ visibility: Visibility) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func scrollDismissesKeyboard(_ mode: ScrollDismissesKeyboardMode) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.4)
    @warn_unqualified_access
    public func scrollBounceBehavior(_ behavior: ScrollBounceBehavior, axes: Axis.Set = [.vertical]) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 17.0)
    @warn_unqualified_access
    public func scrollTargetBehavior(_ behavior: ScrollTargetBehavior) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 17.0)
    @warn_unqualified_access
    public func scrollTargetLayout(isEnabled: Bool = true) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 17.0)
    @warn_unqualified_access
    public func scrollPosition<ID: Hashable>(id: Binding<ID?>, anchor: UnitPoint? = nil) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 17.0)
    @warn_unqualified_access
    public func scrollClipDisabled(_ disabled: Bool = true) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 17.0)
    @warn_unqualified_access
    public func defaultScrollAnchor(_ anchor: UnitPoint? = nil) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func scrollIndicators(_ visibility: ScrollIndicatorVisibility, axes: Axis.Set = [.vertical]) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 17.0)
    @warn_unqualified_access
    public func scrollIndicatorsFlash(onAppear: Bool) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 17.0)
    @warn_unqualified_access
    public func scrollIndicatorsFlash<T: Equatable>(trigger: T) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 17.0)
    @warn_unqualified_access
    public func safeAreaPadding(_ edges: Edge.Set = .all, _ length: CGFloat? = nil) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 17.0)
    @warn_unqualified_access
    public func safeAreaPadding(_ insets: EdgeInsets) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 17.0)
    @warn_unqualified_access
    public func containerRelativeFrame(_ axes: Axis.Set, alignment: Alignment = .center) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 17.0)
    @warn_unqualified_access
    public func containerRelativeFrame(
        _ axes: Axis.Set,
        alignment: Alignment = .center,
        _ length: @escaping (CGFloat, Axis) -> CGFloat
    ) -> some View { self }
}

// MARK: - toolbars, menus, presentation

extension View {
    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func toolbar(_ visibility: Visibility, for bars: ToolbarPlacement...) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func toolbarBackground<S: ShapeStyle>(_ style: S, for bars: ToolbarPlacement...) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func toolbarBackground(_ visibility: Visibility, for bars: ToolbarPlacement...) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func menuOrder(_ order: MenuOrder) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func menuActionDismissBehavior(_ behavior: MenuActionDismissBehavior) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.4)
    @warn_unqualified_access
    public func presentationCompactAdaptation(_ adaptation: PresentationAdaptation) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func persistentSystemOverlays(_ visibility: Visibility) -> some View { self }
}

// MARK: - text, fonts, effects

extension View {
    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func italic(_ isActive: Bool = true) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func tracking(_ tracking: CGFloat) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func kerning(_ kerning: CGFloat) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func strikethrough(_ isActive: Bool = true, color: Color? = nil) -> some View {
        // The iOS 15 Text overload carries the plain strikethrough; a colour
        // is only honoured on 16+.
        AnyView(self)
    }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func fontDesign(_ design: Font.Design?) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func lineLimit(_ limit: PartialRangeFrom<Int>) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func lineLimit(_ limit: PartialRangeThrough<Int>) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func lineLimit(_ limit: ClosedRange<Int>) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func lineLimit(_ limit: Int, reservesSpace: Bool) -> some View { lineLimit(limit) }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func contentTransition(_ transition: ContentTransition) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 17.0)
    @warn_unqualified_access
    public func symbolEffect(
        _ effect: IOS15SymbolEffect,
        options: IOS15SymbolEffectOptions = .default,
        isActive: Bool = true
    ) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 17.0)
    @warn_unqualified_access
    public func symbolEffect<T: Equatable>(
        _ effect: IOS15SymbolEffect,
        options: IOS15SymbolEffectOptions = .default,
        value: T
    ) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 17.0)
    @warn_unqualified_access
    public func onKeyPress(_ key: KeyEquivalent, action: @escaping () -> KeyPress.Result) -> some View { self }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @warn_unqualified_access
    public func accessibilityActions<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        _ = content()
        return self
    }
}

// MARK: - TextField axis (iOS 16)

extension TextField where Label == Text {
    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public init(_ titleKey: LocalizedStringKey, text: Binding<String>, axis: Axis) {
        self.init(titleKey, text: text)
    }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public init<S: StringProtocol>(_ title: S, text: Binding<String>, axis: Axis) {
        self.init(title, text: text)
    }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public init(_ titleKey: LocalizedStringKey, text: Binding<String>, prompt: Text?, axis: Axis) {
        self.init(titleKey, text: text, prompt: prompt)
    }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public init<S: StringProtocol>(_ title: S, text: Binding<String>, prompt: Text?, axis: Axis) {
        self.init(title, text: text, prompt: prompt)
    }
}

// MARK: - withAnimation completion (iOS 17)

@available(iOS, introduced: 13.0, obsoleted: 17.0)
public func withAnimation<Result>(
    _ animation: Animation? = .default,
    completionCriteria: AnimationCompletionCriteria = .logicallyComplete,
    _ body: () throws -> Result,
    completion: @escaping () -> Void
) rethrows -> Result {
    let result = try SwiftUI.withAnimation(animation, body)
    DispatchQueue.main.async(execute: completion)
    return result
}

// MARK: - AccessibilityNotification (iOS 17)

public enum AccessibilityNotification {
    public struct Announcement {
        let message: String
        public init(_ message: String) { self.message = message }
        public func post() {
            UIAccessibility.post(notification: .announcement, argument: message)
        }
    }

    public struct LayoutChanged {
        let element: AnyObject?
        public init(_ element: AnyObject? = nil) { self.element = element }
        public func post() {
            UIAccessibility.post(notification: .layoutChanged, argument: element)
        }
    }

    public struct ScreenChanged {
        let element: AnyObject?
        public init(_ element: AnyObject? = nil) { self.element = element }
        public func post() {
            UIAccessibility.post(notification: .screenChanged, argument: element)
        }
    }

    public struct PageScrolled {
        let page: Int
        public init(_ page: Int = 0) { self.page = page }
        public func post() {
            UIAccessibility.post(notification: .pageScrolled, argument: nil)
        }
    }
}

// MARK: - AVAudioApplication (AVFAudio, iOS 17)

public struct AVAudioApplicationRecordPermission: Equatable, Sendable {
    let value: AVAudioSession.RecordPermission

    public static let undetermined = AVAudioApplicationRecordPermission(value: .undetermined)
    public static let denied = AVAudioApplicationRecordPermission(value: .denied)
    public static let granted = AVAudioApplicationRecordPermission(value: .granted)

    public static func == (lhs: Self, rhs: Self) -> Bool { lhs.value == rhs.value }
}

public final class AVAudioApplication: @unchecked Sendable {
    public static let shared = AVAudioApplication()

    public static let inputMuteStateChangeNotification = Notification.Name("AVAudioApplicationInputMuteStateChangeNotification")

    private init() {}

    public var recordPermission: AVAudioApplicationRecordPermission {
        AVAudioApplicationRecordPermission(value: AVAudioSession.sharedInstance().recordPermission)
    }

    public static func requestRecordPermission() async -> Bool {
        await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    private var mutedStorage = false

    public var isInputMuted: Bool { mutedStorage }

    public func setInputMuted(_ muted: Bool) throws {
        mutedStorage = muted
    }
}
