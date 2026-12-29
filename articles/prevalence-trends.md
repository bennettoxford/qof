# Calculate prevalence over time

This guide shows how to calculate the prevalence of conditions in
England for each reporting period. See
[`vignette("prevalence")`](https://bennettoxford.github.io/qof/articles/prevalence.md)
for a description of the dataset.

In this example, we examine four disease registers from 2015-16 onwards:

- `OB`: obesity, patients aged 18 and over
- `DEP`: depression, patients aged 18 and over
- `DM`: diabetes mellitus, patients aged 17 and over
- `CHD`: coronary heart disease, all patients

## Load the data

``` r

library(qof)
library(dplyr)
library(ggplot2)
library(scales)

df_prevalence <- get_prevalence(version = "0.2.0")
```

## Calculate the prevalence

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

## Create a figure

[Figure 1](#fig-registers-england) shows the prevalence for each
register and reporting period. Changes over time should be interpreted
with caution, as they can also reflect changes in recording or in the
register. The drop in obesity in 2020-21 is [likely to be due to fewer
face-to-face
consultations](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2020-21/frequently-asked-questions)
during the COVID-19 pandemic. This is because patients needed a body
mass index (BMI) of 30 or more recorded in the previous 12 months to be
on the register. The drop in depression in 2023-24 is due to a [change
to the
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
disease.](prevalence-trends_files/figure-html/fig-registers-england-1.png)

Figure 1: Recorded prevalence of obesity, depression, diabetes mellitus,
and coronary heart disease in England, 2015-16 to 2025-26.
