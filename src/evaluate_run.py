import argparse
import csv
import sys

from db import connect


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("run_id", type=int)
    args = parser.parse_args()

    with connect() as conn:
        with conn.cursor() as cursor:
            cursor.execute("SELECT * FROM eval.score_run(%s)", (args.run_id,))
            columns = [column.name for column in cursor.description]
            rows = cursor.fetchall()

    writer = csv.writer(sys.stdout, delimiter="\t", lineterminator="\n")
    writer.writerow(columns)
    writer.writerows(rows)


if __name__ == "__main__":
    main()