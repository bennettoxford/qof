# Achievement

## Dataset description

The achievement data includes the numerator, denominator, and points for
each Quality and Outcomes Framework (QOF) indicator and GP practice.

| Column | Description |
|:---|:---|
| `reporting_period` | NHS financial year (e.g., `2024-25`) |
| `start_date` | Start date of the reporting period |
| `end_date` | End date of the reporting period |
| `practice_code` | GP practice code |
| `indicator_code` | QOF indicator code (e.g., `DM012`) |
| `measure` | Type of measure (e.g., `numerator`, `denominator`, `achieved_points`). The available measures change between reporting periods, for example `pcas` (personalised care adjustments) replaced `exceptions` from 2019-20. The `denominator` does not include patients counted in `pcas` |
| `value` | Count or points for each measure |

Table 1: Columns in the achievement dataset.

The full dataset has over 21 million rows and needs around 1 GB of
memory.

``` r

library(qof)

df_achievement <- get_achievement(version = "0.1.0")

df_achievement
#> # A tibble: 21,799,630 × 7
#>    reporting_period start_date end_date   practice_code indicator_code measure  
#>    <chr>            <date>     <date>     <chr>         <chr>          <chr>    
#>  1 2025-26          2025-04-01 2026-03-31 D81001        AF001          register 
#>  2 2025-26          2025-04-01 2026-03-31 D81001        AF006          numerator
#>  3 2025-26          2025-04-01 2026-03-31 D81001        AF006          denomina…
#>  4 2025-26          2025-04-01 2026-03-31 D81001        AF006          pcas     
#>  5 2025-26          2025-04-01 2026-03-31 D81001        AF006          achieved…
#>  6 2025-26          2025-04-01 2026-03-31 D81001        AF008          numerator
#>  7 2025-26          2025-04-01 2026-03-31 D81001        AF008          denomina…
#>  8 2025-26          2025-04-01 2026-03-31 D81001        AF008          pcas     
#>  9 2025-26          2025-04-01 2026-03-31 D81001        AF008          achieved…
#> 10 2025-26          2025-04-01 2026-03-31 D81001        AST005         register 
#> # ℹ 21,799,620 more rows
#> # ℹ 1 more variable: value <dbl>
```

See
[`vignette("achievement-trends")`](https://bennettoxford.github.io/qof/articles/achievement-trends.md)
for a worked example.

## Notes

- [Personalised care adjustments
  (PCAs)](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/technical-annex#qof-pca-data)
  remove patients from the denominator, for example if an intervention
  is clinically unsuitable or the patient chose not to receive it.
- [Payment
  protection](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/data-quality-annex)
  was applied in 2020-21, 2021-22, 2023-24, and 2024-25. This means that
  achievement for some indicators may not reflect activity in these
  reporting periods. For more information, see [Comparing QOF data over
  time](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/technical-annex#comparing-qof-data-over-time)
  in the technical annex.

## Resources

- [QOF
  publications](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data)
  with the reports and raw data for each reporting period
- [Technical annex
  2025-26](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/technical-annex)
  with definitions of the registers, list sizes, and measures
- [Data quality annex
  2025-26](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/data-quality-annex)
  with changes to the indicators in each reporting period
- [Business
  rules](https://digital.nhs.uk/data-and-information/data-collections-and-data-sets/data-collections/quality-and-outcomes-framework-qof/business-rules)
  with the rules behind each register and indicator
- [QOF guidance
  2025/26](https://www.england.nhs.uk/wp-content/uploads/2025/03/quality-outcomes-framework-guidance-for-2025-26.pdf)
  with the rationale for each indicator
