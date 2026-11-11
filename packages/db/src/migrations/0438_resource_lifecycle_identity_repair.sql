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
--
-- Safety notes:
-- * `id` is the primary key (migration 0297), so MAX("id") is an index lookup and
--   ADD GENERATED ... AS IDENTITY does not rewrite the table.
-- * The table is locked ACCESS EXCLUSIVE before MAX("id") is read, so an insert from a
--   still-running instance cannot land between the read and the ALTER.
-- * The sequence is then set past both that MAX and its own last_value, so the next
--   generated id cannot collide.
-- * lock_timeout is raised for this block only and restored afterwards; it fails the
--   migration rather than queueing behind a long transaction and blocking traffic.
-- * current_schema() rather than 'public' so the repair is not a silent no-op under a
--   non-default schema.
DO $$
DECLARE
  next_id bigint;
  seq_name text;
  previous_lock_timeout text;
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = current_schema() AND table_name = 'resource_lifecycle_events'
      AND column_name = 'id' AND is_identity = 'NO' AND column_default IS NULL
  ) THEN
    previous_lock_timeout := current_setting('lock_timeout');
    PERFORM set_config('lock_timeout', '5s', true);

    LOCK TABLE "resource_lifecycle_events" IN ACCESS EXCLUSIVE MODE;
    SELECT COALESCE(MAX("id"), 0) + 1 INTO next_id FROM "resource_lifecycle_events";

    EXECUTE format(
      'ALTER TABLE %I ALTER COLUMN "id" ADD GENERATED ALWAYS AS IDENTITY (START WITH %s)',
      'resource_lifecycle_events',
      next_id
    );

    seq_name := pg_get_serial_sequence('resource_lifecycle_events', 'id');
    IF seq_name IS NOT NULL THEN
      EXECUTE format('SELECT GREATEST(%s, COALESCE(last_value, 0) + 1) FROM %s', next_id, seq_name)
        INTO next_id;
      PERFORM setval(seq_name, next_id, false);
    END IF;

    PERFORM set_config('lock_timeout', previous_lock_timeout, true);
  END IF;
END $$;--> statement-breakpoint
