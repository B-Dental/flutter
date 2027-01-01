import 'dart:js_interop';

@JS('BACKEND_URL')
external String? get _backendUrl;

/// The backend set through BACKEND_URL (see web/config.js), or null.
String? get configuredUrl {
  final value = _backendUrl;
  return value == null || value.isEmpty ? null : value;
}
