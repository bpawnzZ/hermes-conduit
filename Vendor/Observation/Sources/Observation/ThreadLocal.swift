// Pure-Swift replacement for the stdlib's thread-local C++ helpers.

import Foundation

struct _ThreadLocal {
  private static let key = "swift.observation.tls"

  static var value: UnsafeMutableRawPointer? {
    get {
      guard let number = Thread.current.threadDictionary[key] as? NSNumber else { return nil }
      return UnsafeMutableRawPointer(bitPattern: number.uint64Value)
    }
    set {
      if let newValue {
        Thread.current.threadDictionary[key] = NSNumber(value: UInt(bitPattern: newValue))
      } else {
        Thread.current.threadDictionary.removeObject(forKey: key)
      }
    }
  }
}
