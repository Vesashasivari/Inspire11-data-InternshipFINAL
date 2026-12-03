-- Procedure: staging.sp_upsert_load
-- Purpose: Performs an upsert from landing.products to staging.products using JOIN logic
-- Auditing: Logs any execution errors to audit.error_logCREATE OR REPLACE PROCEDURE staging.sp_upsert_load()
LANGUAGE plpgsql
AS $$
BEGIN
    -- Update existing records using a JOIN (FROM clause in Postgres UPDATE)
    UPDATE staging.products s
    SET product_name = l.product_name,
        price = l.price,
        updated_at = l.updated_at
    FROM landing.products l
    WHERE s.product_id = l.product_id 
      AND l.is_deleted = FALSE;

    -- Insert new records using a LEFT JOIN
    INSERT INTO staging.products (product_id, product_name, price, updated_at)
    SELECT l.product_id, l.product_name, l.price, l.updated_at
    FROM landing.products l
    LEFT JOIN staging.products s ON l.product_id = s.product_id
    WHERE s.product_id IS NULL 
      AND l.is_deleted = FALSE;

EXCEPTION WHEN OTHERS THEN
    INSERT INTO audit.error_log (procedure_name, error_message)
    VALUES ('sp_upsert_load', SQLERRM);
END;
$$;
