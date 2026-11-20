# AI Adoption Across Five European Countries

A SQL and Tableau portfolio project by Nina Khan.

[View the Tableau dashboard](https://public.tableau.com/views/AIAdoptionAcrossFiveEuropeanCountries/AIAdoptionOverview)

## Overview

How widely are businesses adopting artificial intelligence, and what do national figures hide about individual industries? This project explores OECD business AI adoption data for Denmark, Finland, France, Germany and Sweden across 2023–2025, with a focus on 2025 adoption and changes from 2024 to 2025.

My experience introducing an AI transcription tool at Apple prompted my interest in how adoption varies beyond an individual workplace. I included a retail comparison to connect the analysis to a sector I know through my work.

The completed analysis describes adoption patterns. It does not measure commercial returns or establish an effect on productivity.

## Questions

1. Which selected country had the highest overall AI adoption in 2025?
2. Where did overall adoption increase most between 2024 and 2025?
3. Which available industry had the highest adoption in each country?
4. How did retail adoption compare across countries and with their overall figures?

## Data and tools

| Item | Details |
|---|---|
| Source | OECD Data Explorer, ICT Access and Usage by Businesses |
| Measure | Businesses using AI (`G14_B`) |
| Unit | Percentage of enterprises (`PT_ENT`) |
| Business size | 10 or more employees (`S_GE10`) |
| Frequency | Annual (`A`) |
| Extract | 160 observations across five countries, 2023–2025 |
| Database | SQL Server in Docker, queried through VS Code |
| Visualisation | Tableau Public |

The source CSV has 34 columns. Each observation is identified in this extract by country, industry and year; the measure, unit, size class and frequency were checked for consistency. The extract contains an overall category alongside industry categories, so the 160 observations are not 160 businesses.

## Preparation and validation

I preserved the original CSV and imported it into `dbo.AI_Adoption_Raw`, initially storing fields as text. This allowed me to investigate the data before applying numeric conversions.

I used SQL to check:

- Consistency of the measure, unit, business size and frequency: one combination throughout.
- Missing or nonnumeric adoption values: none found.
- Repeated country–industry–year combinations: none found.
- Adoption values outside the 0–100 percentage range: none found.
- Missing country or industry codes and years that could not convert to integers: none found.
- Observation status flags: 138 normal observations and 22 time-series-break observations.
- Country, year and industry coverage: five absent combinations identified.

The absent combinations were Denmark real estate in 2025; Finland wholesale trade in 2023, 2024 and 2025; and Finland manufacturing in 2025. I left these absent rather than substituting zero.

I then created `dbo.vw_AI_Adoption_Clean` to trim surrounding spaces, convert years to integers and adoption values to decimals, and retain identifying fields and the primary observation status. All 160 rows were retained. The original metadata remains available in the raw table.

## Analysis approach

- Used the published overall category (`_T`) for national comparisons rather than taking an unweighted average of industry percentages.
- Used a self-join to match each country's overall observation in 2024 with its observation in 2025.
- Calculated changes from unrounded values, then rounded the displayed results to two decimal places.
- Used a correlated subquery with `MAX` to identify each country's highest-adoption available industry, retaining ties if present.
- Filtered retail using industry code `G47`, excluding motor vehicles and motorcycles.
- Exported query results to CSV and built a Tableau dashboard comparing overall versus retail adoption in 2025 and overall adoption in 2024 versus 2025.

## Findings

### 1. Denmark led overall adoption and the percentage-point increase

| Country | Overall adoption, 2024 | Overall adoption, 2025 | Increase, percentage points |
|---|---:|---:|---:|
| Denmark | 27.58% | 42.03% | 14.45 |
| Finland | 24.37% | 37.82% | 13.45 |
| Sweden | 25.09% | 35.04% | 9.95 |
| Germany | 19.75% | 25.97% | 6.22 |
| France | 9.91% | 18.16% | 8.25 |

Reported overall adoption increased in all five countries. Denmark had the highest 2025 rate and the largest percentage-point increase; Germany had the smallest increase. These are percentage-point changes, not relative percentage growth rates.

### 2. Information and communication led within every country

| Country | Information and communication adoption, 2025 |
|---|---:|
| Sweden | 87.87% |
| Finland | 79.79% |
| Denmark | 79.08% |
| Germany | 75.38% |
| France | 58.98% |

Information and communication had the highest adoption among the available industries in each country. Sweden led this sector despite Denmark leading overall, showing why national and industry comparisons answer different questions.

### 3. Retail adoption was below the overall figure in every country

| Country | Retail adoption, 2025 |
|---|---:|
| Denmark | 32.14% |
| Finland | 27.06% |
| Sweden | 23.59% |
| Germany | 23.42% |
| France | 9.93% |

Denmark also led retail adoption. Sweden and Germany had similar retail rates despite a wider difference in their overall rates. Overall includes retail, so this comparison is with the published national total, not exclusively with non-retail businesses.

## Interpretation

The findings support using country and industry benchmarks together when assessing AI adoption. A national headline alone can conceal substantial sector differences. For a retail business, sector comparisons provide more relevant context than an overall figure alone.

Lower adoption does not by itself establish an investment opportunity or a need to adopt AI. Decisions would also require evidence about use cases, costs, skills, implementation barriers and measurable business outcomes.

## Limitations

- The five selected countries are not representative of all Europe or the OECD; the UK is not included in this extract.
- Coverage is limited to enterprises with 10 or more employees and the activities represented in the source. Results should not be generalised to microbusinesses or every economic sector.
- Five country–industry–year combinations are absent. Their absence does not imply zero adoption, and its cause has not been established.
- Twenty-two observations carry a time-series-break flag, all in France and Sweden in 2023. These were retained. Source methodological notes need review before interpreting comparisons across a break.
- The displayed trend comparison uses 2024 and 2025. Consistent codes alone do not guarantee identical survey methods or definitions across countries and years.
- Industry rankings cover the available categories in the extract.
- Adoption rates do not measure how intensively AI is used, whether implementations succeed, or their financial or productivity impact.
- Results are descriptive. They do not establish causation or statistical significance; uncertainty estimates were not analysed.
- The cleaned view retains the primary status fields, while additional source metadata remains in the raw table. A further review of secondary flags and methodological metadata would strengthen the analysis.

## Skills demonstrated

CSV import; raw-data preservation; SQL data profiling; `TRIM`, `NULLIF`, `TRY_CAST` and `CAST`; `GROUP BY` and `HAVING`; missing-combination checks using `CROSS JOIN` and `NOT EXISTS`; views; self-joins; correlated subqueries; percentage-point calculations; and Tableau chart and dashboard construction.

## Reproducing the workflow

1. Obtain the original OECD extract with the documented scope and preserve it unchanged.
2. Create the raw table using the saved setup SQL and copy the CSV into the SQL Server container.
3. Run the import once against an empty raw table to avoid appending duplicate observations.
4. Run the validation queries, review exceptions and create the cleaned view.
5. Run the analysis and export queries.
6. Connect the exported CSVs to Tableau and reproduce the two dashboard comparisons.

The SQL scripts and original CSV should accompany this README in the portfolio repository; this README alone does not recreate the database. Container names and file paths in import commands must match the local environment.

## Further development

Review OECD methodological notes and secondary flags, then consider adding compatible productivity data. Any extension would require matching definitions, country and year coverage, and treating any association as exploratory rather than evidence of AI's causal impact.
