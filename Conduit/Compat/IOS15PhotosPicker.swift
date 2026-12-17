// IOS15PhotosPicker.swift
// PhotosPicker / PhotosPickerItem / `.photosPicker(...)` (iOS 16 SwiftUI)
// over PHPickerViewController (iOS 14), plus AVAssetImageGenerator.image(at:).
// The app's PickedMediaFile loads through PhotosPickerItem.loadTransferable
// by type check, since Transferable/CoreTransferable is iOS 16.

import AVFoundation
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

// MARK: - PhotosPickerItem

public struct PhotosPickerItem: Equatable {
    let provider: NSItemProvider
    init(provider: NSItemProvider) {
        self.provider = provider
    }

    init(_ result: PHPickerResult) {
        self.provider = result.itemProvider
    }

    public var supportedContentTypes: [UTType] {
        provider.registeredTypeIdentifiers.compactMap { UTType($0) }
    }

    public static func == (lhs: PhotosPickerItem, rhs: PhotosPickerItem) -> Bool {
        lhs.provider === rhs.provider
    }

    private func firstTypeIdentifier(conformingTo types: [UTType]) -> String? {
        for type in types {
            for identifier in provider.registeredTypeIdentifiers
            where UTType(identifier)?.conforms(to: type) == true {
                return identifier
            }
        }
        return nil
    }

    /// Data, or the app's PickedMediaFile, from the item provider.
    public func loadTransferable<T>(type: T.Type) async throws -> T? {
        if T.self == Data.self {
            guard let identifier = firstTypeIdentifier(conformingTo: [.image, .movie, .data]) else { return nil }
            let data: Data? = try await withCheckedThrowingContinuation { continuation in
                provider.loadDataRepresentation(forTypeIdentifier: identifier) { data, error in
                    if let data {
                        continuation.resume(returning: data)
                    } else {
                        continuation.resume(throwing: error ?? URLError(.cannotDecodeContentData))
                    }
                }
            }
            return data as? T
        }
        if T.self == PickedMediaFile.self {
            guard let identifier = firstTypeIdentifier(conformingTo: [.movie, .image]) else { return nil }
            let file: PickedMediaFile? = try await withCheckedThrowingContinuation { continuation in
                provider.loadFileRepresentation(forTypeIdentifier: identifier) { url, error in
                    if let error {
                        continuation.resume(throwing: error)
                        return
                    }
                    guard let url else {
                        continuation.resume(returning: nil)
                        return
                    }
                    // The provider's file is deleted when this handler returns:
                    // stage (copy) it here.
                    do {
                        continuation.resume(returning: try PickedMediaFile.stage(url))
                    } catch {
                        continuation.resume(throwing: error)
                    }
                }
            }
            return file as? T
        }
        return nil
    }
}

// MARK: - PHPicker plumbing

struct IOS15PHPickerHost: UIViewControllerRepresentable {
    let configuration: PHPickerConfiguration
    let onPick: ([PHPickerResult]) -> Void

    func makeUIViewController(context: Context) -> PHPickerViewController {
        let controller = PHPickerViewController(configuration: configuration)
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }

    final class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let onPick: ([PHPickerResult]) -> Void

        init(onPick: @escaping ([PHPickerResult]) -> Void) {
            self.onPick = onPick
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            onPick(results)
        }
    }
}

// MARK: - PhotosPicker (single and multiple selection)

public struct PhotosPicker<Label: View>: View {
    public enum Selection {
        case single(Binding<PhotosPickerItem?>)
        case multiple(Binding<[PhotosPickerItem]>, maxCount: Int?)
    }

    let selection: Selection
    let filter: PHPickerFilter
    let encoding: PHPickerConfiguration.AssetRepresentationMode
    let label: () -> Label

    @State private var presenting = false

