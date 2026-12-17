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
    public var proposedSize: ProposedViewSize = .unspecified

    public init(content: Content) { self.content = content }

    public var uiImage: UIImage? {
        let renderer = UIGraphicsImageRenderer(size: proposedSize.size, format: format)
        return renderer.image { _ in
            let controller = UIHostingController(rootView: content)
            controller.view.bounds = CGRect(origin: .zero, size: proposedSize.size)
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

public struct ProposedViewSize: Equatable {
    public var width: CGFloat?
    public var height: CGFloat?

    public init(width: CGFloat? = nil, height: CGFloat? = nil) {
        self.width = width
        self.height = height
    }

    public static let unspecified = ProposedViewSize()
    public static let zero = ProposedViewSize(width: 0, height: 0)
    public static let infinity = ProposedViewSize(width: .infinity, height: .infinity)

    public var size: CGSize {
        CGSize(width: width ?? 0, height: height ?? 0)
    }
}
