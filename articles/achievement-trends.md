# Calculate achievement over time

This guide shows how to calculate the percentage of patients who meet an
indicator in England for each reporting period. See
[`vignette("achievement")`](https://bennettoxford.github.io/qof/articles/achievement.md)
for a description of the dataset.

In this example, we examine physical health checks for patients with
severe mental illness, including schizophrenia, bipolar affective
disorder, and other psychoses. We select four indicators that show the
percentage of patients with a record of each check in the preceding 12
months:

- `MH003`: blood pressure
- `MH006`: body mass index (BMI)
- `MH007`: alcohol consumption
- `MH012`: blood glucose or glycated haemoglobin (HbA1c)

## Load the data

``` r

library(qof)
library(dplyr)
library(tidyr)
library(ggplot2)
library(scales)

df_achievement <- get_achievement(version = "0.1.0")
```

## Calculate the percentage

There is one row for each measure. We select these indicators, sum the
values across all practices, and calculate the percentage for each
reporting period:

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

df_mh_checks
#> # A tibble: 20 × 8
#>    end_date   indicator_code numerator denominator  pcas achieved_points  rate
#>    <date>     <chr>              <dbl>       <dbl> <dbl>           <dbl> <dbl>
#>  1 2022-03-31 MH003             352514      461466 42122          24214. 0.764
#>  2 2022-03-31 MH006             340535      460329 43174          24214. 0.740
#>  3 2022-03-31 MH007             318341      455489 48013              0  0.699
#>  4 2022-03-31 MH012             260794      386095 47514              0  0.675
#>  5 2023-03-31 MH003             416389      453306 73785          23987. 0.919
#>  6 2023-03-31 MH006             406290      447932 79168          23607. 0.907
#>  7 2023-03-31 MH007             402891      443923 83186          23532. 0.908
#>  8 2023-03-31 MH012             316519      362568 89398          44914. 0.873
#>  9 2024-03-31 MH003             420028      438456 67055          18399. 0.958
#> 10 2024-03-31 MH006             416753      436530 68982          18319  0.955
#> 11 2024-03-31 MH007             417290      436684 68827          18265. 0.956
#> 12 2024-03-31 MH012             323305      347306 82613          41734. 0.931
#> 13 2025-03-31 MH003             445309      463225 70652          18280. 0.961
#> 14 2025-03-31 MH006             438567      458719 75146          18187. 0.956
#> 15 2025-03-31 MH007             436842      456989 76856          18121. 0.956
#> 16 2025-03-31 MH012             338411      362527 90182          41564. 0.933
#> 17 2026-03-31 MH003             452854      471580 74220          18236. 0.960
#> 18 2026-03-31 MH006             444459      466124 79676          18144. 0.954
#> 19 2026-03-31 MH007             441097      461973 83827          18121. 0.955
#> 20 2026-03-31 MH012             342443      366633 93870          41671. 0.934
#> # ℹ 1 more variable: indicator_name <fct>
```

## Create the figures

[Figure 1](#fig-mh-checks-percentage) shows the percentage of patients
with a record of each check. Read the [notes on the achievement
data](https://bennettoxford.github.io/qof/articles/achievement.html#notes)
before you compare reporting periods.

Show figure code

``` r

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
check.](achievement-trends_files/figure-html/fig-mh-checks-percentage-1.png)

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
check.](achievement-trends_files/figure-html/fig-mh-checks-counts-1.png)

Figure 2: Number of patients in the numerator, in the denominator, and
with a personalised care adjustment (PCA) for each physical health check
in England, 2021-22 to 2025-26.
