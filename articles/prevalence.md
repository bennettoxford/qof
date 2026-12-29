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
library(dplyr)
library(ggplot2)
library(scales)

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

## Example: disease registers in England

In this example, we look at four disease registers in England from
2015-16:

- `OB`: obesity, patients aged 18 and over
- `DEP`: depression, patients aged 18 and over
- `DM`: diabetes mellitus, patients aged 17 and over
- `CHD`: coronary heart disease, all patients

We sum the registers and list sizes across all practices and calculate
the prevalence for each reporting period:

``` r

df_registers <- df_prevalence |>
  filter(
    group_code %in% c("OB", "DEP", "DM", "CHD"),
    reporting_period >= "2015-16",
    !is.na(register),
    !is.na(practice_list_size)
  ) |>
  summarise(
    register = sum(register),
    list_size = sum(practice_list_size),
    .by = c(reporting_period, end_date, group_code)
  ) |>
  mutate(
    prevalence = register / list_size,
    group_name = factor(
      group_code,
      levels = c("OB", "DEP", "DM", "CHD"),
      labels = c(
        "Obesity (OB)",
        "Depression (DEP)",
        "Diabetes mellitus (DM)",
        "Coronary heart disease (CHD)"
      )
    )
  ) |>
  arrange(end_date, group_name)

df_registers
#> # A tibble: 44 × 7
#>    reporting_period end_date   group_code register list_size prevalence
#>    <chr>            <date>     <chr>         <dbl>     <dbl>      <dbl>
#>  1 2015-16          2016-03-31 OB          4317919  45682082     0.0945
#>  2 2015-16          2016-03-31 DEP         3775531  45682082     0.0826
#>  3 2015-16          2016-03-31 DM          3033529  46331609     0.0655
#>  4 2015-16          2016-03-31 CHD         1839330  57544648     0.0320
#>  5 2016-17          2017-03-31 OB          4449136  45958877     0.0968
#>  6 2016-17          2017-03-31 DEP         4187797  45957400     0.0911
#>  7 2016-17          2017-03-31 DM          3116399  46596531     0.0669
#>  8 2016-17          2017-03-31 CHD         1829777  57855287     0.0316
#>  9 2017-18          2018-03-31 OB          4530447  46403786     0.0976
#> 10 2017-18          2018-03-31 DEP         4589213  46403786     0.0989
#> # ℹ 34 more rows
#> # ℹ 1 more variable: group_name <fct>
```

[Figure 1](#fig-registers-england) shows the prevalence for each
register and reporting period. Changes over time need to be interpreted
carefully. The drop in obesity in 2020-21 is [likely to be due to fewer
face-to-face
consultations](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2020-21/frequently-asked-questions)
during the COVID-19 pandemic, because patients needed a body mass index
(BMI) of 30 or more recorded in the previous 12 months to be on the
register. The drop in depression in 2023-24 is due to a [change to the
register](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/data-quality-annex),
which only included new diagnoses in that year.

Show figure code

``` r

df_registers |>
  ggplot(
    aes(
      x = end_date,
      y = prevalence,
      colour = group_name,
      shape = group_name
    )
  ) +
  geom_line(alpha = 0.3) +
  geom_point() +
  scale_x_date(
    breaks = unique(df_registers$end_date),
    labels = label_date("%b\n%Y")
  ) +
  scale_y_continuous(labels = label_percent(), limits = c(0, NA)) +
  scale_colour_brewer(palette = "Dark2") +
  labs(
    x = "End date of annual reporting period",
    y = "Recorded prevalence",
    colour = NULL,
    shape = NULL
  ) +
  theme(legend.position = "bottom")
```

![Line chart of recorded prevalence in England from 2015-16 to 2025-26,
with one line each for obesity, depression, diabetes mellitus, and
coronary heart
disease.](prevalence_files/figure-html/fig-registers-england-1.png)

Figure 1: Recorded prevalence of obesity, depression, diabetes mellitus,
and coronary heart disease in England, 2015-16 to 2025-26.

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
  in the [achievement
  data](https://bennettoxford.github.io/qof/articles/achievement.md)
  (`DEP004`, `newly_diagnosed`).
- The definitions of the registers may change over time. For example,
  the obesity (`OB`) register uses a [lower BMI
  threshold](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/frequently-asked-questions)
  for patients from some ethnic backgrounds from 2023-24.
- [List
  sizes](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/technical-annex#practice-list-sizes)
  are from 1 January of the reporting year before 2015-16, and from 1
  April after the end of the reporting year from 2015-16.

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
