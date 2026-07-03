-- ============================================================
-- Seed data: 20 candidate markets
-- Includes 3 "control" markets where Nomura already runs a full
-- platform (India, Singapore, Malaysia) as a sanity check — a
-- correctly-specified opportunity score should rank these LOW on
-- entry opportunity despite strong fundamentals, because the
-- whitespace has already been captured.
-- ============================================================

INSERT INTO markets (country, region, gdp_growth_5yr_pct, mkt_cap_to_gdp_pct, reg_openness_score, nomura_presence_level, competitor_count) VALUES
('India',          'South Asia',        6.5, 120,  55, 3, 7),
('Singapore',       'SE Asia',           2.5, 130,  90, 3, 8),
('Malaysia',        'SE Asia',           4.5, 100,  65, 3, 5),
('Indonesia',       'SE Asia',           5.0,  45,  55, 1, 5),
('Vietnam',         'SE Asia',           6.5,  35,  50, 0, 2),
('Philippines',     'SE Asia',           6.0,  30,  55, 0, 3),
('Thailand',        'SE Asia',           3.0,  90,  60, 1, 5),
('Bangladesh',      'South Asia',        6.0,  10,  40, 0, 1),
('Saudi Arabia',    'Middle East',       4.0,  75,  55, 0, 6),
('UAE',             'Middle East',       4.5,  45,  80, 2, 7),
('Turkey',          'Middle East',       3.0,  25,  45, 0, 4),
('Poland',          'CEE',               3.0,  30,  75, 0, 4),
('Brazil',          'Latin America',     2.0,  40,  55, 1, 7),
('Mexico',          'Latin America',     2.0,  30,  60, 0, 6),
('Chile',           'Latin America',     2.3,  80,  75, 0, 4),
('Colombia',        'Latin America',     2.8,  15,  55, 0, 3),
('South Africa',    'Sub-Saharan Africa',1.5, 280,  65, 0, 6),
('Nigeria',         'Sub-Saharan Africa',3.5,  12,  40, 0, 2),
('Kenya',           'Sub-Saharan Africa',5.0,  15,  50, 0, 2),
('Egypt',           'MENA',              4.0,  12,  40, 0, 2);
