CREATE OR REPLACE PROCEDURE staging.sp_full_load(
    p_source_schema TEXT DEFAULT 'landing',
    p_target_schema TEXT DEFAULT 'staging',
    p_table_name TEXT DEFAULT 'products'
)
LANGUAGE plpgsql
AS $$
BEGIN
    EXECUTE format('TRUNCATE TABLE %I.%I;', p_target_schema, p_table_name);

    EXECUTE format(
        'INSERT INTO %I.%I (product_id, product_name, price, updated_at)
         SELECT product_id, product_name, price, updated_at
         FROM %I.%I
         WHERE is_deleted = FALSE;',
        p_target_schema, p_table_name, p_source_schema, p_table_name
    );

EXCEPTION WHEN OTHERS THEN
    INSERT INTO audit.error_log (procedure_name, error_message)
    VALUES ('sp_full_load - ' || p_table_name, SQLERRM);
END;
$$;
