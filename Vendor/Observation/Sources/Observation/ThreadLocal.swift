// Pure-Swift replacement for the stdlib's thread-local C++ helpers.
// No Foundation here: Foundation's swiftmodule depends on Observation on
// this toolchain, and Observation -> Foundation -> Observation is a module
// dependency cycle the build rejects.

import Darwin

private let _tlsKey: pthread_key_t = {
  var key = pthread_key_t()
  precondition(pthread_key_create(&key, nil) == 0, "pthread_key_create failed")
  return key
}()

struct _ThreadLocal {
  static var value: UnsafeMutableRawPointer? {
    get { pthread_getspecific(_tlsKey) }
    set {
      let result = pthread_setspecific(_tlsKey, newValue)
      precondition(result == 0, "pthread_setspecific failed")
    }
  }
}
