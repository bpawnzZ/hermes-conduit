// IOS15LayoutAndPlatformShims.swift
// AnyLayout + HStackLayout/VStackLayout (iOS 16 Layout containers) as crisp
// iOS 15 HStack/VStack wrappers, plus the small UIKit/Foundation 16+ APIs the
// app uses.

import SwiftUI
import UIKit

// MARK: - AnyLayout / HStackLayout / VStackLayout (iOS 16)

public struct HStackLayout: Equatable {
    public var alignment: VerticalAlignment
    public var spacing: CGFloat?

    public init(alignment: VerticalAlignment = .center, spacing: CGFloat? = nil) {
        self.alignment = alignment
        self.spacing = spacing
    }
}

public struct VStackLayout: Equatable {
    public var alignment: HorizontalAlignment
    public var spacing: CGFloat?

    public init(alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil) {
        self.alignment = alignment
        self.spacing = spacing
    }
}

public struct AnyLayout: Equatable {
    enum Storage: Equatable {
        case horizontal(HStackLayout)
        case vertical(VStackLayout)
    }

    private let storage: Storage

    public init(_ layout: HStackLayout) { storage = .horizontal(layout) }
    public init(_ layout: VStackLayout) { storage = .vertical(layout) }

    /// Layout's callAsFunction: the container the app draws with.
    @ViewBuilder
    public func callAsFunction<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        switch storage {
        case .horizontal(let layout):
            HStack(alignment: layout.alignment, spacing: layout.spacing) { content() }
        case .vertical(let layout):
            VStack(alignment: layout.alignment, spacing: layout.spacing) { content() }
        }
    }
}

// MARK: - Window env (iOS 16/17)

public struct OpenWindowAction {
    public func callAsFunction(id: String) {}
    public func callAsFunction<D: Hashable>(id: String, value: D) {}
    public func callAsFunction<D: Hashable>(value: D) {}
}

public struct DismissWindowAction {
    public func callAsFunction() {}
    public func callAsFunction(id: String) {}
}

extension EnvironmentValues {
    public var supportsMultipleWindows: Bool {
        get { false }
        set {}
    }

    public var openWindow: OpenWindowAction {
        get { OpenWindowAction() }
        set {}
    }

    public var dismissWindow: DismissWindowAction {
        get { DismissWindowAction() }
        set {}
    }
}

// MARK: - Foundation/UIKit 16+ shims

public enum URLDirectoryHint {
    case inferFromPath, isDirectory, notDirectory
}

extension URL {
    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public func appending(path: String, directoryHint: URLDirectoryHint = .inferFromPath) -> URL {
        appendingPathComponent(path, isDirectory: directoryHint == .isDirectory)
    }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public func appending(path: String) -> URL {
        appendingPathComponent(path)
    }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public func host(percentEncoded: Bool = true) -> String? { host }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public func path(percentEncoded: Bool = true) -> String { path }
}

extension UIApplication {
    /// iOS 16's settings deep link: iOS 15 opens the app's own settings page.
    public static var openNotificationSettingsURLString: String {
        UIApplication.openSettingsURLString
    }
}

extension UNUserNotificationCenter {
    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public func setBadgeCount(_ count: Int) async throws {
        await MainActor.run {
            UIApplication.shared.applicationIconBadgeNumber = count
        }
    }
}

// MARK: - Orientation (UIWindowScene iOS 16)

public struct IOS15GeometryPreferences {
    let interfaceOrientations: UIInterfaceOrientationMask

    public static func iOS(interfaceOrientations: UIInterfaceOrientationMask) -> IOS15GeometryPreferences {
        IOS15GeometryPreferences(interfaceOrientations: interfaceOrientations)
    }
}

extension UIWindowScene {
    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public func requestGeometryUpdate(_ preferences: IOS15GeometryPreferences, errorHandler: ((Error) -> Void)? = nil) {
        let device = UIDevice.current
        if preferences.interfaceOrientations.contains(.landscape) && !preferences.interfaceOrientations.contains(.portrait) {
            device.setValue(UIInterfaceOrientation.landscapeRight.rawValue, forKey: "orientation")
        } else if preferences.interfaceOrientations.contains(.portrait) {
            device.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
        }
        UIViewController.attemptRotationToDeviceOrientation()
    }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public func setNeedsUpdateOfSupportedInterfaceOrientations() {}
}

extension UIViewController {
    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public func setNeedsUpdateOfSupportedInterfaceOrientations() {
        setNeedsStatusBarAppearanceUpdate()
    }
}

// MARK: - MenuStyle.button (iOS 16)

public struct IOS15ButtonMenuStyle: MenuStyle {
    public init() {}
    public func makeBody(configuration: Configuration) -> some View {
        DefaultMenuStyle().makeBody(configuration: configuration)
    }
}

extension MenuStyle where Self == IOS15ButtonMenuStyle {
    public static var button: IOS15ButtonMenuStyle { IOS15ButtonMenuStyle() }
}
