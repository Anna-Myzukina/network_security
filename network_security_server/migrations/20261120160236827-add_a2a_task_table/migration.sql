BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "a2a_task" (
    "id" bigserial PRIMARY KEY,
    "ownerUserId" uuid,
    "taskId" text NOT NULL,
    "parentTaskId" text,
    "agentName" text NOT NULL,
    "modelUsed" text NOT NULL,
    "state" text NOT NULL,
    "scanMode" text NOT NULL DEFAULT 'live'::text,
    "targetDeviceId" bigint,
    "targetDeviceName" text,
    "summary" text NOT NULL,
    "artifactJson" text NOT NULL,
    "requiresQuarantineApproval" boolean NOT NULL DEFAULT false,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "a2a_task_owner_idx" ON "a2a_task" USING btree ("ownerUserId");
CREATE UNIQUE INDEX "a2a_task_id_idx" ON "a2a_task" USING btree ("taskId");


--
-- MIGRATION VERSION FOR network_security
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('network_security', '20261120160236827-add_a2a_task_table', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261120160236827-add_a2a_task_table', "timestamp" = now();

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
