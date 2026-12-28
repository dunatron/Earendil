import 'dart:js_interop';

import 'package:web/web.dart' as web;

bool downloadTextFile({
  required String filename,
  required String content,
  String mimeType = 'image/svg+xml;charset=utf-8',
}) {
  try {
    final parts = <JSAny>[content.toJS].toJS;
    final blob = web.Blob(parts, web.BlobPropertyBag(type: mimeType));
    final objectUrl = web.URL.createObjectURL(blob);
    final anchor = web.HTMLAnchorElement()
      ..href = objectUrl
      ..download = filename
      ..style.display = 'none';
    web.document.body?.append(anchor);
    anchor.click();
    anchor.remove();
    web.URL.revokeObjectURL(objectUrl);
    return true;
  } catch (_) {
    return false;
  }
}
