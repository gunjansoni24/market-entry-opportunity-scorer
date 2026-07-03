-- ============================================================
-- Market Entry Opportunity Scorer — Schema
-- Nomura Global Markets: greenfield / partner / acquire screening
-- ============================================================

DROP TABLE IF EXISTS markets;

CREATE TABLE markets (
    market_id               INTEGER PRIMARY KEY AUTOINCREMENT,
    country                 TEXT    NOT NULL UNIQUE,
    region                  TEXT    NOT NULL,

    -- Growth: 5-year forward real GDP growth, % (IMF WEO)
    gdp_growth_5yr_pct      REAL    NOT NULL,

    -- Capital markets depth: listed equity market cap / GDP, % (World Bank GFDD)
    mkt_cap_to_gdp_pct      REAL    NOT NULL,

    -- Regulatory openness: 0-100 composite of OECD FDI Regulatory
    -- Restrictiveness Index (inverted), capital account openness (Chinn-Ito),
    -- and ease of obtaining a broker-dealer / banking license for foreign entrants.
    -- 100 = fully open, 0 = effectively closed to foreign entry.
    reg_openness_score      REAL    NOT NULL,

    -- Existing Nomura footprint, 0-3 ordinal:
    -- 0 = no licensed presence
    -- 1 = representative office / minority-scope securities license
    -- 2 = licensed branch with narrow product coverage (e.g. AM/WM only)
    -- 3 = full-service platform (markets + IB + research)
    nomura_presence_level   INTEGER NOT NULL CHECK (nomura_presence_level BETWEEN 0 AND 3),

    -- Competitor presence: count of major global IBs with a licensed onshore
    -- platform (Goldman Sachs, JPMorgan, Morgan Stanley, Citi, UBS, Deutsche Bank,
    -- Bank of America, Barclays) — out of 8
    competitor_count        INTEGER NOT NULL CHECK (competitor_count BETWEEN 0 AND 8),

    data_vintage             TEXT   NOT NULL DEFAULT '2025-2026 (IMF WEO Apr-2026, World Bank GFDD latest, OECD FDI Index 2024)'
);
