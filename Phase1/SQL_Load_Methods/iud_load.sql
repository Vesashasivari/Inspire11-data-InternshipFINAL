-- Procedure: staging.sp_iud_load
-- Purpose: Synchronizes staging.products using explicit INSERT, UPDATE, and DELETE logic
-- Auditing: Logs execution status and errors to the audit schema

CREATE OR REPLACE PROCEDURE staging.sp_iud_load()
LANGUAGE plpgsql
AS $$
BEGIN
    -- 1. Delete flagged records
    DELETE FROM staging.products s
    USING landing.products l
    WHERE s.product_id = l.product_id 
      AND l.is_deleted = TRUE;

    -- 2. Update existing records
    UPDATE staging.products s
    SET product_name = l.product_name,
        price = l.price,
        updated_at = l.updated_at
    FROM landing.products l
    WHERE s.product_id = l.product_id 
      AND l.is_deleted = FALSE;

    -- 3. Insert new records
    INSERT INTO staging.products (product_id, product_name, price, updated_at)
    SELECT l.product_id, l.product_name, l.price, l.updated_at
    FROM landing.products l
    LEFT JOIN staging.products s ON l.product_id = s.product_id
    WHERE s.product_id IS NULL 
      AND l.is_deleted = FALSE;

EXCEPTION WHEN OTHERS THEN
    INSERT INTO audit.error_log (procedure_name, error_message)
    VALUES ('sp_iud_load', SQLERRM);
END;
$$;
