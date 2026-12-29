# List available data versions of a QOF dataset

Returns all data versions that can be used with the `version` argument
of the `get_*()` functions.

## Usage

``` r
qof_versions(dataset = c("prevalence", "achievement", "geography"))
```

## Arguments

- dataset:

  String, specifying dataset name ("prevalence", "achievement", or
  "geography")

## Value

Character vector of available data versions, newest first

## Examples

``` r
qof_versions("prevalence")
#> [1] "0.2.0" "0.1.0"
```