    public init(
        selection: Binding<PhotosPickerItem?>,
        matching filter: PHPickerFilter = .images,
        preferredItemEncoding: PHPickerConfiguration.AssetRepresentationMode = .automatic,
        @ViewBuilder label: @escaping () -> Label
    ) {
        self.selection = .single(selection)
        self.filter = filter
        self.encoding = preferredItemEncoding
        self.label = label
    }

    public init(
        selection: Binding<[PhotosPickerItem]>,
        maxSelectionCount: Int? = nil,
        selectionBehavior: PhotosPickerSelectionBehavior = .default,
        matching filter: PHPickerFilter = .images,
        preferredItemEncoding: PHPickerConfiguration.AssetRepresentationMode = .automatic,
        @ViewBuilder label: @escaping () -> Label
    ) {
        self.selection = .multiple(selection, maxCount: maxSelectionCount)
        self.filter = filter
        self.encoding = preferredItemEncoding
        self.label = label
    }

    public var body: some View {
        Button {
            presenting = true
        } label: {
            label()
        }
        .sheet(isPresented: $presenting) {
            IOS15PHPickerHost(configuration: configuration) { results in
                apply(results)
            }
            .ignoresSafeArea()
        }
    }

    private var configuration: PHPickerConfiguration {
        var config = PHPickerConfiguration()
        config.filter = filter
        config.preferredAssetRepresentationMode = encoding
        switch selection {
        case .single:
            config.selectionLimit = 1
        case .multiple(_, let maxCount):
            config.selectionLimit = maxCount ?? 0
        }
        return config
    }

    private func apply(_ results: [PHPickerResult]) {
        let items = results.map { PhotosPickerItem($0) }
        switch selection {
        case .single(let binding):
            binding.wrappedValue = items.first
        case .multiple(let binding, _):
            binding.wrappedValue = items
        }
    }
}

public enum PhotosPickerSelectionBehavior {
    case `default`, ordered, continuous
}

// MARK: - .photosPicker(isPresented:selection:...)

extension View {
    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public func photosPicker(
        isPresented: Binding<Bool>,
        selection: Binding<PhotosPickerItem?>,
        matching filter: PHPickerFilter = .images,
        preferredItemEncoding: PHPickerConfiguration.AssetRepresentationMode = .automatic
    ) -> some View {
        sheet(isPresented: isPresented) {
            IOS15PHPickerHost(configuration: Self.phpickerConfiguration(maxCount: 1, filter: filter, encoding: preferredItemEncoding)) { results in
                selection.wrappedValue = results.first.map { PhotosPickerItem($0) }
            }
            .ignoresSafeArea()
        }
    }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public func photosPicker(
        isPresented: Binding<Bool>,
        selection: Binding<[PhotosPickerItem]>,
        maxSelectionCount: Int? = nil,
        selectionBehavior: PhotosPickerSelectionBehavior = .default,
        matching filter: PHPickerFilter = .images,
        preferredItemEncoding: PHPickerConfiguration.AssetRepresentationMode = .automatic
    ) -> some View {
        sheet(isPresented: isPresented) {
            IOS15PHPickerHost(configuration: Self.phpickerConfiguration(maxCount: maxSelectionCount, filter: filter, encoding: preferredItemEncoding)) { results in
                selection.wrappedValue = results.map { PhotosPickerItem($0) }
            }
            .ignoresSafeArea()
        }
    }

    private static func phpickerConfiguration(
        maxCount: Int?,
        filter: PHPickerFilter,
        encoding: PHPickerConfiguration.AssetRepresentationMode
    ) -> PHPickerConfiguration {
        var config = PHPickerConfiguration()
        config.filter = filter
        config.preferredAssetRepresentationMode = encoding
        config.selectionLimit = maxCount ?? 0
        return config
    }
}

// MARK: - AVAssetImageGenerator.image(at:) (iOS 16)

extension AVAssetImageGenerator {
    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    public func image(at time: CMTime) async throws -> (image: CGImage, actualTime: CMTime) {
        var actual = CMTime.zero
        let image = try copyCGImage(at: time, actualTime: &actual)
        return (image, actual)
    }
}
