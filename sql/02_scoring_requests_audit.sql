SELECT
    COUNT(*) AS request_rows,
    COUNT(DISTINCT q.app_id) AS unique_app_ids,
    COUNT(*) FILTER (WHERE q.app_id IS NULL) AS null_app_ids,
    COUNT(*) FILTER (WHERE a.app_id IS NULL) AS missing_applications,
    MIN(a.app_date) AS first_app_date,
    MAX(a.app_date) AS last_app_date
FROM raw.scoring_requests q
LEFT JOIN raw.loan_applications a ON a.app_id = q.app_id;