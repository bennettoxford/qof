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
library(dplyr)
library(tidyr)
library(ggplot2)
library(scales)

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

## Example: physical health checks for severe mental illness

These four indicators are the percentage of patients with severe mental
illness (SMI), including schizophrenia, bipolar affective disorder, and
other psychoses, who have a record of each check in the preceding 12
months:

- `MH003`: blood pressure
- `MH006`: body mass index (BMI)
- `MH007`: alcohol consumption
- `MH012`: blood glucose or glycated haemoglobin (HbA1c)

There is one row for each measure. We select these indicators, sum the
values across all practices, and calculate the percentage for each
reporting period:

[Figure 1](#fig-mh-checks-percentage) shows the percentage of patients
with a record of each check.

Show figure code

``` r

df_mh_checks <- df_achievement |>
  filter(
    indicator_code %in% c("MH003", "MH006", "MH007", "MH012"),
    reporting_period >= "2021-22"
  ) |>
  summarise(
    value = sum(value),
    .by = c(end_date, indicator_code, measure)
  ) |>
  pivot_wider(names_from = measure, values_from = value) |>
  mutate(
    rate = numerator / denominator,
    indicator_name = factor(
      indicator_code,
      levels = c("MH003", "MH006", "MH007", "MH012"),
      labels = c(
        "Blood pressure (MH003)",
        "BMI (MH006)",
        "Alcohol consumption (MH007)",
        "Blood glucose or HbA1c (MH012)"
      )
    )
  ) |>
  arrange(end_date, indicator_code)

df_mh_checks |>
  ggplot(
    aes(
      x = end_date,
      y = rate,
      colour = indicator_name,
      shape = indicator_name
    )
  ) +
  geom_line(alpha = 0.3) +
  geom_point() +
  scale_x_date(
    breaks = unique(df_mh_checks$end_date),
    labels = label_date("%b\n%Y")
  ) +
  scale_y_continuous(labels = label_percent()) +
  scale_colour_brewer(palette = "Dark2") +
  labs(
    x = "End date of annual reporting period",
    y = "Patients with a recorded check",
    colour = NULL,
    shape = NULL
  ) +
  theme(legend.position = "bottom")
```

![Line chart of the percentage of patients with a recorded check in
England from 2021-22 to 2025-26, with one line for each
check.](achievement_files/figure-html/fig-mh-checks-percentage-1.png)

Figure 1: Percentage of patients with schizophrenia, bipolar affective
disorder, and other psychoses who have a record of each physical health
check in the preceding 12 months in England, 2021-22 to 2025-26.

[Figure 2](#fig-mh-checks-counts) shows the numerator, denominator, and
personalised care adjustments (PCAs) for each check.

Show figure code

``` r

df_mh_checks |>
  pivot_longer(
    c(numerator, denominator, pcas),
    names_to = "measure",
    values_to = "value"
  ) |>
  mutate(
    measure = factor(
      measure,
      levels = c("numerator", "denominator", "pcas"),
      labels = c("Numerator", "Denominator", "PCAs")
    )
  ) |>
  ggplot(
    aes(
      x = end_date,
      y = value,
      colour = indicator_name,
      shape = indicator_name
    )
  ) +
  geom_line(alpha = 0.3) +
  geom_point() +
  facet_wrap(vars(measure)) +
  scale_x_date(
    breaks = unique(df_mh_checks$end_date),
    labels = label_date("%b\n%Y")
  ) +
  scale_y_continuous(labels = label_comma(), limits = c(0, NA)) +
  scale_colour_brewer(palette = "Dark2") +
  labs(
    x = "End date of annual reporting period",
    y = "Number of patients",
    colour = NULL,
    shape = NULL
  ) +
  theme(legend.position = "bottom", panel.spacing.x = unit(1.5, "lines"))
```

![Line charts of the numerator, denominator, and personalised care
adjustments in England from 2021-22 to 2025-26, with one panel for each
measure and one line for each
check.](achievement_files/figure-html/fig-mh-checks-counts-1.png)

Figure 2: Number of patients in the numerator, in the denominator, and
with a personalised care adjustment (PCA) for each physical health check
in England, 2021-22 to 2025-26.

## Notes

- [PCAs](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/technical-annex#qof-pca-data)
  are applied to patients who would normally be in the denominator, for
  example if an intervention is clinically unsuitable or the patient
  chose not to receive it.
- When comparing data over time, achievement for some indicators may not
  be indicative of activity in 2020-21, 2021-22, 2023-24, and 2024-25,
  because [payment
  protection](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/data-quality-annex)
  was applied. For more information, see [Comparing QOF data over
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
