
<!-- README.md is generated from README.Rmd. Please edit that file -->

# Quality and Outcomes Framework <a href="https://bennettoxford.github.io/qof/"><img src="man/figures/logo.png" align="right" height="139" alt="qof website" /></a>

<!-- badges: start -->

[![R-CMD-check](https://github.com/bennettoxford/qof/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/bennettoxford/qof/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

> This package is still in development. If you spot anything that looks
> wrong, please let us know or open an issue.

The `qof` package provides tidy, analysis-ready data from the Quality
and Outcomes Framework (QOF), a voluntary scheme that aims to improve
the quality of care in GP practices in England. It combines the [QOF
results](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data)
published by NHS England every year since 2013-14.

## Installation

Install the development version of the package from GitHub:

``` r
# install.packages("pak")
pak::pak("bennettoxford/qof")
```

## Usage

``` r
library(qof)

# Load the latest data version
df_prevalence <- get_prevalence()

# Load a specific data version
df_prevalence <- get_prevalence(version = "0.2.0")
```

Files are stored locally after the first download. Use
`qof_versions("prevalence")` to list all available data versions of a
dataset and `qof_cache_clear()` to clear the cache.

## Available datasets

Data can be accessed from R using the `get_*()` functions or downloaded
directly as [Parquet](https://parquet.apache.org/) files using the links
in the table below. Each dataset has its own data version, which is
separate from the package version.

| Function | First period | Last period | Periods | Data version |
|:---|:---|:---|---:|---:|
| `get_prevalence()` | 2013-14 | 2025-26 | 13 | [0.2.0](https://github.com/bennettoxford/qof/releases/download/prevalence-v0.2.0/prevalence.parquet) |
| `get_achievement()` | 2013-14 | 2025-26 | 13 | [0.1.0](https://github.com/bennettoxford/qof/releases/download/2025-26-v2/achievement.parquet) |
| `get_geography()` | 2013-14 | 2025-26 | 13 | [0.1.0](https://github.com/bennettoxford/qof/releases/download/2025-26-v2/geography.parquet) |

The how-to guides describe the columns and show an example for the
[prevalence](https://bennettoxford.github.io/qof/articles/prevalence.html),
[achievement](https://bennettoxford.github.io/qof/articles/achievement.html),
and
[geography](https://bennettoxford.github.io/qof/articles/geography.html)
data. To use the data in Python, see [Get
started](https://bennettoxford.github.io/qof/articles/get-started.html).

## Resources

- [2025-26 technical
  annex](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/technical-annex):
  Definitions of the raw data
- [QOF
  publications](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data):
  The raw data files for each reporting period
- [QOF business
  rules](https://digital.nhs.uk/data-and-information/data-collections-and-data-sets/data-collections/quality-and-outcomes-framework-qof/business-rules):
  The clinical codes and rules behind each indicator

## For developers

See [DEVELOPERS.md](DEVELOPERS.md).

## Licence

The `qof` package is licensed under the [MIT License](LICENSE.md). The
source data is available under the [Open Government
Licence](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
Contains information from NHS England, licensed under the current
version of the Open Government Licence.
