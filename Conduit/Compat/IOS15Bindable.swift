// IOS15Bindable.swift
// SwiftUI's @Bindable (iOS 17) is a dynamic-member wrapper around an
// @Observable object that vends `Binding`s from writable key paths. The
// iOS 15 target supplies the same surface over any class reference.

import SwiftUI

@available(iOS, introduced: 13.0, obsoleted: 17.0)
@propertyWrapper
@dynamicMemberLookup
public struct Bindable<Value> {
    public var wrappedValue: Value

    public init(wrappedValue: Value) {
        self.wrappedValue = wrappedValue
    }

    public var projectedValue: Bindable<Value> { self }

    public subscript<Subject>(
        dynamicMember keyPath: ReferenceWritableKeyPath<Value, Subject>
    ) -> Binding<Subject> {
        Binding(
            get: { wrappedValue[keyPath: keyPath] },
            set: { wrappedValue[keyPath: keyPath] = $0 }
        )
    }
}
