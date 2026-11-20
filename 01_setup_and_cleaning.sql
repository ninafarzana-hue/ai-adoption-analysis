USE AI_Business_Impact;

CREATE TABLE dbo.AI_Adoption_Raw (
    [structure]                  NVARCHAR(100),
    [structure_id]               NVARCHAR(500),
    [structure_name]             NVARCHAR(500),
    [action]                     NVARCHAR(100),
    [country_code]               NVARCHAR(100),
    [country_name]               NVARCHAR(500),
    [frequency_code]             NVARCHAR(100),
    [frequency_label]            NVARCHAR(100),
    [measure_code]               NVARCHAR(100),
    [measure_label]              NVARCHAR(500),
    [unit_code]                  NVARCHAR(100),
    [unit_label]                 NVARCHAR(500),
    [industry_code]              NVARCHAR(100),
    [industry_label]             NVARCHAR(1000),
    [size_class_code]            NVARCHAR(100),
    [size_class_label]           NVARCHAR(500),
    [year_value]                 NVARCHAR(100),
    [time_period_label]          NVARCHAR(100),
    [adoption_rate_value]        NVARCHAR(100),
    [observation_value_label]    NVARCHAR(100),
    [observation_status_code]    NVARCHAR(100),
    [observation_status_label]   NVARCHAR(500),
    [observation_status_2_code]  NVARCHAR(100),
    [observation_status_2_label] NVARCHAR(500),
    [observation_status_3_code]  NVARCHAR(100),
    [observation_status_3_label] NVARCHAR(500),
    [unit_multiplier_code]       NVARCHAR(100),
    [unit_multiplier_label]      NVARCHAR(100),
    [time_horizon_code]          NVARCHAR(100),
    [time_horizon_label]         NVARCHAR(500),
    [decimals_code]              NVARCHAR(100),
    [decimals_label]             NVARCHAR(100),
    [breakdown_code]             NVARCHAR(100),
    [breakdown_label]            NVARCHAR(500)
);

USE AI_Business_Impact;

BULK INSERT dbo.AI_Adoption_Raw
FROM '/var/opt/mssql/data/ai_adoption_raw.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2
);

SELECT COUNT(*) AS total_rows
FROM dbo.AI_Adoption_Raw;

SELECT TOP (5)
    country_name,
    industry_label,
    year_value,
    adoption_rate_value
FROM dbo.AI_Adoption_Raw;

SELECT DISTINCT
    measure_code,
    unit_code,
    size_class_code,
    frequency_code
FROM dbo.AI_Adoption_Raw;

SELECT
    country_name,
    industry_label,
    year_value,
    adoption_rate_value
FROM dbo.AI_Adoption_Raw
WHERE TRY_CAST(
    NULLIF(TRIM(adoption_rate_value), '')
    AS DECIMAL(18,8)
) IS NULL;

SELECT
    country_code,
    industry_code,
    year_value,
    COUNT(*) AS row_count
FROM dbo.AI_Adoption_Raw
GROUP BY
    country_code,
    industry_code,
    year_value
HAVING COUNT(*) > 1;

SELECT
    country_name,
    industry_label,
    year_value,
    adoption_rate_value
FROM dbo.AI_Adoption_Raw
WHERE TRY_CAST(adoption_rate_value AS DECIMAL(18,8)) < 0
   OR TRY_CAST(adoption_rate_value AS DECIMAL(18,8)) > 100;

   SELECT
    observation_status_code,
    observation_status_label,
    COUNT(*) AS number_of_rows
FROM dbo.AI_Adoption_Raw
GROUP BY
    observation_status_code,
    observation_status_label;

    SELECT
    country_name,
    year_value,
    COUNT(*) AS flagged_rows
FROM dbo.AI_Adoption_Raw
WHERE observation_status_code = 'B'
GROUP BY
    country_name,
    year_value
ORDER BY
    country_name,
    year_value;

    SELECT
    country_name,
    year_value,
    COUNT(*) AS observations
FROM dbo.AI_Adoption_Raw
GROUP BY
    country_name,
    year_value
ORDER BY
    country_name,
    year_value;

    SELECT
    c.country_name,
    y.year_value,
    i.industry_code,
    i.industry_label
FROM (
    SELECT DISTINCT country_name
    FROM dbo.AI_Adoption_Raw
) AS c
CROSS JOIN (
    SELECT DISTINCT year_value
    FROM dbo.AI_Adoption_Raw
) AS y
CROSS JOIN (
    SELECT DISTINCT industry_code, industry_label
    FROM dbo.AI_Adoption_Raw
) AS i
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.AI_Adoption_Raw AS r
    WHERE r.country_name = c.country_name
      AND r.year_value = y.year_value
      AND r.industry_code = i.industry_code
)
ORDER BY
    c.country_name,
    y.year_value,
    i.industry_code;

    SELECT
    country_code,
    industry_code,
    year_value
FROM dbo.AI_Adoption_Raw
WHERE NULLIF(TRIM(country_code), '') IS NULL
   OR NULLIF(TRIM(industry_code), '') IS NULL
   OR TRY_CAST(
       NULLIF(TRIM(year_value), '') AS INT
   ) IS NULL;

   USE AI_Business_Impact;
GO

CREATE OR ALTER VIEW dbo.vw_AI_Adoption_Clean AS
SELECT
    TRIM(country_code) AS country_code,
    TRIM(country_name) AS country,
    TRIM(industry_code) AS industry_code,
    TRIM(industry_label) AS industry,
    CAST(TRIM(year_value) AS INT) AS [year],
    CAST(TRIM(adoption_rate_value) AS DECIMAL(18,8))
        AS adoption_rate,
    TRIM(measure_code) AS measure_code,
    TRIM(unit_code) AS unit_code,
    TRIM(size_class_code) AS size_class_code,
    TRIM(frequency_code) AS frequency_code,
    TRIM(observation_status_code) AS observation_status,
    TRIM(observation_status_label) AS observation_status_label
FROM dbo.AI_Adoption_Raw;
GO

SELECT COUNT(*) AS total_rows
FROM dbo.vw_AI_Adoption_Clean;

SELECT TOP (10) *
FROM dbo.vw_AI_Adoption_Clean
ORDER BY country, [year], industry;