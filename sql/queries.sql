-- =====================================================================
-- World Happiness Report Analysis: What drives a happier country?
-- Author : Imanathul Reyyan
-- Tool   : SQLite (DB Browser for SQLite)
-- Input  : happy_clean.csv (cleaned in Excel, 2,363 rows, 15 columns)
--          imported with "Column names in first line" TICKED as
--          a table named  happy_import
-- Rule   : trends, regions and drivers use 2011-2023 (period = '2011-2023').
--          2005-2010 has too few countries (27 in 2005, 89 in 2006).
-- =====================================================================


-- =====================================================================
-- PART 0: SETUP (run once)
-- Builds a typed table. Blank cells become NULL, never zero.
-- =====================================================================
DROP VIEW  IF EXISTS v_recent;
DROP VIEW  IF EXISTS v_country_summary;
DROP VIEW  IF EXISTS v_region_year;
DROP TABLE IF EXISTS happiness;

CREATE TABLE happiness AS
SELECT
    rowid                                              AS id,
    TRIM("Country")                                    AS country,
    CAST("Year" AS INTEGER)                            AS year,
    CAST(NULLIF(TRIM("Happiness Score"),'')        AS REAL) AS score,
    CAST(NULLIF(TRIM("Log GDP"),'')                AS REAL) AS gdp,
    CAST(NULLIF(TRIM("Social Support"),'')         AS REAL) AS social,
    CAST(NULLIF(TRIM("Life expectancy"),'')        AS REAL) AS life_exp,
    CAST(NULLIF(TRIM("Freedom"),'')                AS REAL) AS freedom,
    CAST(NULLIF(TRIM("Generosity"),'')             AS REAL) AS generosity,
    CAST(NULLIF(TRIM("Corruption Perceptions"),'') AS REAL) AS corruption,
    CAST(NULLIF(TRIM("Positive Affect"),'')        AS REAL) AS pos_affect,
    CAST(NULLIF(TRIM("Negative Affect"),'')        AS REAL) AS neg_affect,
    "Region"          AS region,
    "Record Status"   AS record_status,
    "Happiness Band"  AS band,
    "Period"          AS period
FROM happy_import;

-- 2011-2023 only (the analysis period)
CREATE VIEW v_recent AS
SELECT * FROM happiness WHERE period = '2011-2023';


-- =====================================================================
-- PART 1: DATA CHECKS
-- =====================================================================

-- 1.1. Preview
SELECT * FROM happiness LIMIT 10;

-- 1.2. Size of the data (expect 2,363 rows, 165 countries, 2005 to 2023)
SELECT COUNT(*)                 AS rows_total,
       COUNT(DISTINCT country)  AS countries,
       MIN(year)                AS first_year,
       MAX(year)                AS last_year,
       COUNT(DISTINCT region)   AS regions
FROM happiness;

-- 1.3. Coverage per year: how many countries are measured each year
SELECT year,
       COUNT(*)                   AS countries,
       ROUND(AVG(score), 2)       AS avg_score
FROM happiness
GROUP BY year
ORDER BY year;

-- 1.4. Missing values by indicator (blank cells are kept, not filled)
SELECT COUNT(*) - COUNT(gdp)        AS missing_gdp,
       COUNT(*) - COUNT(social)     AS missing_social,
       COUNT(*) - COUNT(life_exp)   AS missing_life_exp,
       COUNT(*) - COUNT(freedom)    AS missing_freedom,
       COUNT(*) - COUNT(generosity) AS missing_generosity,
       COUNT(*) - COUNT(corruption) AS missing_corruption,
       COUNT(*) - COUNT(pos_affect) AS missing_pos_affect,
       COUNT(*) - COUNT(neg_affect) AS missing_neg_affect
FROM happiness;


-- =====================================================================
-- PART 2: HOW HAPPY IS THE WORLD?
-- =====================================================================

