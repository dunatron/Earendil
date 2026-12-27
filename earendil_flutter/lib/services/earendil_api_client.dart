import 'package:earendil_client/earendil_client.dart';

/// Creates the Earendil Serverpod RPC client for the current runtime environment.
class EarendilApiClientFactory {
  static const String _definedApiUrl = String.fromEnvironment(
    'EARENDIL_API_URL',
    defaultValue: '',
  );

  static String resolveApiUrl() {
    if (_definedApiUrl.isNotEmpty) {
      return _definedApiUrl.endsWith('/') ? _definedApiUrl : '$_definedApiUrl/';
    }
    final host = Uri.base.host;
    if (host == 'earendil.zylvani.com') {
      return 'https://api.earendil.zylvani.com/';
    }
    return 'http://localhost:8080/';
  }

  static Client create() => Client(resolveApiUrl());
}
