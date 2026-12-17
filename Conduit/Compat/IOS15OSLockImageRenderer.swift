// IOS15OSLockImageRenderer.swift
// Backports of two iOS 16 OS/SwiftUI types the app uses: os's
// OSAllocatedUnfairLock (a plain mutex here) and SwiftUI's ImageRenderer
// (a UIHostingController draw into UIGraphicsImageRenderer).

import Foundation
import os
import SwiftUI
import UIKit

// MARK: - OSAllocatedUnfairLock (os, iOS 16)

public final class OSAllocatedUnfairLock<State>: @unchecked Sendable {
    private let mutex = NSRecursiveLock()
    private var state: State

    public init(initialState: State) { self.state = initialState }
    public init(uncheckedState: State) { self.state = uncheckedState }

    public func withLock<R>(_ body: (inout State) throws -> R) rethrows -> R {
        mutex.lock()
        defer { mutex.unlock() }
        return try body(&state)
    }

    public func withLockUnchecked<R>(_ body: (inout State) throws -> R) rethrows -> R {
        mutex.lock()
        defer { mutex.unlock() }
        return try body(&state)
    }

    public func withLockIfAvailable<R>(_ body: (inout State) throws -> R) rethrows -> R? {
        guard mutex.try() else { return nil }
        defer { mutex.unlock() }
        return try body(&state)
    }

    public func withLockIfAvailableUnchecked<R>(_ body: (inout State) throws -> R) rethrows -> R? {
        try withLockIfAvailable(body)
    }
}

// MARK: - ImageRenderer (SwiftUI, iOS 16)

@MainActor
public final class ImageRenderer<Content: View> {
    private let content: Content
    public var scale: CGFloat = UIScreen.main.scale
    public var isOpaque: Bool = false
    /// No ProposedViewSize on iOS 15: the caller's canvas size, or the screen.
    public var renderSize: CGSize = UIScreen.main.bounds.size

    public init(content: Content) { self.content = content }

    public var uiImage: UIImage? {
        let renderer = UIGraphicsImageRenderer(size: renderSize, format: format)
        return renderer.image { _ in
            let controller = UIHostingController(rootView: content)
            controller.view.bounds = CGRect(origin: .zero, size: renderSize)
            controller.view.backgroundColor = .clear
            controller.view.isOpaque = isOpaque
            controller.view.layoutIfNeeded()
            controller.view.layer.render(in: UIGraphicsGetCurrentContext()!)
        }
    }

    public var cgImage: CGImage? { uiImage?.cgImage }

    private var format: UIGraphicsImageRendererFormat {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = isOpaque
        return format
    }
}
