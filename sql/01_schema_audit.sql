SELECT
    table_schema,
    table_name,
    ordinal_position,
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'raw'
   OR (
       table_schema = 'ml'
       AND table_name IN ('model_runs', 'scores')
   )
ORDER BY table_schema, table_name, ordinal_position;