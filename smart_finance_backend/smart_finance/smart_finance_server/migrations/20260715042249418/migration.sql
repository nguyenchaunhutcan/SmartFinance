BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "gamification_profile" (
    "id" bigserial PRIMARY KEY,
    "userId" bigint NOT NULL,
    "financialScore" bigint NOT NULL,
    "level" bigint NOT NULL,
    "currentStreak" bigint NOT NULL,
    "longestStreak" bigint NOT NULL,
    "lastSyncDate" timestamp without time zone
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "user_badge" (
    "id" bigserial PRIMARY KEY,
    "userId" bigint NOT NULL,
    "badgeId" text NOT NULL,
    "badgeName" text NOT NULL,
    "iconUrl" text NOT NULL,
    "earnedDate" timestamp without time zone NOT NULL,
    "description" text NOT NULL
);


--
-- MIGRATION VERSION FOR smart_finance
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('smart_finance', '20260715042249418', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260715042249418', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260129180959368', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129180959368', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20260213194423028', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260213194423028', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20260129181112269', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129181112269', "timestamp" = now();


COMMIT;
