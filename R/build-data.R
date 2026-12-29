# Steps to build a dataset, used by the scripts in data-raw/.

#' Build a dataset from the raw files of all reporting periods
#'
#' Downloads the raw files (if not already downloaded), tidies each reporting
#' period and combines them. To add a new reporting period, add one entry to
#' `inst/config/raw-<publication>.yml`.
#'
#' @param publication String, specifying publication name (e.g., "qof")
#' @param tidy_period Function, specifying how to read and tidy one reporting
#' period. The first argument is the path to the folder with the raw files, the
#' second argument is the config entry for this reporting period.
#'
#' @return Tibble with all reporting periods
#'
#' @noRd
build_periods <- function(publication, tidy_period) {
  periods <- read_config(paste0("raw-", publication))$periods

  purrr::imap(periods, \(source, period) {
    path <- file.path("data-raw", "raw", publication, period)
    download_raw(source$url, path)
    dplyr::mutate(
      tidy_period(path, source),
      reporting_period = period,
      .before = 1
    )
  }) |>
    purrr::list_rbind()
}

#' Download raw files for one reporting period
#'
#' Zip files are extracted, all other files are stored as they are.
#'
#' @param url String, specifying download URL
#' @param path String, specifying folder to store the raw files
#'
#' @return Invisible path to the folder
#'
#' @noRd
download_raw <- function(url, path) {
  if (dir.exists(path)) {
    return(invisible(path))
  }

  cli::cli_inform("Downloading {.url {url}}")
  file <- file.path(tempdir(), basename(url))
  curl::curl_download(url, file)
  dir.create(path, recursive = TRUE)

  if (tools::file_ext(file) == "zip") {
    # unzip() only warns if a file is broken, and an existing folder is not
    # downloaded again
    tryCatch(
      utils::unzip(file, exdir = path),
      warning = \(cnd) {
        unlink(path, recursive = TRUE)
        cli::cli_abort("Could not extract {.url {url}}", parent = cnd)
      }
    )
  } else {
    file.copy(file, path)
  }
  unlink(file)

  invisible(path)
}

#' Select columns and give them consistent names
#'
#' Raw column names change between reporting periods. Stops if none of the raw
#' names for a column are in the data, unless the column is optional.
#'
#' @param data Tibble, specifying raw data for one reporting period
#' @param columns List, specifying the raw column names for each tidy column
#' name (`columns` in `inst/config/tidy-<publication>.yml`)
#' @param optional_columns List, same as `columns` but for columns that are not
#' in every raw file. Default is no columns.
#'
#' @return Tibble with tidy column names
#'
#' @noRd
select_columns <- function(data, columns, optional_columns = NULL) {
  raw_names <- c(columns, optional_columns)
  raw_names <- purrr::set_names(
    unlist(raw_names, use.names = FALSE),
    rep(names(raw_names), lengths(raw_names))
  )
  result <- dplyr::select(data, dplyr::any_of(raw_names))

  missing_columns <- setdiff(names(columns), names(result))
  if (length(missing_columns) > 0) {
    cli::cli_abort(c(
      "No raw column found for {.val {missing_columns}}",
      "i" = "Raw columns: {.val {names(data)}}"
    ))
  }

  result
}

#' Get the label for each code
#'
#' Stops if there is a code without a label.
#'
#' @param codes Character vector, specifying codes
#' @param labels List, specifying the label for each code (`labels` in
#' `inst/config/tidy-<publication>.yml`)
#'
#' @return Character vector of labels
#'
#' @noRd
get_labels <- function(codes, labels) {
  missing_labels <- setdiff(codes, names(labels))
  if (length(missing_labels) > 0) {
    cli::cli_abort("No label found for {.val {missing_labels}}")
  }

  unname(unlist(labels)[codes])
}

#' Add start and end dates for yearly reporting periods
#'
#' @param data Tibble, specifying data with a `reporting_period` column (e.g.,
#' "2024-25")
#' @param start String, specifying month and day of the start date. Default is
#' the start of the NHS financial year.
#' @param end String, specifying month and day of the end date. Default is the
#' end of the NHS financial year.
#'
#' @return Tibble with `start_date` and `end_date` columns
#'
#' @noRd
add_period_dates <- function(data, start = "04-01", end = "03-31") {
  start_year <- as.integer(substr(data$reporting_period, 1, 4))

  dplyr::mutate(
    data,
    start_date = as.Date(paste0(start_year, "-", start)),
    end_date = as.Date(paste0(start_year + 1, "-", end)),
    .after = "reporting_period"
  )
}

#' Check a tidy dataset
#'
#' Stops if there are duplicate rows.
#'
#' @param data Tibble, specifying data to check
#' @param one_row_per Character vector, specifying columns that make a row
#' unique (`one_row_per` in `inst/config/tidy-<publication>.yml`)
#'
#' @return Tibble, the unchanged data
#'
#' @noRd
check_tidy <- function(data, one_row_per) {
  n_duplicates <- nrow(data) -
    nrow(dplyr::distinct(data, dplyr::pick(dplyr::all_of(one_row_per))))
  if (n_duplicates > 0) {
    cli::cli_abort("Found {n_duplicates} duplicate row{?s}")
  }

  data
}

#' Write a tidy dataset to `data-raw/`
#'
#' @param data Tibble, specifying data to write
#' @param dataset String, specifying dataset name (e.g., "prevalence")
#'
#' @return Invisible path to the Parquet file
#'
#' @noRd
write_tidy <- function(data, dataset) {
  path <- file.path("data-raw", paste0(dataset, ".parquet"))
  nanoparquet::write_parquet(
    data,
    path,
    compression = "zstd",
    options = nanoparquet::parquet_options(compression_level = 22)
  )
  cli::cli_inform("Written {nrow(data)} row{?s} to {.file {path}}")
  invisible(path)
}
