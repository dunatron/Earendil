import 'package:earendil_server/src/connectors/au_asic_connector.dart';
import 'package:earendil_server/src/connectors/env_gated_connectors.dart';
import 'package:earendil_server/src/domain/identifiers/identifier_normalizer.dart';
import 'package:test/test.dart';

void main() {
  group('AuAsicConnector', () {
    test('parses valid ASIC CSV rows and filters invalid ACN checksums', () {
      const csv = '''Company Name,ACN,Type,Class,Status,Date of Registration
"COMMONWEALTH BANK OF AUSTRALIA",123123124,APUB,LMSH,REGD,17/04/1991
"INVALID CHECKSUM PTY LTD",123123125,APTY,LMSH,REGD,01/01/2020
"DEREGISTERED CO PTY LTD",004085616,APTY,LMSH,DRGD,15/06/2010''';

      const connector = AuAsicConnector();
      final result = connector.parseCsvSnapshot(csv);

      expect(result.sourceRegistry, 'au_asic');
      expect(result.licenseId, 'CC-BY-4.0');
      expect(result.payloadSha256, hasLength(64));
      expect(result.entities, hasLength(2));

      final first = result.entities.first;
      expect(first.canonicalName, 'COMMONWEALTH BANK OF AUSTRALIA');
      expect(first.status, 'active');
      expect(first.identifiers.single.scheme, DomainIdentifierScheme.auAcn);
      expect(first.identifiers.single.normalizedValue, '123123124');
      expect(first.incorporatedAt, DateTime.utc(1991, 4, 17));

      final second = result.entities[1];
      expect(second.status, 'deregistered');
      expect(second.identifiers.single.normalizedValue, '004085616');
    });
  });

  group('EarendilConnectorRegistry', () {
    test('reports GLEIF and AU ASIC as configured zero-key connectors', () {
      final registry = EarendilConnectorRegistry();
      expect(registry.all, hasLength(9));
      expect(registry.ukOfsiSanctions.isConfigured, isTrue);
      expect(registry.ukOfsiSanctions.licenseId, 'UK-OGL-3.0');
      expect(registry.unSanctions.isConfigured, isTrue);
    expect(registry.usOfacSdn.isConfigured, isTrue);
    expect(registry.usOfacSdn.licenseId, 'US-PUBLIC-DOMAIN');
      expect(registry.gleif.isConfigured, isTrue);
      expect(registry.auAsic.isConfigured, isTrue);
    });
  });
}
