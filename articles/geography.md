# Geography

## Dataset description

The geography data links each GP practice code in the Quality and
Outcomes Framework (QOF) to its NHS region. The prevalence and
achievement data are at GP practice level and do not include regions.
Join the geography data by `reporting_period` and `practice_code` to
summarise the data by region.

| Column             | Description                                            |
|:-------------------|:-------------------------------------------------------|
| `reporting_period` | NHS financial year (e.g., `2024-25`)                   |
| `start_date`       | Start date of the reporting period                     |
| `end_date`         | End date of the reporting period                       |
| `practice_code`    | GP practice code                                       |
| `practice_name`    | GP practice name                                       |
| `region_ods_code`  | Organisation Data Service (ODS) code of the NHS region |
| `region_name`      | Name of the NHS region                                 |

Table 1: Columns in the geography dataset.

``` r

library(qof)
library(dplyr)
library(purrr)
library(ggplot2)
library(patchwork)
library(scales)

df_geography <- get_geography(version = "0.1.0")

df_geography
#> # A tibble: 89,423 × 7
#>    reporting_period start_date end_date   practice_code practice_name           
#>    <chr>            <date>     <date>     <chr>         <chr>                   
#>  1 2025-26          2025-04-01 2026-03-31 A81005        SPRINGWOOD SURGERY      
#>  2 2025-26          2025-04-01 2026-03-31 A81009        VILLAGE MEDICAL CENTRE  
#>  3 2025-26          2025-04-01 2026-03-31 A81012        WESTBOURNE MEDICAL CENT…
#>  4 2025-26          2025-04-01 2026-03-31 A81013        BROTTON SURGERY         
#>  5 2025-26          2025-04-01 2026-03-31 A81017        WOODBRIDGE PRACTICE     
#>  6 2025-26          2025-04-01 2026-03-31 A81020        MARTONSIDE MEDICAL CENT…
#>  7 2025-26          2025-04-01 2026-03-31 A81021        NORMANBY MEDICAL CENTRE 
#>  8 2025-26          2025-04-01 2026-03-31 A81023        THE ENDEAVOUR PRACTICE  
#>  9 2025-26          2025-04-01 2026-03-31 A81036        NORTON MEDICAL CENTRE   
#> 10 2025-26          2025-04-01 2026-03-31 A81037        THE ERIMUS PRACTICE     
#> # ℹ 89,413 more rows
#> # ℹ 2 more variables: region_ods_code <chr>, region_name <chr>
```

## Example: cardiovascular disease by NHS region

This example shows the prevalence of three conditions by NHS region:

- `CHD`: coronary heart disease
- `STIA`: stroke and transient ischaemic attack (TIA)
- `AF`: atrial fibrillation

Region names are written differently across reporting periods, so use
`region_ods_code` to group practices:

``` r

df_geography |>
  filter(region_ods_code == "Y62") |>
  distinct(reporting_period, region_name)
#> # A tibble: 8 × 2
#>   reporting_period region_name                    
#>   <chr>            <chr>                          
#> 1 2025-26          NORTH WEST COMMISSIONING REGION
#> 2 2024-25          North West                     
#> 3 2023-24          North West                     
#> 4 2022-23          North West                     
#> 5 2021-22          North West                     
#> 6 2020-21          North West                     
#> 7 2019-20          North West                     
#> 8 2018-19          North West
```

Here we use the region names from 2024-25 for all reporting periods:

``` r

df_prevalence <- get_prevalence(version = "0.2.0")
#> Downloading "prevalence" (v0.2.0)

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
each condition.](geography_files/figure-html/fig-cvd-region-1.png)

Figure 1: Recorded prevalence of coronary heart disease, stroke and
transient ischaemic attack, and atrial fibrillation by NHS region,
2018-19 to 2025-26.

## Notes

- The seven regions used in 2025-26 are available from 2018-19. Earlier
  reporting periods also have larger regions, for example `Y54` for the
  North of England.
- NHS England maps GP practices to regions using [reference
  data](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/technical-annex#gp-practice-mappings)
  from 1 April in the year of publication.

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
