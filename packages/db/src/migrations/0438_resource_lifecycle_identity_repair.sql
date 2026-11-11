-- Repair identity metadata on resource_lifecycle_events.
--
-- The table is created with `id bigint GENERATED ALWAYS AS IDENTITY`, and migration
-- 0309 already contains a repair for databases whose older JavaScript backup lost the
-- identity attributes. That repair only fires if the table exists at the moment 0309
-- runs; a database whose table was created after 0309 therefore keeps a plain
-- `bigint NOT NULL` column with no default.
--
-- 2026-11-11: measured on the live 6.2 GB database. Booting 2026.1106.0 against a
-- restored copy failed at startup with
--
--   null value in column "id" of relation "resource_lifecycle_events"
--   violates not-null constraint
--
-- because paperclip_record_agent_runtime() (migrations 0347 and 0354) inserts a row
-- without an id. Without this repair the upgrade cannot start.
DO $$
DECLARE next_id bigint;
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'resource_lifecycle_events'
      AND column_name = 'id' AND is_identity = 'NO' AND column_default IS NULL
  ) THEN
    SELECT COALESCE(MAX("id"), 0) + 1 INTO next_id FROM "resource_lifecycle_events";
    EXECUTE format('ALTER TABLE "resource_lifecycle_events" ALTER COLUMN "id" ADD GENERATED ALWAYS AS IDENTITY (START WITH %s)', next_id);
  END IF;
END $$;--> statement-breakpoint
