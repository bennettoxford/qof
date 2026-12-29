# Get yearly QOF prevalence for GP practices in England

Downloads (if not already cached) and returns the yearly number of
patients on each Quality and Outcomes Framework (QOF) disease register
for GP practices that took part in QOF, from 1st April 2013 onwards.

- reporting_period:

  NHS financial year (e.g., "2024-25")

- start_date:

  Start date of the reporting period

- end_date:

  End date of the reporting period

- practice_code:

  GP practice code

- group_code:

  Code of the condition (e.g., "DM" for diabetes mellitus)

- group_name:

  Name of the condition (e.g., "Diabetes mellitus"). Not included in
  data version 0.1.0.

- register_name:

  Name of the disease register. Only available for 2013-14 and 2025-26,
  NA for all other reporting periods. Not included in data version
  0.1.0.

- register:

  Number of patients on the disease register

- practice_list_size:

  Number of patients registered at the GP practice, for some registers
  only in the relevant age group

- patient_list_type:

  Patients included in `practice_list_size` (e.g., "TOTAL" for all
  patients, "18OV" for patients aged 18 and over). The labels change
  between reporting periods. NA for 2014-15.

## Usage

``` r
get_prevalence(version = NULL)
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

Tibble with one row per GP practice and disease register for each
reporting period

## Details

Heart failure ("HF") has two disease registers in 2013-14 and 2025-26,
one for all heart failure and one for heart failure due to left
ventricular systolic dysfunction (LVSD). Use `register_name` to select
one of them.

Depression ("DEP") only includes new diagnoses in 2023-24. From 2024-25,
it includes all patients on the depression register again. The number of
new diagnoses in 2023-24 and 2024-25 is in
[`get_achievement()`](https://bennettoxford.github.io/qof/reference/get_achievement.md)
(indicator "DEP004", measure "newly_diagnosed").

## Examples

``` r
if (FALSE) { # \dontrun{
# Get prevalence for all reporting periods
get_prevalence()

# Get a specific data version
get_prevalence(version = "0.2.0")

# Filter to diabetes in 2024-25
get_prevalence() |>
  dplyr::filter(group_code == "DM", reporting_period == "2024-25")
} # }
```
