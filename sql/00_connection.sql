SELECT
    current_database() AS database_name,
    current_user AS database_user,
    to_regclass('raw.loan_applications') AS applications_table,
    to_regclass('raw.scoring_requests') AS scoring_requests_table,
    to_regclass('ml.model_runs') AS model_runs_table,
    to_regclass('ml.scores') AS scores_table;