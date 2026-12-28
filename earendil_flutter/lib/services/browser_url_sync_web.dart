import 'package:earendil_client/earendil_client.dart';
import 'package:web/web.dart' as web;

({String? entityId, String? asOf}) readInitialUrlParams() {
  final uri = Uri.tryParse(web.window.location.href);
  final params = uri?.queryParameters ?? const <String, String>{};
  return (entityId: params['entity'], asOf: params['asOf']);
}

void syncBrowserUrl({UuidValue? entityId, String? asOfPreset}) {
  final current = Uri.tryParse(web.window.location.href);
  if (current == null) return;
  final qp = Map<String, String>.from(current.queryParameters);
  if (entityId != null) {
    qp['entity'] = entityId.toString();
  } else {
    qp.remove('entity');
  }
  if (asOfPreset != null && asOfPreset != 'today') {
    qp['asOf'] = asOfPreset;
  } else {
    qp.remove('asOf');
  }
  final next = current.replace(queryParameters: qp.isEmpty ? null : qp);
  web.window.history.replaceState(null, '', next.toString());
}

String buildShareableUrl({required UuidValue entityId, String? asOfPreset}) {
  final current = Uri.tryParse(web.window.location.href);
  final qp = <String, String>{'entity': entityId.toString()};
  if (asOfPreset != null && asOfPreset != 'today') {
    qp['asOf'] = asOfPreset;
  }
  if (current == null) {
    return Uri(
      scheme: 'https',
      host: 'earendil.zylvani.com',
      path: '/',
      queryParameters: qp,
    ).toString();
  }
  return current.replace(queryParameters: qp).toString();
}
