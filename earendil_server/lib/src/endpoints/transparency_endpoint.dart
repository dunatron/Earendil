import 'package:serverpod/serverpod.dart';

import '../domain/identifiers/identifier_normalizer.dart';
import '../generated/protocol.dart';

/// Core Earendil transparency & identifier normalization RPC endpoint.
class TransparencyEndpoint extends Endpoint {
  Future<String> health(Session session) async => 'ok';

  Future<NormalizedIdentifierDto> normalizeIdentifier(
    Session session, {
    required String country,
    required IdentifierScheme scheme,
    required String value,
  }) async {
    final result = IdentifierNormalizer.normalize(
      country: country,
      scheme: _toDomainScheme(scheme),
      value: value,
    );
    return NormalizedIdentifierDto(
      country: result.country,
      scheme: scheme,
      rawValue: result.rawValue,
      normalizedValue: result.normalizedValue,
      isValid: result.isValid,
      validationMessage: result.validationMessage,
    );
  }

  DomainIdentifierScheme _toDomainScheme(IdentifierScheme scheme) =>
      switch (scheme) {
        IdentifierScheme.nzbn => DomainIdentifierScheme.nzbn,
        IdentifierScheme.nzCompanyNumber =>
          DomainIdentifierScheme.nzCompanyNumber,
        IdentifierScheme.auAbn => DomainIdentifierScheme.auAbn,
        IdentifierScheme.auAcn => DomainIdentifierScheme.auAcn,
        IdentifierScheme.gleifLei => DomainIdentifierScheme.gleifLei,
        IdentifierScheme.ukCrn => DomainIdentifierScheme.ukCrn,
        IdentifierScheme.other => DomainIdentifierScheme.other,
      };
}
