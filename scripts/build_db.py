#!/usr/bin/env python3
"""
Build the market-entry opportunity scorer database and print the ranked results.

Usage:
    python3 scripts/build_db.py
"""
import sqlite3
import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
SQL_DIR = ROOT / "sql"
DB_PATH = ROOT / "opportunity_scorer.db"


def build():
    DB_PATH.unlink(missing_ok=True)
    conn = sqlite3.connect(DB_PATH)
    cur = conn.cursor()

    cur.executescript((SQL_DIR / "schema.sql").read_text())
    cur.executescript((SQL_DIR / "seed_data.sql").read_text())
    conn.commit()
    return conn


def run_ranking(conn):
    query = (SQL_DIR / "scoring_query.sql").read_text()
    cur = conn.cursor()
    cur.execute(query)
    cols = [d[0] for d in cur.description]
    rows = cur.fetchall()

    widths = [
        max(len(str(c)), max((len(str(r[i])) for r in rows), default=0))
        for i, c in enumerate(cols)
    ]

    def fmt(vals):
        return " | ".join(str(v).ljust(w) for v, w in zip(vals, widths))

    print(fmt(cols))
    print("-+-".join("-" * w for w in widths))
    for r in rows:
        print(fmt(r))


if __name__ == "__main__":
    conn = build()
    print(f"Built {DB_PATH.relative_to(ROOT)}\n")
    run_ranking(conn)
    conn.close()
