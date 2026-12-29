# Notes for developers

## Requirements

- [just](https://github.com/casey/just) runs the commands below
  (`just list` to see them all)
- [air](https://github.com/posit-dev/air/) formats R code
- [gh](https://cli.github.com/) publishes releases to GitHub

## Configuration

All in `inst/config/`:

- `raw-qof.yml` has the links to the raw files, with one entry per
  reporting period
- `tidy-qof.yml` has the column names and labels for each dataset
- `releases.yml` has the published data versions and download links per
  dataset, read by the `get_*()` functions

## Building the data

Each `data-raw/<dataset>.R` script builds one dataset and writes a
Parquet file to `data-raw/`. Run one script directly, or
`just build-data` to rebuild everything.

All scripts follow the same steps:

1.  `build_periods()` downloads the raw files, tidies each reporting
    period, and combines them
2.  `add_period_dates()` adds start and end dates
3.  `check_tidy()` stops if there are duplicate rows
4.  `write_tidy()` writes the Parquet file

These functions are in `R/build-data.R`. Column names and labels are in
`inst/config/tidy-qof.yml`, all other steps that are specific to a
dataset are in its script. `R/build-data.R` and `R/utils.R` are not
specific to QOF, so the same files can be used in other packages.

Raw files are stored in `data-raw/raw/` and only downloaded once. If NHS
England publishes a new version of a file, update the URL and delete the
folder for this reporting period.

## Adding a new year

1.  Add the new reporting period to the top of `inst/config/raw-qof.yml`
2.  Run `just build-data`. If it stops because a raw column name has
    changed, add the new name to `columns` in `inst/config/tidy-qof.yml`
3.  Run `just update-schemas` and check what has changed in
    `inst/schemas/qof-schemas.csv`, which lists the raw column names for
    each reporting period
4.  Compare the totals for England with the national Excel file
    published by NHS England, and read the “Notes and definitions” sheet
    to check if any definitions have changed
5.  Publish each dataset (see below)

## Publishing a new data version

1.  Push your branch and run
    `just release <dataset> <data-version> "<notes>"` to upload the
    Parquet file as a GitHub release
2.  Add the new data version and URL to the top of the dataset in
    `inst/config/releases.yml`
3.  Run `devtools::load_all()` and the `get_*()` function for this
    dataset in R to check that the new data version downloads
4.  Update `NEWS.md` and the package version in `DESCRIPTION`
5.  Run `just fix`, `just document`, `just render-readme`, and
    `just check`, then merge

Each dataset has its own data version, which is separate from the
package version in `DESCRIPTION`. Datasets are released independently,
so only release the ones that have changed. Keep older releases so their
links still work.
