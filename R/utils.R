#' Read a config file
#'
#' @param name String, specifying name of the config file in `inst/config/`
#' (e.g., "raw-qof")
#'
#' @return List with the content of the config file
#'
#' @noRd
read_config <- function(name) {
  yaml::read_yaml(
    system.file(
      "config",
      paste0(name, ".yml"),
      package = utils::packageName(),
      mustWork = TRUE
    )
  )
}

#' Get published data versions of a dataset
#'
#' @param dataset String, specifying dataset name as listed in
#' `releases.yml` (e.g., "prevalence")
#'
#' @return Named character vector of download URLs, named by version, newest
#' first
#'
#' @noRd
get_release_urls <- function(dataset) {
  versions <- read_config("releases")$datasets[[dataset]]$versions
  purrr::set_names(
    purrr::map_chr(versions, "url"),
    purrr::map_chr(versions, "version")
  )
}

#' Get a dataset, downloading and caching it if necessary
#'
#' @inheritParams get_release_urls
#' @param version String, specifying data version (e.g., "0.1.0"). If NULL
#' (default), the latest data version is used.
#' @param call Environment, specifying the function to name in error messages.
#' Default is the function that called `get_dataset()`.
#'
#' @return Tibble
#'
#' @noRd
get_dataset <- function(dataset, version = NULL, call = rlang::caller_env()) {
  urls <- get_release_urls(dataset)
  if (is.null(version)) {
    version <- names(urls)[1]
  }

  if (!rlang::is_string(version)) {
    cli::cli_abort("{.arg version} must be a single string", call = call)
  }

  if (!version %in% names(urls)) {
    cli::cli_abort(
      c(
        "Version {.val {version}} is not available for {.val {dataset}}",
        "i" = "Available versions: {.val {names(urls)}}"
      ),
      call = call
    )
  }

  path <- file.path(get_cache_dir(), paste0(dataset, "-", version, ".parquet"))
  if (!file.exists(path)) {
    cli::cli_inform("Downloading {.val {dataset}} (v{version})")
    download_file(urls[[version]], path)
  }

  tibble::as_tibble(nanoparquet::read_parquet(path))
}

#' Download a file
#'
#' `curl::curl_download()` only writes the file once the download is complete, so
#' an interrupted download never ends up in the cache.
#'
#' @param url String, specifying download URL
#' @param path String, specifying where to store the file
#'
#' @return Invisible path to the downloaded file
#'
#' @noRd
download_file <- function(url, path) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  curl::curl_download(url, path)
}

#' Get cache directory path
#'
#' @return Character path to cache directory
#'
#' @noRd
get_cache_dir <- function() {
  tools::R_user_dir(utils::packageName(), "cache")
}
