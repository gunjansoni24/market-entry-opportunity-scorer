# Global Market Expansion Scorecard

A SQL-driven ranking of 20 candidate markets for global markets/investment-bank
expansion, built around a Nomura Global Markets framing. Replaces a qualitative
"where should we enter next" essay with a reproducible, weighted scoring model —
one SQL query, five variables, explicit and justified weights, a build/partner/acquire
recommendation for the top 3.

## Quickstart

```bash
git clone https://github.com/<your-username>/market-entry-opportunity-scorer.git
cd market-entry-opportunity-scorer
python3 scripts/build_db.py
```

This builds `opportunity_scorer.db` from `sql/schema.sql` + `sql/seed_data.sql`, runs
`sql/scoring_query.sql`, and prints the full ranked table. No dependencies beyond
Python 3's standard library (`sqlite3`).

## What's here

```
sql/
  schema.sql           table definition
  seed_data.sql         20-market dataset (17 candidates + 3 controls)
  scoring_query.sql     the ranking query: CTEs for min-max normalization,
                         weighted sum, RANK() OVER (ORDER BY ...)
scripts/
  build_db.py            builds the db, prints results — the only thing you need to run
docs/
  ANALYSIS.md            full writeup: methodology, weight justification,
                          robustness/sensitivity check, build/partner/acquire
                          recommendations for the top 3
```

## Method, in short

Five variables per market — GDP growth, capital market depth (mkt cap/GDP), regulatory
openness, existing incumbent presence, competitor count — each min-max normalized
*within the candidate set* (computed dynamically in SQL, not hardcoded), then combined
into a weighted opportunity score:

| Factor | Weight |
|---|---:|
| Capital market depth | 0.30 |
| GDP growth | 0.25 |
| Regulatory openness | 0.20 |
| Whitespace (inverse of existing presence) | 0.15 |
| Competitive intensity (inverse of competitor count) | 0.10 |

Three markets where the firm already runs a full platform (India, Singapore, Malaysia)
are included as **controls** — a correctly specified model should rank these *low* on
entry opportunity despite strong fundamentals, since that whitespace is already
captured. It does (see `docs/ANALYSIS.md` §4).

## Top 3 result

| Rank | Market | Score | Recommendation |
|---:|---|---:|---|
| 1 | South Africa | 57.9 | Partner / minority acquire |
| 2 | Vietnam | 55.3 | Build |
| 3 | Philippines | 52.9 | Build (phased) |

Full reasoning, a data-outlier check on South Africa's market-depth number, and a
robustness re-run (winsorized) are in [`docs/ANALYSIS.md`](docs/ANALYSIS.md).

## Data

Directional estimates at 2025–2026 vintage from IMF WEO, World Bank GFDD, and the OECD
FDI Regulatory Restrictiveness Index — see `docs/ANALYSIS.md` §2 for the full sourcing
table and honest caveats on data freshness. Swap in a live API pull and the SQL doesn't
change, only the numbers refresh.

## License

MIT — see [LICENSE](LICENSE).
