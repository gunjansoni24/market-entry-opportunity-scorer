-- ============================================================
-- Market Entry Opportunity Score
-- ============================================================
-- METHODOLOGY
-- Every raw variable is min-max normalized to a 0-100 scale using the
-- range actually observed in this candidate set (not fixed external
-- bounds), so the score always reflects relative attractiveness across
-- the shortlist being evaluated. Two variables are inverted before
-- weighting, because for them LOW raw values are what make a market
-- attractive as an ENTRY (not investment) target:
--   * nomura_presence_level  -> "whitespace_score": a market Nomura
--     already fully operates in is not an entry opportunity, no matter
--     how attractive its fundamentals are.
--   * competitor_count       -> "competition_score": more incumbent
--     global banks means a smaller addressable wallet share and a
--     harder, slower ramp to profitability.
--
-- WEIGHTS (sum to 1.00) — justification:
--   growth_score        0.25  Forward demand for underwriting, M&A,
--                              and markets activity scales with GDP
--                              growth; weighted below depth because
--                              growth alone doesn't guarantee a
--                              monetizable capital market.
--   depth_score          0.30  Market cap/GDP is the single best proxy
--                              for the size of the addressable revenue
--                              pool (ECM, DCM, prime, flow trading) —
--                              given the heaviest weight for that reason.
--   reg_score             0.20  Regulatory openness determines HOW FAST
--                              and at what cost Nomura could actually
--                              stand up a licensed entity; a market can
--                              be attractive and still be a 3-5 year
--                              slog to enter (e.g. capital controls).
--   whitespace_score      0.15  Entry-specific penalty/reward: a
--                              genuine "market entry" study should not
--                              reward re-investing in markets already
--                              won.
--   competition_score     0.10  Smallest weight deliberately: some
--                              competitor presence is a healthy signal
--                              of a real institutional market (zero
--                              competitors can mean "too small/immature"
--                              rather than "wide open"), so this factor
--                              is directional, not dominant.
-- ============================================================

WITH bounds AS (
    SELECT
        MIN(gdp_growth_5yr_pct)   AS min_growth,   MAX(gdp_growth_5yr_pct)   AS max_growth,
        MIN(mkt_cap_to_gdp_pct)   AS min_depth,    MAX(mkt_cap_to_gdp_pct)   AS max_depth,
        MIN(reg_openness_score)   AS min_reg,      MAX(reg_openness_score)   AS max_reg,
        MIN(nomura_presence_level) AS min_pres,    MAX(nomura_presence_level) AS max_pres,
        MIN(competitor_count)     AS min_comp,     MAX(competitor_count)     AS max_comp
    FROM markets
),
normalized AS (
    SELECT
        m.country,
        m.region,
        m.gdp_growth_5yr_pct,
        m.mkt_cap_to_gdp_pct,
        m.reg_openness_score,
        m.nomura_presence_level,
        m.competitor_count,

        100.0 * (m.gdp_growth_5yr_pct - b.min_growth) / NULLIF(b.max_growth - b.min_growth, 0)
            AS growth_score,

        100.0 * (m.mkt_cap_to_gdp_pct - b.min_depth) / NULLIF(b.max_depth - b.min_depth, 0)
            AS depth_score,

        100.0 * (m.reg_openness_score - b.min_reg) / NULLIF(b.max_reg - b.min_reg, 0)
            AS reg_score,

        -- inverted: low existing presence -> high whitespace score
        100.0 * (b.max_pres - m.nomura_presence_level) / NULLIF(b.max_pres - b.min_pres, 0)
            AS whitespace_score,

        -- inverted: fewer incumbents -> higher competition score
        100.0 * (b.max_comp - m.competitor_count) / NULLIF(b.max_comp - b.min_comp, 0)
            AS competition_score
    FROM markets m CROSS JOIN bounds b
),
scored AS (
    SELECT
        *,
        ROUND(
            0.25 * growth_score +
            0.30 * depth_score +
            0.20 * reg_score +
            0.15 * whitespace_score +
            0.10 * competition_score
        , 1) AS opportunity_score
    FROM normalized
)
SELECT
    RANK() OVER (ORDER BY opportunity_score DESC) AS rank,
    country,
    region,
    gdp_growth_5yr_pct   AS gdp_growth_pct,
    mkt_cap_to_gdp_pct,
    reg_openness_score,
    nomura_presence_level,
    competitor_count,
    ROUND(growth_score,1)      AS growth_score,
    ROUND(depth_score,1)       AS depth_score,
    ROUND(reg_score,1)         AS reg_score,
    ROUND(whitespace_score,1)  AS whitespace_score,
    ROUND(competition_score,1) AS competition_score,
    opportunity_score
FROM scored
ORDER BY opportunity_score DESC;
