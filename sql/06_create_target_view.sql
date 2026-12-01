WITH train_loans AS (
    SELECT
        l.loan_id,
        l.app_id,
        a.app_date,
        l.disbursed_date,
        l.disbursed_date + INTERVAL '12 months' AS window_end
    FROM raw.loans l
    JOIN raw.loan_applications a USING (app_id)
    WHERE a.app_date >= DATE '2021-01-01'
      AND a.app_date < DATE '2025-05-01'
      AND NOT EXISTS (
          SELECT 1
          FROM raw.scoring_requests q
          WHERE q.app_id = l.app_id
      )
),
loan_flags AS (
    SELECT
        l.loan_id,
        l.app_id,
        l.app_date,
        COALESCE(BOOL_OR(
            s.dpd >= 90
            OR s.is_restructured IS TRUE
            OR s.is_written_off IS TRUE
        ), FALSE) AS has_default,
        COUNT(DISTINCT DATE_TRUNC('month', s.report_month)) FILTER (
            WHERE DATE_TRUNC('month', s.report_month)
                    > DATE_TRUNC('month', l.disbursed_date)
              AND s.dpd IS NOT NULL
              AND s.is_restructured IS NOT NULL
              AND s.is_written_off IS NOT NULL
        ) = 12 AS has_full_history
    FROM train_loans l
    LEFT JOIN raw.loan_status_monthly s
        ON s.loan_id = l.loan_id
       AND s.report_month >= l.disbursed_date
       AND s.report_month <= l.window_end
    GROUP BY l.loan_id, l.app_id, l.app_date
),
application_targets AS (
    SELECT
        app_id,
        app_date,
        CASE
            WHEN BOOL_OR(has_default) THEN 1
            WHEN BOOL_AND(has_full_history) THEN 0
            ELSE NULL
        END AS default_12m
    FROM loan_flags
    GROUP BY app_id, app_date
)
SELECT
    EXTRACT(YEAR FROM app_date)::int AS application_year,
    COUNT(*) AS total_applications,
    COUNT(*) FILTER (WHERE default_12m = 1) AS defaults,
    COUNT(*) FILTER (WHERE default_12m = 0) AS non_defaults,
    COUNT(*) FILTER (WHERE default_12m IS NULL) AS unknown,
    ROUND(100 * AVG(default_12m::numeric), 2) AS default_rate_pct
FROM application_targets
GROUP BY 1
ORDER BY 1;