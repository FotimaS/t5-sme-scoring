SELECT
    app_id,
    app_date,
    default_12m,
    COUNT(*) OVER (PARTITION BY app_id) AS rows_per_app
FROM sandbox.target_12m
ORDER BY app_id;
