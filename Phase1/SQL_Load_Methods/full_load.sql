CREATE OR REPLACE PROCEDURE staging.sp_full_load()
LANGUAGE plpgsql
AS $$
BEGIN
    TRUNCATE TABLE staging.products;
    
    INSERT INTO staging.products (product_id, product_name, price, updated_at)
    SELECT product_id, product_name, price, updated_at
    FROM landing.products
    WHERE is_deleted = FALSE;

EXCEPTION WHEN OTHERS THEN
    INSERT INTO audit.error_log (procedure_name, error_message)
    VALUES ('sp_full_load', SQLERRM);
END;
$$;
