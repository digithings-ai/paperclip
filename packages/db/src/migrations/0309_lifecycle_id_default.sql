-- resource_lifecycle_events.id is bigint GENERATED ALWAYS AS IDENTITY (0297).
-- A restored database can lose that identity and then reject inserts that
-- rely on DEFAULT. gen_random_uuid() does not match this column.
-- This is a no-op when the column is already an identity or already has a default.
DO $$
DECLARE
  id_type text;
  id_identity text;
  id_default text;
BEGIN
  SELECT data_type, is_identity, column_default
    INTO id_type, id_identity, id_default
  FROM information_schema.columns
  WHERE table_schema = 'public'
    AND table_name = 'resource_lifecycle_events'
    AND column_name = 'id';

  IF id_type IS DISTINCT FROM 'bigint' THEN
    RAISE EXCEPTION 'resource_lifecycle_events.id is %, expected bigint', id_type;
  END IF;

  IF id_identity = 'YES' OR id_default IS NOT NULL THEN
    RETURN;
  END IF;

  CREATE SEQUENCE IF NOT EXISTS resource_lifecycle_events_id_seq;
  PERFORM setval(
    'resource_lifecycle_events_id_seq',
    GREATEST((SELECT COALESCE(MAX(id), 0) FROM resource_lifecycle_events), 0) + 1,
    false
  );
  ALTER TABLE resource_lifecycle_events
    ALTER COLUMN id SET DEFAULT nextval('resource_lifecycle_events_id_seq');
  ALTER SEQUENCE resource_lifecycle_events_id_seq OWNED BY resource_lifecycle_events.id;
END $$;
