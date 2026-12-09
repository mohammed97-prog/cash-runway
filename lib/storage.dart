import 'dart:js_interop';

const _key = 'cash_runway_state';

@JS('localStorage')
external JSObject get _localStorage;

extension type _Storage(JSObject _) implements JSObject {
  external String? getItem(String key);
  external void setItem(String key, String value);
}

/// The state saved in the browser, or null on a first visit or when the
/// browser has no storage to give.
String? readSavedState() {
  try {
    return _Storage(_localStorage).getItem(_key);
  } catch (_) {
    return null;
  }
}

void writeState(String json) {
  try {
    _Storage(_localStorage).setItem(_key, json);
  } catch (_) {
    // Storage can be full or blocked; the app still works without it.
  }
}
