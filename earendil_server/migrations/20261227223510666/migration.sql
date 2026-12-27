BEGIN;

--
-- Function: gen_random_uuid_v7()
-- Source: https://gist.github.com/kjmph/5bd772b2c2df145aa645b837da7eca74
-- License: MIT (copyright notice included on the generator source code).
--
create or replace function gen_random_uuid_v7()
returns uuid
as $$
begin
  -- use random v4 uuid as starting point (which has the same variant we need)
  -- then overlay timestamp
  -- then set version 7 by flipping the 2 and 1 bit in the version 4 string
  return encode(
    set_bit(
      set_bit(
        overlay(uuid_send(gen_random_uuid())
                placing substring(int8send(floor(extract(epoch from clock_timestamp()) * 1000)::bigint) from 3)
                from 1 for 6
        ),
        52, 1
      ),
      53, 1
    ),
    'hex')::uuid;
end
$$
language plpgsql
volatile;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "access_audit_log" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "actorRef" text NOT NULL,
    "action" text NOT NULL,
    "targetEntityId" uuid,
    "containsNaturalPersonPii" boolean NOT NULL DEFAULT false,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "access_audit_log_target_idx" ON "access_audit_log" USING btree ("targetEntityId");
CREATE INDEX "access_audit_log_created_idx" ON "access_audit_log" USING btree ("createdAt");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "canonical_entity" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "canonicalName" text NOT NULL,
    "legalForm" text,
    "primaryJurisdiction" text NOT NULL,
    "status" text NOT NULL,
    "entityKind" text NOT NULL,
    "incorporatedAt" timestamp without time zone,
    "dissolvedAt" timestamp without time zone,
    "privacySuppressed" boolean NOT NULL DEFAULT false,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "canonical_entity_name_idx" ON "canonical_entity" USING btree ("canonicalName");
CREATE INDEX "canonical_entity_kind_jurisdiction_idx" ON "canonical_entity" USING btree ("entityKind", "primaryJurisdiction");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "entity_identifier" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "entityId" uuid NOT NULL,
    "country" text NOT NULL,
    "scheme" text NOT NULL,
    "value" text NOT NULL,
    "status" text NOT NULL,
    "isPrimary" boolean NOT NULL DEFAULT false,
    "validFrom" timestamp without time zone,
    "validTo" timestamp without time zone,
    "sourceAssertionId" uuid NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "entity_identifier_lookup_idx" ON "entity_identifier" USING btree ("country", "scheme", "value");
CREATE INDEX "entity_identifier_entity_idx" ON "entity_identifier" USING btree ("entityId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "ownership_edge" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "sourceEntityId" uuid NOT NULL,
    "targetEntityId" uuid NOT NULL,
    "relationshipType" text NOT NULL,
    "sharePctMin" double precision,
    "sharePctMax" double precision,
    "votingPctMin" double precision,
    "votingPctMax" double precision,
    "controlBasis" text,
    "assertionState" text NOT NULL,
    "validFrom" timestamp without time zone,
    "validTo" timestamp without time zone,
    "sourceAssertionId" uuid NOT NULL
);

-- Indexes
CREATE INDEX "ownership_edge_source_idx" ON "ownership_edge" USING btree ("sourceEntityId");
CREATE INDEX "ownership_edge_target_idx" ON "ownership_edge" USING btree ("targetEntityId");
CREATE INDEX "ownership_edge_type_idx" ON "ownership_edge" USING btree ("relationshipType");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "source_assertion" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "sourceRegistry" text NOT NULL,
    "sourceUrl" text NOT NULL,
    "payloadSha256" text NOT NULL,
    "rawPayloadJson" text NOT NULL,
    "licenseId" text NOT NULL,
    "observedAt" timestamp without time zone NOT NULL,
    "ingestedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "source_assertion_registry_idx" ON "source_assertion" USING btree ("sourceRegistry");
CREATE INDEX "source_assertion_sha256_idx" ON "source_assertion" USING btree ("payloadSha256");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "entity_identifier"
    ADD CONSTRAINT "entity_identifier_fk_0"
    FOREIGN KEY("entityId")
    REFERENCES "canonical_entity"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "entity_identifier"
    ADD CONSTRAINT "entity_identifier_fk_1"
    FOREIGN KEY("sourceAssertionId")
    REFERENCES "source_assertion"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "ownership_edge"
    ADD CONSTRAINT "ownership_edge_fk_0"
    FOREIGN KEY("sourceEntityId")
    REFERENCES "canonical_entity"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "ownership_edge"
    ADD CONSTRAINT "ownership_edge_fk_1"
    FOREIGN KEY("targetEntityId")
    REFERENCES "canonical_entity"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "ownership_edge"
    ADD CONSTRAINT "ownership_edge_fk_2"
    FOREIGN KEY("sourceAssertionId")
    REFERENCES "source_assertion"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR earendil
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('earendil', '20261227223510666', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261227223510666', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
