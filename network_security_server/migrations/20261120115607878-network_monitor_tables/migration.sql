BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "network_device" (
    "id" bigserial PRIMARY KEY,
    "ownerUserId" uuid,
    "deviceKey" text NOT NULL,
    "name" text NOT NULL,
    "deviceType" text NOT NULL,
    "room" text NOT NULL,
    "ipAddress" text NOT NULL,
    "macAddress" text NOT NULL,
    "vendor" text NOT NULL,
    "bandwidthMbps" double precision NOT NULL,
    "signalStrengthDbm" bigint NOT NULL,
    "latencyMs" bigint NOT NULL,
    "openPortsSummary" text NOT NULL,
    "isOnline" boolean NOT NULL DEFAULT true,
    "isQuarantined" boolean NOT NULL DEFAULT false,
    "threatScore" bigint NOT NULL DEFAULT 0,
    "statusNote" text NOT NULL,
    "lastScanAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "network_device_owner_idx" ON "network_device" USING btree ("ownerUserId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "security_incident" (
    "id" bigserial PRIMARY KEY,
    "ownerUserId" uuid,
    "deviceId" bigint NOT NULL,
    "deviceName" text NOT NULL,
    "ipAddress" text NOT NULL,
    "severity" text NOT NULL,
    "title" text NOT NULL,
    "summary" text NOT NULL,
    "recommendedAction" text NOT NULL,
    "isResolved" boolean NOT NULL DEFAULT false,
    "detectedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "security_incident_owner_idx" ON "security_incident" USING btree ("ownerUserId");
CREATE INDEX "security_incident_device_idx" ON "security_incident" USING btree ("deviceId");


--
-- MIGRATION VERSION FOR network_security
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('network_security', '20261120115607878-network_monitor_tables', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261120115607878-network_monitor_tables', "timestamp" = now();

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
