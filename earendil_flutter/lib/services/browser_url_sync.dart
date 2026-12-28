import 'package:earendil_client/earendil_client.dart';

import 'browser_url_sync_stub.dart'
    if (dart.library.js_interop) 'browser_url_sync_web.dart' as impl;

/// Reads initial `?entity=` and `?asOf=` query parameters from the current URL.
({String? entityId, String? asOf}) readInitialUrlParams() =>
    impl.readInitialUrlParams();

/// Updates the browser address bar with `?entity=<uuid>&asOf=<preset>` without
/// reloading the page (Wasm-safe via `package:web`).
void syncBrowserUrl({UuidValue? entityId, String? asOfPreset}) =>
    impl.syncBrowserUrl(entityId: entityId, asOfPreset: asOfPreset);

/// Builds a shareable deep link URL for the focused entity and optional as-of preset.
String buildShareableUrl({required UuidValue entityId, String? asOfPreset}) =>
    impl.buildShareableUrl(entityId: entityId, asOfPreset: asOfPreset);
