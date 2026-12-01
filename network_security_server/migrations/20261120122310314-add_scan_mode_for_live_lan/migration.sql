BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "network_device" ADD COLUMN "scanMode" text NOT NULL DEFAULT 'demo'::text;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "security_incident" ADD COLUMN "scanMode" text NOT NULL DEFAULT 'demo'::text;

--
-- MIGRATION VERSION FOR network_security
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('network_security', '20261120122310314-add_scan_mode_for_live_lan', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261120122310314-add_scan_mode_for_live_lan', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260824182259319', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260824182259319', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261015164015382', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261015164015382', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20260924105232991', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260924105232991', "timestamp" = now();


COMMIT;
