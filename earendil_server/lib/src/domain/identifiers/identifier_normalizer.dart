/// Pure Dart multi-jurisdiction identifier normalization and checksum validation.
///
/// Supported v1 schemes:
/// - NZBN (13-digit GS1/GLN check digit)
/// - NZ Company Number (numeric)
/// - AU ABN (11-digit ATO weighted modulus-89 checksum)
/// - AU ACN (9-digit ASIC weighted modulus-10 checksum)
/// - GLEIF LEI (20-char ISO 17442 MOD-97-10 checksum)
/// - UK CRN (8-char zero-padded digits or 2-letter prefix + 6 digits)
/// - US CIK (10-digit zero-padded SEC Central Index Key)
/// - US EIN (9-digit IRS Employer Identification Number formatted XX-XXXXXXX)
library;

enum DomainIdentifierScheme {
  nzbn,
  nzCompanyNumber,
  auAbn,
  auAcn,
  gleifLei,
  ukCrn,
  usCik,
  usEin,
  other,
}

class NormalizedIdentifier {
  const NormalizedIdentifier({
    required this.country,
    required this.scheme,
    required this.rawValue,
    required this.normalizedValue,
    required this.isValid,
    this.validationMessage,
  });

  final String country;
  final DomainIdentifierScheme scheme;
  final String rawValue;
  final String normalizedValue;
  final bool isValid;
  final String? validationMessage;

  String get canonicalKey => '$country:${scheme.name}:$normalizedValue';
}

abstract final class IdentifierNormalizer {
  static final RegExp _nonAlnum = RegExp(r'[^A-Za-z0-9]');
  static final RegExp _digitsOnly = RegExp(r'^[0-9]+$');
  static final RegExp _ukPrefixed = RegExp(r'^[A-Z]{2}[0-9]{1,6}$');
  static final RegExp _leiFormat = RegExp(r'^[A-Z0-9]{18}[0-9]{2}$');

  static NormalizedIdentifier normalize({
    required String country,
    required DomainIdentifierScheme scheme,
    required String value,
  }) {
    final normalizedCountry = _normalizeCountry(country, scheme);
    final stripped = value.trim().replaceAll(_nonAlnum, '').toUpperCase();

    if (stripped.isEmpty) {
      return NormalizedIdentifier(
        country: normalizedCountry,
        scheme: scheme,
        rawValue: value,
        normalizedValue: '',
        isValid: false,
        validationMessage: 'Identifier value cannot be empty.',
      );
    }

    switch (scheme) {
      case DomainIdentifierScheme.nzbn:
        return _validateNzbn(normalizedCountry, value, stripped);
      case DomainIdentifierScheme.nzCompanyNumber:
        return _validateNzCompanyNumber(normalizedCountry, value, stripped);
      case DomainIdentifierScheme.auAbn:
        return _validateAuAbn(normalizedCountry, value, stripped);
      case DomainIdentifierScheme.auAcn:
        return _validateAuAcn(normalizedCountry, value, stripped);
      case DomainIdentifierScheme.gleifLei:
        return _validateGleifLei(normalizedCountry, value, stripped);
      case DomainIdentifierScheme.ukCrn:
        return _validateUkCrn(normalizedCountry, value, stripped);
      case DomainIdentifierScheme.usCik:
        return _validateUsCik(normalizedCountry, value, stripped);
      case DomainIdentifierScheme.usEin:
        return _validateUsEin(normalizedCountry, value, stripped);
      case DomainIdentifierScheme.other:
        return NormalizedIdentifier(
          country: normalizedCountry,
          scheme: scheme,
          rawValue: value,
          normalizedValue: stripped,
          isValid: stripped.length >= 2,
          validationMessage: stripped.length >= 2
              ? null
              : 'Identifier must contain at least 2 alphanumeric characters.',
        );
    }
  }

  static String _normalizeCountry(
    String country,
    DomainIdentifierScheme scheme,
  ) {
    final cleaned = country.trim().toUpperCase();
    if (cleaned.isNotEmpty) return cleaned;
    return switch (scheme) {
      DomainIdentifierScheme.nzbn ||
      DomainIdentifierScheme.nzCompanyNumber => 'NZ',
      DomainIdentifierScheme.auAbn || DomainIdentifierScheme.auAcn => 'AU',
      DomainIdentifierScheme.ukCrn => 'GB',
      DomainIdentifierScheme.usCik || DomainIdentifierScheme.usEin => 'US',
      DomainIdentifierScheme.gleifLei => 'GLOBAL',
      DomainIdentifierScheme.other => 'UNKNOWN',
    };
  }

