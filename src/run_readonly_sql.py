import argparse
import csv
import sys
from pathlib import Path

from db import ROOT, connect


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("sql_file", type=Path)
    args = parser.parse_args()

    query = (ROOT / args.sql_file).read_text(encoding="utf-8-sig")

    with connect() as conn:
        conn.read_only = True
        with conn.cursor() as cursor:
            cursor.execute(query)
            writer = csv.writer(sys.stdout, delimiter="\t", lineterminator="\n")
            writer.writerow([column.name for column in cursor.description])
            writer.writerows(cursor)


if __name__ == "__main__":
    main()