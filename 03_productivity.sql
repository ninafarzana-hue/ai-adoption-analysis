USE AI_Business_Impact;
GO

-- Columns follow the order in the original OECD CSV.
CREATE TABLE dbo.Productivity_Raw (
    structure                 NVARCHAR(100),
    structure_id              NVARCHAR(500),
    structure_name            NVARCHAR(500),
    action                    NVARCHAR(100),
    country_code              NVARCHAR(100),
    country_name              NVARCHAR(500),
    frequency_code            NVARCHAR(100),
    frequency_label           NVARCHAR(100),
    measure_code              NVARCHAR(100),
    measure_label             NVARCHAR(500),
    industry_code             NVARCHAR(100),
    industry_label            NVARCHAR(500),
    unit_code                 NVARCHAR(100),
    unit_label                NVARCHAR(500),
    price_base_code           NVARCHAR(100),
    price_base_label          NVARCHAR(500),
    transformation_code       NVARCHAR(100),
    transformation_label      NVARCHAR(500),
    asset_code                NVARCHAR(100),
    asset_label               NVARCHAR(500),
    conversion_code           NVARCHAR(100),
    conversion_label          NVARCHAR(500),
    year_value                NVARCHAR(100),
    time_period_label         NVARCHAR(100),
    productivity_value        NVARCHAR(100),
    observation_value_label   NVARCHAR(100),
    observation_status_code   NVARCHAR(100),
    observation_status_label  NVARCHAR(500),
    unit_multiplier_code      NVARCHAR(100),
    unit_multiplier_label     NVARCHAR(100),
    base_period_code          NVARCHAR(100),
    base_period_label         NVARCHAR(100),
    decimals_code             NVARCHAR(100),
    decimals_label            NVARCHAR(100)
);

-- Import the productivity CSV.
BULK INSERT dbo.Productivity_Raw
FROM '/var/opt/mssql/data/OECD_productivity_2024.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2
);

-- Check the imported rows.
SELECT COUNT(*) AS total_rows
FROM dbo.Productivity_Raw;

SELECT
    country_code,
    country_name,
    year_value,
    productivity_value
FROM dbo.Productivity_Raw
ORDER BY country_name;

-- Check for missing or invalid country codes, years and values.
SELECT *
FROM dbo.Productivity_Raw
WHERE NULLIF(TRIM(country_code), '') IS NULL
   OR TRY_CAST(year_value AS INT) IS NULL
   OR TRY_CAST(productivity_value AS DECIMAL(28,16)) IS NULL
   OR TRY_CAST(productivity_value AS DECIMAL(28,16)) <= 0;

-- Check for duplicate country-year observations.
SELECT
    country_code,
    year_value,
    COUNT(*) AS row_count
FROM dbo.Productivity_Raw
GROUP BY country_code, year_value
HAVING COUNT(*) > 1;

-- Confirm the measure, units and scope.
SELECT DISTINCT
    measure_code,
    unit_code,
    price_base_code,
    industry_code,
    frequency_code,
    transformation_code,
    conversion_code,
    unit_multiplier_code,
    observation_status_code,
    year_value
FROM dbo.Productivity_Raw;


GO

CREATE OR ALTER VIEW dbo.vw_Productivity_Clean AS
SELECT
    TRIM(country_code) AS country_code,
    TRIM(country_name) AS country,
    CAST(TRIM(year_value) AS INT) AS [year],
    CAST(TRIM(productivity_value) AS DECIMAL(28,16))
        AS gdp_per_hour_worked,
    TRIM(measure_code) AS measure_code,
    TRIM(unit_code) AS unit_code,
    TRIM(price_base_code) AS price_base_code,
    TRIM(industry_code) AS industry_code,
    TRIM(observation_status_code) AS observation_status
FROM dbo.Productivity_Raw;
GO

SELECT
    country,
    [year],
    CAST(gdp_per_hour_worked AS DECIMAL(10,2))
        AS gdp_per_hour_worked_usd_ppp
FROM dbo.vw_Productivity_Clean
ORDER BY country;

-- Compare overall AI adoption with labour productivity, 2024.
SELECT
    a.country,
    a.[year],
    CAST(a.adoption_rate AS DECIMAL(6,2))
        AS ai_adoption_pct,
    CAST(p.gdp_per_hour_worked AS DECIMAL(10,2))
        AS gdp_per_hour_worked_usd_ppp
FROM dbo.vw_AI_Adoption_Clean AS a
INNER JOIN dbo.vw_Productivity_Clean AS p
    ON a.country_code = p.country_code
   AND a.[year] = p.[year]
WHERE a.[year] = 2024
  AND a.industry_code = '_T'
  AND p.industry_code = '_T'
  AND p.measure_code = 'GDPHRS'
  AND p.unit_code = 'USD_PPP_H'
  AND p.price_base_code = 'V'
ORDER BY a.adoption_rate DESC;