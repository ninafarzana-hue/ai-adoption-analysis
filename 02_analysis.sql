USE AI_Business_Impact;

SELECT *
FROM dbo.vw_AI_Adoption_Clean

SELECT
    country,
    CAST(adoption_rate AS DECIMAL(6,2)) AS adoption_rate_pct
FROM dbo.vw_AI_Adoption_Clean
WHERE [year] = 2025
  AND industry_code = '_T'
ORDER BY adoption_rate DESC;

-- Finding 1: Denmark had the highest overall AI adoption
-- among the five selected countries in 2025 (42.03%).
-- France had the lowest (18.16%).
-- The gap was 23.87 percentage points.
-- Coverage: enterprises with 10 or more employees.

-- Analysis 2: Compare overall AI adoption in 2024 and 2025

SELECT
    country,
    [year],
    CAST(adoption_rate AS DECIMAL(6,2)) AS adoption_rate_pct
FROM dbo.vw_AI_Adoption_Clean
WHERE industry_code = '_T'
  AND [year] IN (2024, 2025)
ORDER BY country, [year];

-- Calculate the change from 2024 to 2025

SELECT
    a.country,
    CAST(a.adoption_rate AS DECIMAL(6,2)) AS adoption_2024_pct,
    CAST(b.adoption_rate AS DECIMAL(6,2)) AS adoption_2025_pct,
    CAST(
        b.adoption_rate - a.adoption_rate
        AS DECIMAL(6,2)
    ) AS increase_percentage_points
FROM dbo.vw_AI_Adoption_Clean AS a
INNER JOIN dbo.vw_AI_Adoption_Clean AS b
    ON a.country_code = b.country_code
    AND a.industry_code = b.industry_code
WHERE a.[year] = 2024
  AND b.[year] = 2025
  AND a.industry_code = '_T'
ORDER BY increase_percentage_points DESC;

-- Finding 2: Reported overall AI adoption increased in all
-- five selected countries between 2024 and 2025.
-- Denmark recorded the largest increase: 14.45 percentage points.
-- Germany recorded the smallest increase: 6.22 percentage points.
-- These changes do not establish the causes or productivity impact.

-- Analysis 3: AI adoption by industry within each country, 2025

SELECT
    country,
    industry,
    CAST(adoption_rate AS DECIMAL(6,2)) AS adoption_rate_pct
FROM dbo.vw_AI_Adoption_Clean
WHERE [year] = 2025
  AND industry_code <> '_T'
ORDER BY country, adoption_rate DESC;

-- Find the highest-adoption industry in each country, 2025

SELECT
    a.country,
    a.industry,
    CAST(a.adoption_rate AS DECIMAL(6,2)) AS adoption_rate_pct
FROM dbo.vw_AI_Adoption_Clean AS a
WHERE a.[year] = 2025
  AND a.industry_code <> '_T'
  AND a.adoption_rate = (
      SELECT MAX(b.adoption_rate)
      FROM dbo.vw_AI_Adoption_Clean AS b
      WHERE b.country_code = a.country_code
        AND b.[year] = a.[year]
        AND b.industry_code <> '_T'
  )
ORDER BY a.country;

-- Finding 3: Information and communication had the highest
-- AI adoption among available industries in all five countries
-- in 2025. Sweden led this industry at 87.87%, although
-- Denmark had the highest overall adoption.
-- Rankings reflect the industries available in this extract.

-- Identify the retail industry code

SELECT DISTINCT
    industry_code,
    industry
FROM dbo.vw_AI_Adoption_Clean
WHERE industry LIKE '%Retail%';

-- Analysis 4: Retail AI adoption across countries, 2025

SELECT
    country,
    CAST(adoption_rate AS DECIMAL(6,2)) AS retail_adoption_pct
FROM dbo.vw_AI_Adoption_Clean
WHERE [year] = 2025
  AND industry_code = 'G47'
ORDER BY adoption_rate DESC;

-- Finding 4: Denmark had the highest retail AI adoption
-- among the five selected countries in 2025 (32.14%).
-- France had the lowest (9.93%).
-- Retail adoption was below the overall rate in every country.
-- Coverage: retail enterprises with 10 or more employees,
-- excluding motor vehicles and motorcycles.

-- Export data for an overall-versus-retail comparison chart

SELECT
    country,
    industry_code,
    industry,
    adoption_rate
FROM dbo.vw_AI_Adoption_Clean
WHERE [year] = 2025
  AND industry_code IN ('_T', 'G47')
ORDER BY country, industry_code;

-- Export overall adoption for the 2024–2025 comparison chart

SELECT
    country,
    [year],
    adoption_rate
FROM dbo.vw_AI_Adoption_Clean
WHERE industry_code = '_T'
  AND [year] IN (2024, 2025)
ORDER BY country, [year];