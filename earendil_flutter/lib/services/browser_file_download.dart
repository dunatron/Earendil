import 'browser_file_download_stub.dart'
    if (dart.library.js_interop) 'browser_file_download_web.dart' as impl;

/// Triggers a Wasm-safe browser file download for text content (such as SVG or
/// Markdown). Returns `true` on web when the download was triggered, or `false`
/// on VM/test platforms so callers can offer a clipboard/dialog fallback.
bool downloadTextFile({
  required String filename,
  required String content,
  String mimeType = 'image/svg+xml;charset=utf-8',
}) =>
    impl.downloadTextFile(
      filename: filename,
      content: content,
      mimeType: mimeType,
    );
