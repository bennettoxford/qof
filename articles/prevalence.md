# Prevalence

## Dataset description

The prevalence data has the number of patients on each Quality and
Outcomes Framework (QOF) disease register.

| Column | Description |
|:---|:---|
| `reporting_period` | NHS financial year (e.g., `2024-25`) |
| `start_date` | Start date of the reporting period |
| `end_date` | End date of the reporting period |
| `practice_code` | GP practice code |
| `group_code` | Code of the condition (e.g., `DM` for diabetes mellitus) |
| `group_name` | Name of the condition, available from data version 0.2.0 |
| `register_name` | Name of the disease register, available from data version 0.2.0 and only for 2013-14 and 2025-26 |
| `register` | Number of patients on the disease register, missing for some practices between 2014-15 and 2018-19 |
| `practice_list_size` | Number of patients registered at the GP practice, for some registers only in the relevant age group (see [Table 2](#tbl-age-groups)) |
| `patient_list_type` | Patients included in `practice_list_size` (e.g., `TOTAL` for all patients), missing for 2014-15 |

Table 1: Columns in the prevalence dataset.

``` r

library(qof)

df_prevalence <- get_prevalence(version = "0.2.0")

df_prevalence
#> # A tibble: 1,907,791 × 10
#>    reporting_period start_date end_date   practice_code group_code group_name   
#>    <chr>            <date>     <date>     <chr>         <chr>      <chr>        
#>  1 2025-26          2025-04-01 2026-03-31 A81001        AF         Atrial fibri…
#>  2 2025-26          2025-04-01 2026-03-31 A81001        AST        Asthma       
#>  3 2025-26          2025-04-01 2026-03-31 A81001        CAN        Cancer       
#>  4 2025-26          2025-04-01 2026-03-31 A81001        CHD        Secondary pr…
#>  5 2025-26          2025-04-01 2026-03-31 A81001        CKD        Chronic kidn…
#>  6 2025-26          2025-04-01 2026-03-31 A81001        COPD       Chronic obst…
#>  7 2025-26          2025-04-01 2026-03-31 A81001        DEM        Dementia     
#>  8 2025-26          2025-04-01 2026-03-31 A81001        DEP        Depression   
#>  9 2025-26          2025-04-01 2026-03-31 A81001        DM         Diabetes mel…
#> 10 2025-26          2025-04-01 2026-03-31 A81001        EP         Epilepsy     
#> # ℹ 1,907,781 more rows
#> # ℹ 4 more variables: register_name <chr>, register <dbl>,
#> #   practice_list_size <dbl>, patient_list_type <chr>
```

## Age groups

Some registers only include patients in a [specific age
group](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/technical-annex#qof-prevalence-data).
For these registers, `practice_list_size` is the number of patients in
the same age group. [Table 2](#tbl-age-groups) shows the labels used in
`patient_list_type`, which changed in 2025-26. All other registers use
the label `TOTAL`.

| Age group | Registers | Label to 2024-25 | Label in 2025-26 |
|:---|:---|:---|:---|
| 6 and over | `AST` (from 2020-21) | `06OV` | `6_999_X` |
| 16 and over | `RA` | `16OV` | `16_999_X` |
| 17 and over | `DM` | `17OV` | `17_999_X` |
| 18 and over | `CKD`, `DEP`, `EP`, `NDH`, `OB` | `18OV` | `18_999_X` |
| 50 and over | `OST` | `50OV` | `50_999_X` |
| 30 to 74 | `CVDPP` (to 2019-20) | `30_74` |  |

Table 2: Age groups in the prevalence dataset from 2015-16.

In 2013-14, `practice_list_size` includes all patients for every
register. In 2014-15, the labels are missing.

See
[`vignette("prevalence-trends")`](https://bennettoxford.github.io/qof/articles/prevalence-trends.md)
and
[`vignette("prevalence-by-region")`](https://bennettoxford.github.io/qof/articles/prevalence-by-region.md)
for worked examples.

## Notes

- Heart failure (`HF`) has two [disease
  registers](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/technical-annex#registers)
  in 2013-14 and 2025-26, one for all heart failure and one for heart
  failure due to left ventricular systolic dysfunction (LVSD). Use
  `register_name` to select one of them.
- Depression (`DEP`) only includes [new
  diagnoses](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/data-quality-annex)
  in 2023-24. From 2024-25, it includes all patients on the depression
  register again. The number of new diagnoses in 2023-24 and 2024-25 is
  in the achievement data (`DEP004`, `newly_diagnosed`), see
  [`vignette("achievement")`](https://bennettoxford.github.io/qof/articles/achievement.md).
- The definitions of some registers change over time. For example, the
  obesity (`OB`) register uses a [lower body mass index (BMI)
  threshold](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/frequently-asked-questions)
  for patients from some ethnic backgrounds from 2023-24.
- Until 2014-15, [list
  sizes](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/technical-annex#practice-list-sizes)
  are from 1 January of the reporting year. From 2015-16 onwards, they
  are from 1 April after the end of the reporting year.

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
