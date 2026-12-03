-- Procedure: staging.sp_append_load
-- Purpose: Appends new records from landing.products into staging.products
-- Auditing: Logs execution status and errors to the audit schemaCREATE OR REPLACE PROCEDURE staging.sp_append_load()
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO staging.products (product_id, product_name, price, updated_at)
    SELECT l.product_id, l.product_name, l.price, l.updated_at
    FROM landing.products l
    LEFT JOIN staging.products s ON l.product_id = s.product_id
    WHERE s.product_id IS NULL AND l.is_deleted = FALSE;

EXCEPTION WHEN OTHERS THEN
    INSERT INTO audit.error_log (procedure_name, error_message)
    VALUES ('sp_append_load', SQLERRM);
END;
$$;