-- 2.1. Overall happiness, 2011-2023
SELECT COUNT(*)                                          AS country_years,
       ROUND(AVG(score), 2)                              AS avg_score,
       ROUND(MIN(score), 2)                              AS lowest,
       ROUND(MAX(score), 2)                              AS highest,
       ROUND(100.0 * SUM(score >= 7) / COUNT(*), 1)      AS pct_7_plus,
       ROUND(100.0 * SUM(score <  4) / COUNT(*), 1)      AS pct_below_4
FROM v_recent;

-- 2.2. Happiness bands in 2023
SELECT band,
       COUNT(*)                                             AS countries,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)   AS share_pct
FROM happiness
WHERE year = 2023
GROUP BY band
ORDER BY CASE band WHEN '7 and above' THEN 1 WHEN '6 to 6.9' THEN 2
                   WHEN '5 to 5.9' THEN 3 WHEN '4 to 4.9' THEN 4 ELSE 5 END;

-- 2.3. Yearly trend with change from the previous year (LAG), 2011-2023
SELECT year,
       COUNT(*)                                           AS countries,
       ROUND(AVG(score), 2)                               AS avg_score,
       ROUND(AVG(score) - LAG(AVG(score)) OVER (ORDER BY year), 2) AS change_vs_prev
FROM v_recent
GROUP BY year
ORDER BY year;

-- 2.4. Top 10 happiest countries in 2023
SELECT RANK() OVER (ORDER BY score DESC) AS rank_2023,
       country, region, ROUND(score, 2) AS score
FROM happiness
WHERE year = 2023
ORDER BY score DESC
LIMIT 10;

-- 2.5. Bottom 10 countries in 2023
SELECT RANK() OVER (ORDER BY score ASC) AS rank_from_bottom,
       country, region, ROUND(score, 2) AS score
FROM happiness
WHERE year = 2023
ORDER BY score ASC
LIMIT 10;


-- =====================================================================
-- PART 3: WHERE ARE PEOPLE HAPPIEST?
-- =====================================================================

-- 3.1. Average happiness by region, 2011-2023
SELECT region,
       COUNT(DISTINCT country)  AS countries,
       ROUND(AVG(score), 2)     AS avg_score
FROM v_recent
GROUP BY region
ORDER BY avg_score DESC;

-- 3.2. Happiest country in every region in 2023 (RANK with PARTITION BY)
WITH ranked AS (
    SELECT region, country, score,
           RANK() OVER (PARTITION BY region ORDER BY score DESC) AS rnk
    FROM happiness
    WHERE year = 2023
)
SELECT region, country, ROUND(score, 2) AS score
FROM ranked
WHERE rnk = 1
ORDER BY score DESC;


-- =====================================================================
-- PART 4: WHAT DRIVES A HAPPIER COUNTRY?
-- =====================================================================

-- 4.1. What separates happy from unhappy countries? Factor averages by band
SELECT band,
       COUNT(*)                    AS country_years,
       ROUND(AVG(score), 2)        AS happiness,
       ROUND(AVG(gdp), 2)          AS log_gdp,
       ROUND(AVG(social), 2)       AS social_support,
       ROUND(AVG(life_exp), 1)     AS life_expectancy,
       ROUND(AVG(freedom), 2)      AS freedom,
       ROUND(AVG(corruption), 2)   AS corruption,
       ROUND(AVG(generosity), 2)   AS generosity
FROM v_recent
GROUP BY band
ORDER BY happiness DESC;

-- 4.2. Income quartiles (NTILE on Log GDP) against happiness
WITH q AS (
    SELECT score, gdp, NTILE(4) OVER (ORDER BY gdp) AS quartile
    FROM v_recent WHERE gdp IS NOT NULL
)
SELECT quartile,
       CASE quartile WHEN 1 THEN 'Lowest income' WHEN 2 THEN 'Lower middle'
                     WHEN 3 THEN 'Upper middle'  ELSE 'Highest income' END AS income_group,
       COUNT(*)              AS country_years,
       ROUND(AVG(gdp), 2)    AS avg_log_gdp,
       ROUND(AVG(score), 2)  AS avg_happiness
