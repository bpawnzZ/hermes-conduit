// IOS15Navigation.swift
// iOS 16 navigation API on iOS 15: `NavigationStack` and the
// `navigationDestination` modifiers map onto NavigationStackBackport, which
// drives a UINavigationController. The SwiftUI versions are marked iOS 16/17,
// so at a 15.0 deployment target these are the only candidates.

import SwiftUI
import NavigationStackBackport

public struct NavigationStack<Root: View>: View {
    private let content: AnyView

    public init(@ViewBuilder root: () -> Root) {
        content = AnyView(NavigationStackBackport.NavigationStack<NavigationStackBackport.NavigationPath, Root>(root: root))
    }

    public init<Data>(
        path: Binding<Data>,
        @ViewBuilder root: () -> Root
    ) where Data: MutableCollection, Data: RandomAccessCollection, Data: RangeReplaceableCollection, Data.Element: Hashable {
        content = AnyView(NavigationStackBackport.NavigationStack(path: path, root: root))
    }

    public var body: some View { content }
}

extension View {
    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @ViewBuilder
    public func navigationDestination<D: Hashable, C: View>(
        for data: D.Type,
        @ViewBuilder destination: @escaping (D) -> C
    ) -> some View {
        backport.navigationDestination(for: data, destination: destination)
    }

    @available(iOS, introduced: 13.0, obsoleted: 16.0)
    @ViewBuilder
    public func navigationDestination<C: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder destination: @escaping () -> C
    ) -> some View {
        backport.navigationDestination(isPresented: isPresented, destination: destination)
    }

    @available(iOS, introduced: 13.0, obsoleted: 17.0)
    @ViewBuilder
    public func navigationDestination<D: Hashable, C: View>(
        item: Binding<D?>,
        @ViewBuilder destination: @escaping (D) -> C
    ) -> some View {
        backport.navigationDestination(item: item, destination: destination)
    }
}
