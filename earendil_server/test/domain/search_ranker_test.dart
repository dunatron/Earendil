import 'package:test/test.dart';

import 'package:earendil_server/src/domain/search/search_ranker.dart';

void main() {
  group('SearchRanker', () {
    test('ranks Apple Inc. #1 for AAPL ahead of derivative leveraged ETFs', () {
      final ranked = SearchRanker.rank<String>(
        query: 'AAPL',
        candidates: const [
          SearchCandidate(
            payload: 'aapl_lacon',
            canonicalName: 'AAPL LACON LONDON LIMITED',
            legalForm: 'SQXV',
            status: 'ACTIVE',
            identifierValues: ['549300LACON000000001'],
            identifierCount: 2,
            edgeCount: 0,
            isSandboxData: false,
          ),
          SearchCandidate(
            payload: 'direxion',
            canonicalName: 'Direxion Daily AAPL Bull 2X Shares',
            legalForm: 'US ETF',
            status: 'ACTIVE',
            identifierValues: ['549300ETF00000000001'],
            identifierCount: 1,
            edgeCount: 0,
            isSandboxData: false,
          ),
          SearchCandidate(
            payload: 'granite',
            canonicalName: 'GraniteShares 2x Long AAPL Daily ETF',
            legalForm: 'US ETF',
            status: 'ACTIVE',
            identifierValues: ['549300ETF00000000002'],
            identifierCount: 1,
            edgeCount: 0,
            isSandboxData: false,
          ),
          SearchCandidate(
            payload: 'apple',
            canonicalName: 'Apple Inc.',
            legalForm: 'US Public Company (AAPL · CA · Electronic Computers)',
            status: 'ACTIVE',
            identifierValues: ['HWUPKR0MPOU8FGXBT394', '0000320193', '942404110'],
            identifierCount: 3,
            edgeCount: 27,
            isSandboxData: false,
            distinctRegistryCount: 2,
          ),
        ],
      );

      expect(ranked.first, 'apple');
    });

    test('ranks Apple Inc. #1 for Apple ahead of subsidiaries and ETFs', () {
      final ranked = SearchRanker.rank<String>(
        query: 'Apple',
        candidates: const [
          SearchCandidate(
            payload: 'sub_nz',
            canonicalName: 'APPLE SALES NEW ZEALAND',
            status: 'ACTIVE',
            identifierValues: ['9429032849281'],
            identifierCount: 1,
            edgeCount: 1,
            isSandboxData: false,
          ),
          SearchCandidate(
            payload: 'etf',
            canonicalName: 'YieldMax AAPL Option Income Strategy ETF',
            status: 'ACTIVE',
            identifierValues: ['549300ETF00000000003'],
            identifierCount: 1,
            edgeCount: 0,
            isSandboxData: false,
          ),
          SearchCandidate(
            payload: 'apple_inc',
            canonicalName: 'Apple Inc.',
            legalForm: 'US Public Company (AAPL)',
            status: 'ACTIVE',
            identifierValues: ['HWUPKR0MPOU8FGXBT394', '0000320193'],
            identifierCount: 2,
            edgeCount: 27,
            isSandboxData: false,
            distinctRegistryCount: 2,
          ),
        ],
      );

      expect(ranked.first, 'apple_inc');
      expect(ranked[1], 'sub_nz');
    });

    test('ranks exact identifier match (LEI / CIK) #1', () {
      final ranked = SearchRanker.rank<String>(
        query: '320193',
        candidates: const [
          SearchCandidate(
            payload: 'other',
            canonicalName: 'Random 320193 Holdings Ltd',
            status: 'ACTIVE',
            identifierValues: ['9999999999'],
            identifierCount: 1,
            edgeCount: 5,
            isSandboxData: false,
          ),
          SearchCandidate(
            payload: 'apple',
            canonicalName: 'Apple Inc.',
            status: 'ACTIVE',
            identifierValues: ['0000320193'],
            identifierCount: 1,
            edgeCount: 2,
            isSandboxData: false,
          ),
        ],
      );

      expect(ranked.first, 'apple');
    });

    test('ranks active multi-registry entities ahead of dissolved single-registry entities', () {
      final ranked = SearchRanker.rank<String>(
        query: 'Acme',
        candidates: const [
          SearchCandidate(
            payload: 'dissolved',
            canonicalName: 'Acme Corp',
            status: 'DISSOLVED',
            identifierValues: ['1111'],
            identifierCount: 1,
            edgeCount: 0,
            isSandboxData: false,
          ),
          SearchCandidate(
            payload: 'active',
            canonicalName: 'Acme Limited',
            status: 'ACTIVE',
            identifierValues: ['2222', '3333'],
            identifierCount: 2,
            edgeCount: 4,
            isSandboxData: false,
            distinctRegistryCount: 2,
          ),
        ],
      );

      expect(ranked.first, 'active');
    });

    test('does not penalize ETFs when the user explicitly searches for ETF', () {
      final ranked = SearchRanker.rank<String>(
        query: 'Direxion AAPL ETF',
        candidates: const [
          SearchCandidate(
            payload: 'apple',
            canonicalName: 'Apple Inc.',
            legalForm: 'US Public Company (AAPL)',
            status: 'ACTIVE',
            identifierValues: ['0000320193'],
            identifierCount: 1,
            edgeCount: 5,
            isSandboxData: false,
          ),
          SearchCandidate(
            payload: 'direxion',
            canonicalName: 'Direxion Daily AAPL Bull 2X ETF',
            status: 'ACTIVE',
            identifierValues: ['549300ETF00000000001'],
            identifierCount: 1,
            edgeCount: 0,
            isSandboxData: false,
          ),
        ],
      );

      expect(ranked.first, 'direxion');
    });
  });
}
