WITH requests AS (
    SELECT
        q.app_id,
        a.company_id,
        a.app_date
    FROM raw.scoring_requests q
    JOIN raw.loan_applications a ON a.app_id = q.app_id
),
financials AS (
    SELECT DISTINCT ON (a.app_id)
        a.app_id,
        f.total_liabilities::double precision
            / NULLIF(f.total_assets, 0) AS leverage
    FROM requests a
    JOIN raw.financial_statements f
        ON f.company_id = a.company_id
       AND f.submitted_date < a.app_date
    ORDER BY a.app_id, f.fiscal_year DESC, f.submitted_date DESC
),
tax AS (
    SELECT
        a.app_id,
        MAX(t.tax_debt_eom) > 0 AS has_debt
    FROM requests a
    JOIN raw.tax_monthly t
        ON t.company_id = a.company_id
       AND t.month BETWEEN a.app_date - INTERVAL '6 months'
                       AND a.app_date - INTERVAL '1 month'
    GROUP BY a.app_id
),
predictions AS (
    SELECT
        a.app_id,
        1.0 / (
            1.0 + EXP(
                -(
                    -3.2
                    + 1.2 * COALESCE(t.has_debt::int, 0)
                    + 2.0 * COALESCE(f.leverage, 0.5)
                )
            )
        ) AS pd
    FROM requests a
    LEFT JOIN financials f USING (app_id)
    LEFT JOIN tax t USING (app_id)
)
SELECT
    app_id,
    pd,
    NTILE(10) OVER (ORDER BY pd, app_id) AS rating
FROM predictions;