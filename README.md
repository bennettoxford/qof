
<!-- README.md is generated from README.Rmd. Please edit that file -->

# Quality and Outcomes Framework <a href="https://bennettoxford.github.io/qof/"><img src="man/figures/logo.png" align="right" height="139" alt="qof website" /></a>

<!-- badges: start -->

[![R-CMD-check](https://github.com/bennettoxford/qof/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/bennettoxford/qof/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

## Overview

The `qof` package provides tidy, analysis-ready data from the Quality
and Outcomes Framework (QOF), a voluntary scheme that aims to improve
the quality of care in GP practices in England. It combines the [QOF
results](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data)
published by NHS England every year since 2013-14. Want to work with the
data in R or Python? See the [Get
started](https://bennettoxford.github.io/qof/articles/qof.html) guide.

## Available datasets

Load the data in R with the `get_*()` functions, or download it as
[Parquet](https://parquet.apache.org/) files with the links in the *Data
version* column.

| Function | First period | Last period | Periods | Data version |
|:---|:---|:---|---:|---:|
| `get_prevalence()` | 2013-14 | 2025-26 | 13 | [0.2.0](https://github.com/bennettoxford/qof/releases/download/prevalence-v0.2.0/prevalence.parquet) |
| `get_achievement()` | 2013-14 | 2025-26 | 13 | [0.1.0](https://github.com/bennettoxford/qof/releases/download/2025-26-v2/achievement.parquet) |
| `get_geography()` | 2013-14 | 2025-26 | 13 | [0.1.0](https://github.com/bennettoxford/qof/releases/download/2025-26-v2/geography.parquet) |

Read more about [QOF
prevalence](https://bennettoxford.github.io/qof/articles/prevalence.html),
[QOF
achievement](https://bennettoxford.github.io/qof/articles/achievement.html),
and [GP practices and
regions](https://bennettoxford.github.io/qof/articles/geography.html).

## Installation

Install the development version from GitHub:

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

Files are stored locally after the first download.
`qof_versions("prevalence")` lists all data versions, and
`qof_cache_clear()` clears the cache.

## For developers

See [DEVELOPERS.md](DEVELOPERS.md).

## Licence

### R package

The `qof` package is licensed under the [MIT License](LICENSE.md).

### QOF data

The source data is available under the [Open Government Licence
v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
Contains information from NHS England, licensed under the current
version of the Open Government Licence.
