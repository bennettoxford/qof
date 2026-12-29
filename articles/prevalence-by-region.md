# Calculate prevalence by region

This guide shows how to join the geography data to the prevalence data
and calculate the prevalence in each NHS region. See
[`vignette("geography")`](https://bennettoxford.github.io/qof/articles/geography.md)
and
[`vignette("prevalence")`](https://bennettoxford.github.io/qof/articles/prevalence.md)
for a description of each dataset.

In this example, we examine three cardiovascular conditions:

- `CHD`: coronary heart disease
- `STIA`: stroke and transient ischaemic attack (TIA)
- `AF`: atrial fibrillation

## Load the data

``` r

library(qof)
library(dplyr)
library(purrr)
library(ggplot2)
library(patchwork)
library(scales)

df_geography <- get_geography(version = "0.1.0")
df_prevalence <- get_prevalence(version = "0.2.0")
```

## Join and summarise by region

Region names are [written differently across reporting
periods](https://bennettoxford.github.io/qof/articles/geography.html#region-names),
so use `region_ods_code` to group practices. Here we use the region
names from 2024-25 for all reporting periods:

``` r

df_region_names <- df_geography |>
  filter(reporting_period == "2024-25") |>
  distinct(region_ods_code, region_name)

df_cvd_region <- df_prevalence |>
  filter(
    group_code %in% c("CHD", "STIA", "AF"),
    reporting_period >= "2018-19",
    !is.na(register)
  ) |>
  left_join(
    df_geography |> select(reporting_period, practice_code, region_ods_code),
    by = c("reporting_period", "practice_code")
  ) |>
  summarise(
    prevalence = sum(register) / sum(practice_list_size),
    .by = c(end_date, region_ods_code, group_code)
  ) |>
  left_join(df_region_names, by = "region_ods_code")

df_cvd_region
#> # A tibble: 168 × 5
#>    end_date   region_ods_code group_code prevalence region_name             
#>    <date>     <chr>           <chr>           <dbl> <chr>                   
#>  1 2026-03-31 Y63             AF             0.0255 North East and Yorkshire
#>  2 2026-03-31 Y63             CHD            0.0353 North East and Yorkshire
#>  3 2026-03-31 Y63             STIA           0.0232 North East and Yorkshire
#>  4 2026-03-31 Y62             AF             0.0244 North West              
#>  5 2026-03-31 Y62             CHD            0.0339 North West              
#>  6 2026-03-31 Y62             STIA           0.0208 North West              
#>  7 2026-03-31 Y60             AF             0.0242 Midlands                
#>  8 2026-03-31 Y60             CHD            0.0313 Midlands                
#>  9 2026-03-31 Y60             STIA           0.0201 Midlands                
#> 10 2026-03-31 Y61             AF             0.0245 East of England         
#> # ℹ 158 more rows
```

## Create a figure

[Figure 1](#fig-cvd-region) shows the prevalence in each region,
arranged like a map of England.

Show figure code

``` r

region_order <- c(
  "North West",
  "North East and Yorkshire",
  "Midlands",
  "East of England",
  "South West",
  "South East",
  "London"
)

region_layout <- "
AB#
CD#
EFG
"

df_cvd_region_plot <- df_cvd_region |>
  mutate(
    condition = factor(
      group_code,
      levels = c("CHD", "STIA", "AF"),
      labels = c(
        "Coronary heart disease (CHD)",
        "Stroke and TIA (STIA)",
        "Atrial fibrillation (AF)"
      )
    )
  )

region_order |>
  map(\(region) {
    df_cvd_region_plot |>
      filter(region_name == region) |>
      ggplot(
        aes(x = end_date, y = prevalence, colour = condition, shape = condition)
      ) +
      geom_line(alpha = 0.3) +
      geom_point() +
      scale_x_date(
        breaks = as.Date(c("2019-03-31", "2021-03-31", "2023-03-31", "2025-03-31")),
        labels = label_date("%b\n%Y")
      ) +
      scale_y_continuous(
        labels = label_percent(),
        limits = c(0, max(df_cvd_region$prevalence) + .005)
      ) +
      scale_colour_brewer(palette = "Dark2") +
      labs(
        title = region,
        x = "End date of annual reporting period",
        y = "Recorded prevalence",
        colour = NULL,
        shape = NULL
      )
  }) |>
  wrap_plots(
    design = region_layout,
    guides = "collect",
    axis_titles = "collect"
  ) &
  theme(
    legend.position = "bottom",
    plot.title = element_text(size = 10, face = "bold")
  )
```

![Line charts of recorded prevalence from 2018-19 to 2025-26, with one
plot for each NHS region arranged like a map of England and one line for
each
condition.](prevalence-by-region_files/figure-html/fig-cvd-region-1.png)

Figure 1: Recorded prevalence of coronary heart disease, stroke and
transient ischaemic attack, and atrial fibrillation by NHS region,
2018-19 to 2025-26.
