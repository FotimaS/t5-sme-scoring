WITH train_loans AS (
    SELECT
        l.loan_id,
        l.app_id,
        l.disbursed_date,
        a.app_date
    FROM raw.loans l
    JOIN raw.loan_applications a ON a.app_id = l.app_id
    WHERE a.app_date >= DATE '2021-01-01'
      AND a.app_date < DATE '2025-05-01'
      AND NOT EXISTS (
          SELECT 1
          FROM raw.scoring_requests q
          WHERE q.app_id = l.app_id
      )
),
loan_history AS (
    SELECT
        l.loan_id,
        l.app_id,
        l.app_date,
        l.disbursed_date,
        MIN(s.report_month) AS first_report_month,
        MAX(s.report_month) AS last_report_month
    FROM train_loans l
    LEFT JOIN raw.loan_status_monthly s ON s.loan_id = l.loan_id
    GROUP BY l.loan_id, l.app_id, l.app_date, l.disbursed_date
)
SELECT
    EXTRACT(YEAR FROM app_date)::int AS application_year,
    COUNT(*) AS loan_count,
    COUNT(DISTINCT app_id) AS application_count,
    COUNT(*) FILTER (
        WHERE disbursed_date IS NULL
    ) AS missing_disbursed_date,
    COUNT(*) FILTER (
        WHERE first_report_month IS NULL
    ) AS without_monthly_history,
    COUNT(*) FILTER (
        WHERE first_report_month < DATE_TRUNC('month', disbursed_date)
    ) AS history_before_disbursement_month,
    COUNT(*) FILTER (
        WHERE last_report_month >= DATE_TRUNC(
            'month', disbursed_date + INTERVAL '12 months'
        )
    ) AS reaches_12th_month_boundary,
    MAX(last_report_month) AS latest_report_month
FROM loan_history
GROUP BY 1
ORDER BY 1;