FROM q GROUP BY quartile ORDER BY quartile;

-- 4.3. Social support quartiles against happiness
WITH q AS (
    SELECT score, social, NTILE(4) OVER (ORDER BY social) AS quartile
    FROM v_recent WHERE social IS NOT NULL
)
SELECT quartile,
       COUNT(*)                AS country_years,
       ROUND(AVG(social), 2)   AS avg_social_support,
       ROUND(AVG(score), 2)    AS avg_happiness
FROM q GROUP BY quartile ORDER BY quartile;

-- 4.4. Life expectancy quartiles against happiness
WITH q AS (
    SELECT score, life_exp, NTILE(4) OVER (ORDER BY life_exp) AS quartile
    FROM v_recent WHERE life_exp IS NOT NULL
)
SELECT quartile,
       COUNT(*)                  AS country_years,
       ROUND(AVG(life_exp), 1)   AS avg_life_expectancy,
       ROUND(AVG(score), 2)      AS avg_happiness
FROM q GROUP BY quartile ORDER BY quartile;

-- 4.5. How strongly does each factor move with happiness?
-- R-squared = share of the variation in happiness that goes with the factor.
-- (Calculated without SQRT so it works in every SQLite build. Direction is
--  the sign of the covariance. Only rows with both values are used.)
WITH pairs AS (
    SELECT 'Log GDP' AS factor, score AS y, gdp AS x FROM v_recent WHERE gdp IS NOT NULL
    UNION ALL SELECT 'Social Support', score, social      FROM v_recent WHERE social IS NOT NULL
    UNION ALL SELECT 'Life Expectancy', score, life_exp   FROM v_recent WHERE life_exp IS NOT NULL
    UNION ALL SELECT 'Freedom', score, freedom            FROM v_recent WHERE freedom IS NOT NULL
    UNION ALL SELECT 'Generosity', score, generosity      FROM v_recent WHERE generosity IS NOT NULL
    UNION ALL SELECT 'Corruption Perceptions', score, corruption FROM v_recent WHERE corruption IS NOT NULL
),
stats AS (
    SELECT factor,
           COUNT(*)                                        AS n,
           AVG(x) AS mx, AVG(y) AS my,
           AVG(x*y) - AVG(x)*AVG(y)                        AS cov,
           AVG(x*x) - AVG(x)*AVG(x)                        AS vx,
           AVG(y*y) - AVG(y)*AVG(y)                        AS vy
    FROM pairs GROUP BY factor
)
SELECT factor,
       n AS country_years,
       CASE WHEN cov > 0 THEN 'higher with happiness' ELSE 'lower with happiness' END AS direction,
       ROUND(cov*cov / (vx*vy), 2) AS r_squared
FROM stats
ORDER BY r_squared DESC;

-- 4.6. Rich but not happy, and happy but not rich (2023)
-- Income half (NTILE 2) against happiness half (NTILE 2)
WITH t AS (
    SELECT country, region, score, gdp,
           NTILE(2) OVER (ORDER BY gdp)   AS income_half,
           NTILE(2) OVER (ORDER BY score) AS happy_half
    FROM happiness
    WHERE year = 2023 AND gdp IS NOT NULL
)
SELECT CASE WHEN income_half = 2 AND happy_half = 2 THEN 'Higher income, happier'
            WHEN income_half = 1 AND happy_half = 1 THEN 'Lower income, less happy'
            WHEN income_half = 1 AND happy_half = 2 THEN 'Lower income, but happier (beats its income)'
            ELSE 'Higher income, but less happy' END AS group_name,
       COUNT(*) AS countries
FROM t
GROUP BY group_name
ORDER BY countries DESC;

