import 'package:test/test.dart';
import 'package:earendil_server/src/domain/identifiers/identifier_normalizer.dart';

void main() {
  group('IdentifierNormalizer', () {
    test('normalizes and validates NZBN (13-digit GS1/GLN check digit)', () {
      // 9429000000000 -> sum of first 12 digits with weights 1,3:
      // 9*1 + 4*3 + 2*1 + 9*3 + 0... = 9 + 12 + 2 + 27 = 50 -> check digit 0.
      final valid = IdentifierNormalizer.normalize(
        country: 'nz',
        scheme: DomainIdentifierScheme.nzbn,
        value: '9429-0000-0000-0',
      );
      expect(valid.isValid, isTrue);
      expect(valid.country, 'NZ');
      expect(valid.normalizedValue, '9429000000000');

      final invalid = IdentifierNormalizer.normalize(
        country: 'NZ',
        scheme: DomainIdentifierScheme.nzbn,
        value: '9429000000001',
      );
      expect(invalid.isValid, isFalse);
      expect(invalid.validationMessage, contains('check digit'));
    });

    test('normalizes and validates NZ Company Number', () {
      final valid = IdentifierNormalizer.normalize(
        country: '',
        scheme: DomainIdentifierScheme.nzCompanyNumber,
        value: ' 1234567 ',
      );
      expect(valid.isValid, isTrue);
      expect(valid.country, 'NZ');
      expect(valid.normalizedValue, '1234567');
    });

    test('normalizes and validates Australian ABN (ATO mod-89 checksum)', () {
      // Official ATO example ABN: 51 824 753 556
      final valid = IdentifierNormalizer.normalize(
        country: 'au',
        scheme: DomainIdentifierScheme.auAbn,
        value: '51 824 753 556',
      );
      expect(valid.isValid, isTrue);
      expect(valid.country, 'AU');
      expect(valid.normalizedValue, '51824753556');

      final invalid = IdentifierNormalizer.normalize(
        country: 'AU',
        scheme: DomainIdentifierScheme.auAbn,
        value: '51 824 753 557',
      );
      expect(invalid.isValid, isFalse);
    });

    test('normalizes and validates Australian ACN (ASIC mod-10 checksum)', () {
      // Official ASIC example ACN: 004 085 616
      final valid = IdentifierNormalizer.normalize(
        country: 'AU',
        scheme: DomainIdentifierScheme.auAcn,
        value: '004-085-616',
      );
      expect(valid.isValid, isTrue);
      expect(valid.normalizedValue, '004085616');

      final invalid = IdentifierNormalizer.normalize(
        country: 'AU',
        scheme: DomainIdentifierScheme.auAcn,
        value: '004-085-617',
      );
      expect(invalid.isValid, isFalse);
    });

    test('normalizes and validates GLEIF LEI (ISO 17442 MOD-97-10)', () {
      // Valid GLEIF example LEI (GLEIF itself: 506700GE1G29325QX363)
      final valid = IdentifierNormalizer.normalize(
        country: '',
        scheme: DomainIdentifierScheme.gleifLei,
        value: '506700ge1g29325qx363',
      );
      expect(valid.isValid, isTrue);
      expect(valid.country, 'GLOBAL');
      expect(valid.normalizedValue, '506700GE1G29325QX363');

      final invalid = IdentifierNormalizer.normalize(
        country: 'GLOBAL',
        scheme: DomainIdentifierScheme.gleifLei,
        value: '506700GE1G29325QX364',
      );
      expect(invalid.isValid, isFalse);
    });

    test('normalizes UK CRN with zero-padding and 2-letter prefixes', () {
      final padded = IdentifierNormalizer.normalize(
        country: 'gb',
        scheme: DomainIdentifierScheme.ukCrn,
        value: '445790',
      );
      expect(padded.isValid, isTrue);
      expect(padded.normalizedValue, '00445790');

      final scottish = IdentifierNormalizer.normalize(
        country: 'GB',
        scheme: DomainIdentifierScheme.ukCrn,
        value: 'sc 12345',
      );
      expect(scottish.isValid, isTrue);
      expect(scottish.normalizedValue, 'SC012345');

      final invalid = IdentifierNormalizer.normalize(
        country: 'GB',
        scheme: DomainIdentifierScheme.ukCrn,
        value: 'ABC123456',
      );
      expect(invalid.isValid, isFalse);
    });
  });
}
