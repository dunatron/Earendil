# Earendil

**Global company & people transparency and ownership graph by Zylvani.**

Earendil traces who owns, controls, and directs companies across jurisdictions with verifiable source provenance. Both **companies** and **natural persons** are first-class nodes in a bitemporal ownership and directorship graph, enabling both company-centric ownership/UBO investigation and person-centric network traversal (all companies a person directs, owns, or controls, plus cross-directorships and shared-control links).

## v1 Scope (Locked)

- **Core Mission:** Company & people transparency and ownership tracing with cryptographic source provenance.
- **v1 Jurisdictions (Zero-Cost Official Open APIs Only):**
  - **Global:** GLEIF LEI (Level 1 entity data + Level 2 direct/ultimate consolidating parents)
  - **New Zealand:** MBIE NZBN & Companies Register (NZBN, NZ Company Number, directors, shareholders, ultimate holding company)
  - **Australia:** ABR ABN Lookup & ASIC bulk dataset on data.gov.au (ABN, ACN, entity status & metadata)
  - **United Kingdom:** Companies House REST/Streaming API & Persons with Significant Control (UK CRN, officers, PSC ownership bands)
- **Privacy & Legal Guardrails:** Public official registry data only, with PII minimization, legal suppression/redaction hooks (`privacySuppressed`), and `AccessAuditLog` tracking.

## Architecture

Earendil is a Clean Architecture **Serverpod 4.2 + Flutter Web** monorepo governed by **Zylvani Build** (`zbuild.yaml`) and styled with the hosted [`zylvani_ui`](https://pub.dev/packages/zylvani_ui) design system.

| Package | Responsibility |
| --- | --- |
| `earendil_server` | Pure Dart domain (`domain/identifiers`, `domain/graph`), `RegistryConnector` ports, BODS v0.4-inspired Serverpod `.spy.yaml` models, and RPC endpoints. |
| `earendil_client` | Generated strongly-typed Serverpod Dart client. |
| `earendil_flutter` | Flutter Web explorer with multi-identifier & person search, entity dossier, provenance badges, and interactive ownership/directorship graph preview. |

## Core Data Model (BODS v0.4-Inspired)

- `CanonicalEntity` — UUID-backed canonical company, natural person, or trust node (never keyed on a single registry number).
- `EntityIdentifier` — Multi-jurisdiction `{ country, scheme, value }` registry identifiers with validity windows and source links.
- `SourceAssertion` — Immutable raw registry observations with SHA-256 payload hashes, source URLs, and license metadata.
- `OwnershipEdge` — Bitemporal directed edges (`shareholding`, `votingRights`, `controlRight`, `parentConsolidating`, `ultimateParent`, `officerDirector`) with min/max percentage intervals.
- `AccessAuditLog` — Audit trail for entity access, flagging natural-person PII views.

## Local Development

```bash
# Install workspace dependencies
dart pub get

# Regenerate Serverpod protocol & client
cd earendil_server && serverpod generate

# Analyze & test
dart analyze earendil_server earendil_client
cd earendil_server && dart test
cd ../earendil_flutter && flutter analyze && flutter test
```

## Production Domains

- Web App: `https://earendil.zylvani.com`
- API: `https://api.earendil.zylvani.com`