  static NormalizedIdentifier _validateNzbn(
    String country,
    String raw,
    String stripped,
  ) {
    if (stripped.length != 13 || !_digitsOnly.hasMatch(stripped)) {
      return NormalizedIdentifier(
        country: country,
        scheme: DomainIdentifierScheme.nzbn,
        rawValue: raw,
        normalizedValue: stripped,
        isValid: false,
        validationMessage: 'NZBN must be exactly 13 digits.',
      );
    }
    // GS1 / GLN check digit (alternating weights 1 and 3 on first 12 digits).
    var sum = 0;
    for (var i = 0; i < 12; i++) {
      final digit = stripped.codeUnitAt(i) - 48;
      sum += digit * (i.isEven ? 1 : 3);
    }
    final expectedCheck = (10 - (sum % 10)) % 10;
    final actualCheck = stripped.codeUnitAt(12) - 48;
    final valid = expectedCheck == actualCheck;
    return NormalizedIdentifier(
      country: country,
      scheme: DomainIdentifierScheme.nzbn,
      rawValue: raw,
      normalizedValue: stripped,
      isValid: valid,
      validationMessage: valid ? null : 'NZBN check digit is invalid.',
    );
  }

  static NormalizedIdentifier _validateNzCompanyNumber(
    String country,
    String raw,
    String stripped,
  ) {
    final valid =
        _digitsOnly.hasMatch(stripped) &&
        stripped.isNotEmpty &&
        stripped.length <= 10;
    return NormalizedIdentifier(
      country: country,
      scheme: DomainIdentifierScheme.nzCompanyNumber,
      rawValue: raw,
      normalizedValue: stripped,
      isValid: valid,
      validationMessage: valid
          ? null
          : 'NZ Company Number must be 1 to 10 digits.',
    );
  }

  static NormalizedIdentifier _validateAuAbn(
    String country,
    String raw,
    String stripped,
  ) {
    if (stripped.length != 11 || !_digitsOnly.hasMatch(stripped)) {
      return NormalizedIdentifier(
        country: country,
        scheme: DomainIdentifierScheme.auAbn,
        rawValue: raw,
        normalizedValue: stripped,
        isValid: false,
        validationMessage: 'Australian ABN must be exactly 11 digits.',
      );
    }
    // ATO ABN checksum: subtract 1 from first digit, apply weights, divisible by 89.
    const weights = [10, 1, 3, 5, 7, 9, 11, 13, 15, 17, 19];
    var sum = 0;
    for (var i = 0; i < 11; i++) {
      final digit = stripped.codeUnitAt(i) - 48;
      final adjusted = i == 0 ? digit - 1 : digit;
      sum += adjusted * weights[i];
    }
    final valid = sum % 89 == 0;
    return NormalizedIdentifier(
      country: country,
      scheme: DomainIdentifierScheme.auAbn,
      rawValue: raw,
      normalizedValue: stripped,
      isValid: valid,
      validationMessage: valid ? null : 'Australian ABN checksum is invalid.',
    );
  }

  static NormalizedIdentifier _validateAuAcn(
    String country,
    String raw,
    String stripped,
  ) {
    if (stripped.length != 9 || !_digitsOnly.hasMatch(stripped)) {
      return NormalizedIdentifier(
        country: country,
        scheme: DomainIdentifierScheme.auAcn,
        rawValue: raw,
        normalizedValue: stripped,
        isValid: false,
        validationMessage: 'Australian ACN must be exactly 9 digits.',
      );
    }
    // ASIC ACN checksum: weights 8..1 on first 8 digits.
    const weights = [8, 7, 6, 5, 4, 3, 2, 1];
    var sum = 0;
    for (var i = 0; i < 8; i++) {
      sum += (stripped.codeUnitAt(i) - 48) * weights[i];
    }
    final remainder = sum % 10;
    final expectedCheck = (10 - remainder) % 10;
    final actualCheck = stripped.codeUnitAt(8) - 48;
    final valid = expectedCheck == actualCheck;
    return NormalizedIdentifier(
      country: country,
      scheme: DomainIdentifierScheme.auAcn,
      rawValue: raw,
      normalizedValue: stripped,
      isValid: valid,
      validationMessage: valid ? null : 'Australian ACN check digit is invalid.',
    );
  }

