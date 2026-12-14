import 'dart:js_interop';

const _storageKey = 'belongings.records';

@JS('window.localStorage')
external BrowserStorage get _storage;

extension type BrowserStorage(JSObject _) implements JSObject {
  external String? getItem(String key);
  external void setItem(String key, String value);
}

String? readRecords() => _storage.getItem(_storageKey);

void writeRecords(String records) {
  _storage.setItem(_storageKey, records);
}
