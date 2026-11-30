import argparse
import math
from collections import Counter
from pathlib import Path

from db import ROOT, connect


EXPECTED_REQUESTS = 1741
MODEL_NAME = "taxdebt_leverage"


def validate_scores(scores, requested_ids):
    if len(requested_ids) != EXPECTED_REQUESTS:
        raise SystemExit(f"Test arizalari soni: {len(requested_ids)}")

    if None in requested_ids or len(set(requested_ids)) != EXPECTED_REQUESTS:
        raise SystemExit("Test ro‘yxatida NULL yoki takroriy app_id bor.")

    scored_ids = [app_id for app_id, _, _ in scores]
    if len(scored_ids) != EXPECTED_REQUESTS or set(scored_ids) != set(requested_ids):
        raise SystemExit("Baseline natijalari test app_id ro‘yxatiga mos kelmadi.")

    for app_id, pd, rating in scores:
        if pd is None or not math.isfinite(pd) or not 0 <= pd <= 1:
            raise SystemExit(f"PD qiymati yaroqsiz. app_id={app_id}")
        if rating is None or not 1 <= rating <= 10:
            raise SystemExit(f"Rating qiymati yaroqsiz. app_id={app_id}")

    counts = Counter(rating for _, _, rating in scores)
    if max(counts.values()) / len(scores) > 0.25:
        raise SystemExit("Reyting darajalaridan biri portfelning 25% idan oshgan.")

    print(f"Coverage: {len(scores)}/{len(requested_ids)}")
    print(f"Rating taqsimoti: {dict(sorted(counts.items()))}")


def main():
    parser = argparse.ArgumentParser()
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--dry-run", action="store_true")
    mode.add_argument("--submit", action="store_true")
    parser.add_argument("--team")
    args = parser.parse_args()

    team = args.team.strip() if args.team else ""
    if args.submit and not team:
        parser.error("--submit uchun --team kerak.")

    sql_file = Path(ROOT, "sql", "03_baseline_scores.sql")
    query = sql_file.read_text(encoding="utf-8-sig")

    with connect() as conn:
        conn.read_only = args.dry_run
        with conn.cursor() as cursor:
            cursor.execute("SELECT app_id FROM raw.scoring_requests")
            requested_ids = [row[0] for row in cursor.fetchall()]

            cursor.execute(query)
            scores = cursor.fetchall()
            validate_scores(scores, requested_ids)

            if args.dry_run:
                return

            cursor.execute(
                """
                INSERT INTO ml.model_runs (student_name, model_name)
                VALUES (%s, %s)
                RETURNING run_id
                """,
                (team, MODEL_NAME),
            )
            run_id = cursor.fetchone()[0]

            cursor.executemany(
                """
                INSERT INTO ml.scores (run_id, app_id, pd, rating)
                VALUES (%s, %s, %s, %s)
                """,
                [(run_id, app_id, pd, rating) for app_id, pd, rating in scores],
            )

    print(f"run_id={run_id}")


if __name__ == "__main__":
    main()