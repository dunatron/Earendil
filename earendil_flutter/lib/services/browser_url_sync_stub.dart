import 'package:earendil_client/earendil_client.dart';

({String? entityId, String? asOf}) readInitialUrlParams() {
  final params = Uri.base.queryParameters;
  return (entityId: params['entity'], asOf: params['asOf']);
}

void syncBrowserUrl({UuidValue? entityId, String? asOfPreset}) {}

String buildShareableUrl({required UuidValue entityId, String? asOfPreset}) {
  final qp = <String, String>{'entity': entityId.toString()};
  if (asOfPreset != null && asOfPreset != 'today') {
    qp['asOf'] = asOfPreset;
  }
  return Uri(
    scheme: 'https',
    host: 'earendil.zylvani.com',
    path: '/',
    queryParameters: qp,
  ).toString();
}