  static NormalizedIdentifier _validateGleifLei(
    String country,
    String raw,
    String stripped,
  ) {
    if (!_leiFormat.hasMatch(stripped)) {
      return NormalizedIdentifier(
        country: country,
        scheme: DomainIdentifierScheme.gleifLei,
        rawValue: raw,
        normalizedValue: stripped,
        isValid: false,
        validationMessage:
            'GLEIF LEI must be 20 alphanumeric characters ending with 2 digits.',
      );
    }
    // ISO 17442 / ISO 7064 MOD 97-10: A=10..Z=35, remainder mod 97 must equal 1.
    var remainder = 0;
    for (var i = 0; i < stripped.length; i++) {
      final code = stripped.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        remainder = (remainder * 10 + (code - 48)) % 97;
      } else {
        final letterVal = code - 55; // 'A' (65) -> 10
        remainder = (remainder * 100 + letterVal) % 97;
      }
    }
    final valid = remainder == 1;
    return NormalizedIdentifier(
      country: country,
      scheme: DomainIdentifierScheme.gleifLei,
      rawValue: raw,
      normalizedValue: stripped,
      isValid: valid,
      validationMessage: valid
          ? null
          : 'GLEIF LEI ISO 17442 MOD-97 check digits are invalid.',
    );
  }

  static NormalizedIdentifier _validateUkCrn(
    String country,
    String raw,
    String stripped,
  ) {
    if (_digitsOnly.hasMatch(stripped) && stripped.length <= 8) {
      final padded = stripped.padLeft(8, '0');
      return NormalizedIdentifier(
        country: country,
        scheme: DomainIdentifierScheme.ukCrn,
        rawValue: raw,
        normalizedValue: padded,
        isValid: true,
      );
    }
    if (_ukPrefixed.hasMatch(stripped)) {
      final prefix = stripped.substring(0, 2);
      final digits = stripped.substring(2).padLeft(6, '0');
      return NormalizedIdentifier(
        country: country,
        scheme: DomainIdentifierScheme.ukCrn,
        rawValue: raw,
        normalizedValue: '$prefix$digits',
        isValid: true,
      );
    }
    return NormalizedIdentifier(
      country: country,
      scheme: DomainIdentifierScheme.ukCrn,
      rawValue: raw,
      normalizedValue: stripped,
      isValid: false,
      validationMessage:
          'UK CRN must be up to 8 digits or a 2-letter prefix followed by up to 6 digits.',
    );
  }

  static NormalizedIdentifier _validateUsCik(
    String country,
    String raw,
    String stripped,
  ) {
    final withoutPrefix =
        stripped.startsWith('CIK') ? stripped.substring(3) : stripped;
    if (withoutPrefix.isEmpty ||
        withoutPrefix.length > 10 ||
        !_digitsOnly.hasMatch(withoutPrefix)) {
      return NormalizedIdentifier(
        country: country,
        scheme: DomainIdentifierScheme.usCik,
        rawValue: raw,
        normalizedValue: withoutPrefix,
        isValid: false,
        validationMessage: 'US SEC CIK must be 1 to 10 digits.',
      );
    }
    final padded = withoutPrefix.padLeft(10, '0');
    final isNonZero = padded != '0000000000';
    return NormalizedIdentifier(
      country: country,
      scheme: DomainIdentifierScheme.usCik,
      rawValue: raw,
      normalizedValue: padded,
      isValid: isNonZero,
      validationMessage: isNonZero ? null : 'US SEC CIK cannot be all zeros.',
    );
  }

  static NormalizedIdentifier _validateUsEin(
    String country,
    String raw,
    String stripped,
  ) {
    if (stripped.length != 9 || !_digitsOnly.hasMatch(stripped)) {
      return NormalizedIdentifier(
        country: country,
        scheme: DomainIdentifierScheme.usEin,
        rawValue: raw,
        normalizedValue: stripped,
        isValid: false,
        validationMessage: 'US EIN must be exactly 9 digits (XX-XXXXXXX).',
      );
    }
    final formatted = '${stripped.substring(0, 2)}-${stripped.substring(2)}';
    final isNonZero = stripped != '000000000';
    return NormalizedIdentifier(
      country: country,
      scheme: DomainIdentifierScheme.usEin,
      rawValue: raw,
      normalizedValue: formatted,
      isValid: isNonZero,
      validationMessage: isNonZero ? null : 'US EIN cannot be all zeros.',
    );
  }
}
