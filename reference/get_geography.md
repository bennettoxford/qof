# Get yearly names and NHS regions of GP practices in England

Downloads (if not already cached) and returns the name and NHS region of
GP practices that took part in the Quality and Outcomes Framework (QOF),
from 1st April 2013 onwards. Region names are written differently across
reporting periods, so use `region_ods_code` to group practices.

- reporting_period:

  NHS financial year (e.g., "2024-25")

- start_date:

  Start date of the reporting period

- end_date:

  End date of the reporting period

- practice_code:

  GP practice code

- practice_name:

  GP practice name

- region_ods_code:

  Organisation Data Service (ODS) code of the NHS region

- region_name:

  Name of the NHS region

## Usage

``` r
get_geography(version = NULL)
```

## Source

NHS England. [Quality and Outcomes
Framework](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data)

## Arguments

- version:

  String, specifying data version (e.g., "0.1.0"). If NULL (default),
  the latest data version available in the installed package version is
  used. See
  [`qof_versions()`](https://bennettoxford.github.io/qof/reference/qof_versions.md).

## Value

Tibble with one row per GP practice for each reporting period

## Examples

``` r
if (FALSE) { # \dontrun{
# Get names and regions for all reporting periods
get_geography()

# Add region to the prevalence data
get_prevalence() |>
  dplyr::left_join(
    get_geography(),
    by = c("reporting_period", "start_date", "end_date", "practice_code")
  )
} # }
```
