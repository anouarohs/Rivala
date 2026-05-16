-- v15.D4.011 / D8.003 / D8.006 - Defensive cashout block.
--
-- Apple App Review Guideline 5.3.3 forbids virtual currencies that can
-- be exchanged for real-world value. Google Play has a parallel policy.
-- We codify the policy at the database layer so any future migration
-- attempting to add a column or function whose name implies a cashout
-- path fails immediately at apply time, before it can ship to prod.
--
-- The trigger raises an exception on the affected DDL events; nothing
-- is silently ignored.
--
-- This is purely a guard rail. No legitimate Rivala feature should be
-- blocked. If an authorized future feature requires a column matching
-- one of these patterns (extremely unlikely), drop and recreate the
-- trigger via a follow-up migration, do not bypass it ad hoc.

CREATE OR REPLACE FUNCTION block_cashout_columns()
RETURNS event_trigger AS $$
DECLARE
  obj record;
BEGIN
  FOR obj IN
    SELECT * FROM pg_event_trigger_ddl_commands()
    WHERE schema_name = 'public'
      AND object_type IN ('table column', 'function', 'table')
  LOOP
    -- Match against forbidden tokens in the object identity.
    IF obj.object_identity ~* '\m(cashout|withdraw|cash_out|withdrawal|payout_real|real_money|crypto_payout)\M' THEN
      RAISE EXCEPTION
        'Object % blocked: matches Apple 5.3.3 / Google Play cashout policy. Identity: %',
        obj.object_type,
        obj.object_identity;
    END IF;
  END LOOP;
END;
$$ LANGUAGE plpgsql;

DROP EVENT TRIGGER IF EXISTS et_block_cashout_columns;

CREATE EVENT TRIGGER et_block_cashout_columns
  ON ddl_command_end
  WHEN TAG IN ('CREATE TABLE', 'ALTER TABLE', 'CREATE FUNCTION', 'CREATE OR REPLACE FUNCTION')
  EXECUTE FUNCTION block_cashout_columns();

COMMENT ON FUNCTION block_cashout_columns() IS
  'Apple 5.3.3 / Google Play cashout policy guard. Raises on forbidden DDL identifiers.';