-- 4.7. The countries that beat their income most in 2023
-- (lower-income half but in the happier half)
WITH t AS (
    SELECT country, region, score, gdp,
           NTILE(2) OVER (ORDER BY gdp)   AS income_half,
           NTILE(2) OVER (ORDER BY score) AS happy_half
    FROM happiness
    WHERE year = 2023 AND gdp IS NOT NULL
)
SELECT country, region, ROUND(score, 2) AS score, ROUND(gdp, 2) AS log_gdp
FROM t
WHERE income_half = 1 AND happy_half = 2
ORDER BY score DESC
LIMIT 10;


-- =====================================================================
-- PART 5: WHO IS RISING AND WHO IS FALLING?
-- =====================================================================

-- 5.1. Biggest improvers, 2011 to 2023 (countries measured in both years)
WITH a AS (SELECT country, score AS s2011 FROM happiness WHERE year = 2011),
     b AS (SELECT country, score AS s2023 FROM happiness WHERE year = 2023)
SELECT a.country,
       ROUND(a.s2011, 2)           AS score_2011,
       ROUND(b.s2023, 2)           AS score_2023,
       ROUND(b.s2023 - a.s2011, 2) AS change
FROM a JOIN b USING (country)
ORDER BY change DESC
LIMIT 10;

-- 5.2. Biggest decliners, 2011 to 2023
WITH a AS (SELECT country, score AS s2011 FROM happiness WHERE year = 2011),
     b AS (SELECT country, score AS s2023 FROM happiness WHERE year = 2023)
SELECT a.country,
       ROUND(a.s2011, 2)           AS score_2011,
       ROUND(b.s2023, 2)           AS score_2023,
       ROUND(b.s2023 - a.s2011, 2) AS change
FROM a JOIN b USING (country)
ORDER BY change ASC
LIMIT 10;

-- 5.3. Sri Lanka against South Asia and the world, by year (2011-2023)
WITH sl AS (SELECT year, score AS sri_lanka FROM happiness WHERE country = 'Sri Lanka'),
     sa AS (SELECT year, AVG(score) AS south_asia FROM happiness WHERE region = 'South Asia' GROUP BY year),
     wd AS (SELECT year, AVG(score) AS world FROM happiness GROUP BY year)
SELECT wd.year,
       ROUND(sl.sri_lanka, 2) AS sri_lanka,
       ROUND(sa.south_asia, 2) AS south_asia,
       ROUND(wd.world, 2) AS world
FROM wd
LEFT JOIN sl USING (year)
LEFT JOIN sa USING (year)
WHERE wd.year >= 2011
ORDER BY wd.year;


-- =====================================================================
-- PART 6: VIEWS FOR POWER BI
-- =====================================================================

-- One row per country: 2011-2023 averages
CREATE VIEW v_country_summary AS
SELECT country, region,
       COUNT(*)                AS years_measured,
       ROUND(AVG(score), 2)    AS avg_score,
       ROUND(AVG(gdp), 2)      AS avg_log_gdp,
       ROUND(AVG(social), 2)   AS avg_social_support,
       ROUND(AVG(life_exp), 1) AS avg_life_expectancy,
       ROUND(AVG(freedom), 2)  AS avg_freedom,
       ROUND(AVG(corruption),2) AS avg_corruption
FROM v_recent
GROUP BY country, region;

-- One row per region and year
CREATE VIEW v_region_year AS
SELECT region, year,
       COUNT(*)             AS countries,
       ROUND(AVG(score), 2) AS avg_score
FROM v_recent
GROUP BY region, year;

-- 6.1. Top 10 countries over the whole period (needs 8+ years of data)
SELECT country, region, years_measured, avg_score
FROM v_country_summary
WHERE years_measured >= 8
ORDER BY avg_score DESC
LIMIT 10;

-- 6.2. Check the region view
SELECT * FROM v_region_year ORDER BY region, year LIMIT 15;
