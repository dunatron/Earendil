import 'package:earendil_server/src/domain/graph/ownership_graph_engine.dart';
import 'package:earendil_server/src/domain/resolution/entity_resolution_engine.dart';
import 'package:test/test.dart';

void main() {
  group('EntityResolutionEngine.normalizeCorporateName', () {
    test('strips common legal suffixes, punctuation, and normalizes ampersands', () {
      expect(
        EntityResolutionEngine.normalizeCorporateName('Apple Inc.'),
        equals('APPLE'),
      );
      expect(
        EntityResolutionEngine.normalizeCorporateName('APPLE INC'),
        equals('APPLE'),
      );
      expect(
        EntityResolutionEngine.normalizeCorporateName(
          'Southern Cross Operating NZ Limited',
        ),
        equals('SOUTHERN CROSS OPERATING NZ'),
      );
      expect(
        EntityResolutionEngine.normalizeCorporateName(
          'Tasman & Pacific Pty. Ltd.',
        ),
        equals('TASMAN AND PACIFIC'),
      );
      expect(
        EntityResolutionEngine.normalizeCorporateName('Unilever PLC'),
        equals('UNILEVER'),
      );
      expect(
        EntityResolutionEngine.normalizeCorporateName('Microsoft Corp.'),
        equals('MICROSOFT'),
      );
    });
  });

  group('EntityResolutionEngine.evaluateMatch', () {
    test('matches US SEC EDGAR Apple Inc. with GLEIF Apple Inc. (high confidence)', () {
      const secApple = ResolutionCandidate(
        id: 'sec-0000320193',
        canonicalName: 'Apple Inc.',
        jurisdiction: 'US',
        entityKind: GraphEntityKind.corporate,
        identifierKeys: {'US:usCik:0000320193', 'US:usEin:94-2404110'},
      );
      const gleifApple = ResolutionCandidate(
        id: 'gleif-HWUPKR0MPOU8FGXBT394',
        canonicalName: 'APPLE INC',
        jurisdiction: 'US',
        entityKind: GraphEntityKind.corporate,
        identifierKeys: {'GLOBAL:gleifLei:HWUPKR0MPOU8FGXBT394'},
      );

      final match = EntityResolutionEngine.evaluateMatch(secApple, gleifApple);
      expect(match.isMatch, isTrue);
      expect(
        match.confidence,
        greaterThanOrEqualTo(EntityResolutionEngine.highConfidenceThreshold),
      );
      expect(match.reason, contains('US'));
    });

    test('matches with confidence 1.0 when official identifiers overlap', () {
      const a = ResolutionCandidate(
        id: 'a',
        canonicalName: 'Alphabet Inc.',
        jurisdiction: 'US',
        entityKind: GraphEntityKind.corporate,
        identifierKeys: {'GLOBAL:gleifLei:5493006MHB84DD0ZWV18'},
      );
      const b = ResolutionCandidate(
        id: 'b',
        canonicalName: 'Alphabet Incorporated',
        jurisdiction: 'GLOBAL',
        entityKind: GraphEntityKind.corporate,
        identifierKeys: {'GLOBAL:gleifLei:5493006MHB84DD0ZWV18'},
      );

      final match = EntityResolutionEngine.evaluateMatch(a, b);
      expect(match.isMatch, isTrue);
      expect(match.confidence, equals(1.0));
    });

    test('rejects false positives across different jurisdictions', () {
      const usApple = ResolutionCandidate(
        id: 'us',
        canonicalName: 'Apple Inc.',
        jurisdiction: 'US',
        entityKind: GraphEntityKind.corporate,
      );
      const ieApple = ResolutionCandidate(
        id: 'ie',
        canonicalName: 'Apple Limited',
        jurisdiction: 'IE',
        entityKind: GraphEntityKind.corporate,
      );

      final match = EntityResolutionEngine.evaluateMatch(usApple, ieApple);
      expect(match.isMatch, isFalse);
      expect(match.confidence, equals(0.0));
      expect(match.reason, contains('Jurisdiction mismatch'));
    });

    test('treats UK and GB as equivalent jurisdictions', () {
      const uk = ResolutionCandidate(
        id: 'uk',
        canonicalName: 'Unilever plc',
        jurisdiction: 'UK',
        entityKind: GraphEntityKind.corporate,
      );
      const gb = ResolutionCandidate(
        id: 'gb',
        canonicalName: 'UNILEVER PUBLIC LIMITED COMPANY',
        jurisdiction: 'GB',
        entityKind: GraphEntityKind.corporate,
      );

      final match = EntityResolutionEngine.evaluateMatch(uk, gb);
      expect(match.isMatch, isTrue);
      expect(match.confidence, greaterThanOrEqualTo(0.94));
    });

    test('never auto-merges natural persons by name alone', () {
      const p1 = ResolutionCandidate(
        id: 'p1',
        canonicalName: 'Claire Bennett',
        jurisdiction: 'NZ',
        entityKind: GraphEntityKind.naturalPerson,
      );
      const p2 = ResolutionCandidate(
        id: 'p2',
        canonicalName: 'Claire Bennett',
        jurisdiction: 'NZ',
        entityKind: GraphEntityKind.naturalPerson,
      );

      final match = EntityResolutionEngine.evaluateMatch(p1, p2);
      expect(match.isMatch, isFalse);
    });

    test('selectBestMatch picks exact legal name match over suffix-only match', () {
      const target = ResolutionCandidate(
        id: 'target',
        canonicalName: 'Apple Inc.',
        jurisdiction: 'US',
        entityKind: GraphEntityKind.corporate,
      );
      const suffixMatch = ResolutionCandidate(
        id: 'c1',
        canonicalName: 'APPLE CORP',
        jurisdiction: 'US',
        entityKind: GraphEntityKind.corporate,
      );
      const exactMatch = ResolutionCandidate(
        id: 'c2',
        canonicalName: 'APPLE INC.',
        jurisdiction: 'US',
        entityKind: GraphEntityKind.corporate,
      );
      const wrongJur = ResolutionCandidate(
        id: 'c3',
        canonicalName: 'Apple Inc.',
        jurisdiction: 'CA',
        entityKind: GraphEntityKind.corporate,
      );

      final best = EntityResolutionEngine.selectBestMatch(
        target,
        [suffixMatch, exactMatch, wrongJur],
      );
      expect(best, isNotNull);
      expect(best!.candidate.id, equals('c2'));
      expect(best.match.confidence, equals(0.98));
    });
  });

  group('EntityResolutionEngine.clampExpansionPlan', () {
    test('clamps depth to 1..3 and maxExpandedNodes to 1..12', () {
      final low = EntityResolutionEngine.clampExpansionPlan(
        requestedDepth: 0,
        requestedMaxNodes: -5,
      );
      expect(low.maxDepth, equals(1));
      expect(low.maxExpandedNodes, equals(1));

      final high = EntityResolutionEngine.clampExpansionPlan(
        requestedDepth: 99,
        requestedMaxNodes: 500,
      );
      expect(high.maxDepth, equals(3));
      expect(high.maxExpandedNodes, equals(12));

      final normal = EntityResolutionEngine.clampExpansionPlan(
        requestedDepth: 2,
        requestedMaxNodes: 8,
      );
      expect(normal.maxDepth, equals(2));
      expect(normal.maxExpandedNodes, equals(8));
    });
  });
}
