# Get started

This guide shows how to get the Quality and Outcomes Framework (QOF)
data in R and Python. QOF is a [voluntary
scheme](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/technical-annex)
for GP practices in England. There are three datasets, `prevalence`,
`achievement`, and `geography`.

## R

Install the package from GitHub:

``` r

# install.packages("pak")
pak::pak("bennettoxford/qof")
```

Each dataset has its own `get_*()` function:

``` r

library(qof)

get_prevalence()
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

Files are stored locally after the first download, so you do not need to
download them again.

Each dataset has its own data version, which is separate from the
version of the R package. By default you get the latest data version
that is available in your installed package version. To get newer data,
update the package. To make sure that your analysis always uses the same
data, set the data version:

``` r

qof_versions("prevalence")
#> [1] "0.2.0" "0.1.0"

df_prevalence <- get_prevalence(version = "0.2.0")
```

To remove all stored files, use
[`qof_cache_clear()`](https://bennettoxford.github.io/qof/reference/qof_cache_clear.md).

### Calculate prevalence in England

The data has one row for each GP practice, reporting period, and disease
register. To get the prevalence of diabetes mellitus (`DM`) in England,
sum the register and list size across all practices:

``` r

library(dplyr)

df_prevalence |>
  filter(
    group_code == "DM",
    reporting_period >= "2021-22"
  ) |>
  summarise(
    prevalence = sum(register) / sum(practice_list_size),
    .by = reporting_period
  ) |>
  arrange(reporting_period)
#> # A tibble: 5 × 2
#>   reporting_period prevalence
#>   <chr>                 <dbl>
#> 1 2021-22              0.0726
#> 2 2022-23              0.0745
#> 3 2023-24              0.0766
#> 4 2024-25              0.0789
#> 5 2025-26              0.0813
```

## Python

The data is published as Parquet files, so you can read it without the R
package. In Python you can use `pandas`, which also needs `pyarrow`:

``` python
import pandas as pd

df_prevalence = pd.read_parquet(
    "https://github.com/bennettoxford/qof/releases/download/prevalence-v0.2.0/prevalence.parquet"
)
```

The links to the latest data version of each dataset are in the table on
the [home
page](https://bennettoxford.github.io/qof/#available-datasets). The
release is part of the link, so the data behind a link does not change.

## Next steps

The dataset pages describe the columns of each dataset:

- [`vignette("prevalence")`](https://bennettoxford.github.io/qof/articles/prevalence.md)
- [`vignette("achievement")`](https://bennettoxford.github.io/qof/articles/achievement.md)
- [`vignette("geography")`](https://bennettoxford.github.io/qof/articles/geography.md)

The how-to guides show worked examples:

- [`vignette("prevalence-trends")`](https://bennettoxford.github.io/qof/articles/prevalence-trends.md)
- [`vignette("prevalence-by-region")`](https://bennettoxford.github.io/qof/articles/prevalence-by-region.md)
- [`vignette("achievement-trends")`](https://bennettoxford.github.io/qof/articles/achievement-trends.md)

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
