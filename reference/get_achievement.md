# Get yearly QOF achievement for GP practices in England

Downloads (if not already cached) and returns the yearly achievement on
each Quality and Outcomes Framework (QOF) indicator for GP practices
that took part in QOF, from 1st April 2013 onwards. This is a large
dataset with over 21 million rows and needs around 1 GB of memory.

- reporting_period:

  NHS financial year (e.g., "2024-25")

- start_date:

  Start date of the reporting period

- end_date:

  End date of the reporting period

- practice_code:

  GP practice code

- indicator_code:

  QOF indicator code (e.g., "DM012")

- measure:

  Type of measure (e.g., "numerator", "denominator", "achieved_points").
  The available measures change between reporting periods, for example
  "pcas" (personalised care adjustments) replaced "exceptions" from
  2019-20.

- value:

  Count or points for each measure

## Usage

``` r
get_achievement(version = NULL)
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

Tibble with achievement data in long format

## Examples

``` r
if (FALSE) { # \dontrun{
# Get achievement for all reporting periods
get_achievement()

# Filter to achieved points for one indicator
get_achievement() |>
  dplyr::filter(indicator_code == "DM012", measure == "achieved_points")
} # }
```
