-- Procedure: staging.sp_incremental_load
-- Purpose: Loads only new or modified records since the last watermark in the config table
-- Auditing: Updates watermark metadata and logs errors to the audit schemaCREATE OR REPLACE PROCEDURE staging.sp_incremental_load()
LANGUAGE plpgsql
AS $$
DECLARE
    v_last_load TIMESTAMP;
    v_max_timestamp TIMESTAMP;
BEGIN
    -- Get the last successful load timestamp
    SELECT last_loaded_timestamp INTO v_last_load
    FROM audit.etl_config
    WHERE table_name = 'products';

    -- Update existing records modified since last load
    UPDATE staging.products s
    SET product_name = l.product_name,
        price = l.price,
        updated_at = l.updated_at
    FROM landing.products l
    WHERE s.product_id = l.product_id 
      AND l.updated_at > v_last_load;

    -- Insert new records added since last load
    INSERT INTO staging.products (product_id, product_name, price, updated_at)
    SELECT l.product_id, l.product_name, l.price, l.updated_at
    FROM landing.products l
    LEFT JOIN staging.products s ON l.product_id = s.product_id
    WHERE s.product_id IS NULL 
      AND l.updated_at > v_last_load;

    -- Update the configuration table with the newest timestamp processed
    SELECT MAX(updated_at) INTO v_max_timestamp FROM landing.products;
    
    IF v_max_timestamp > v_last_load THEN
        UPDATE audit.etl_config
        SET last_loaded_timestamp = v_max_timestamp
        WHERE table_name = 'products';
    END IF;

EXCEPTION WHEN OTHERS THEN
    INSERT INTO audit.error_log (procedure_name, error_message)
    VALUES ('sp_incremental_load', SQLERRM);
END;
$$;
