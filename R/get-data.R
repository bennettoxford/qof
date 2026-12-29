#' Get yearly QOF prevalence for GP practices in England
#'
#' Downloads (if not already cached) and returns the yearly number of patients
#' on each Quality and Outcomes Framework (QOF) disease register for GP practices
#' that took part in QOF, from 1st April 2013 onwards.
#' \describe{
#'   \item{reporting_period}{NHS financial year (e.g., "2024-25")}
#'   \item{start_date}{Start date of the reporting period}
#'   \item{end_date}{End date of the reporting period}
#'   \item{practice_code}{GP practice code}
#'   \item{group_code}{Code of the condition (e.g., "DM" for diabetes mellitus)}
#'   \item{group_name}{Name of the condition (e.g., "Diabetes mellitus"). Not
#'   included in data version 0.1.0.}
#'   \item{register_name}{Name of the disease register. Only available for
#'   2013-14 and 2025-26, NA for all other reporting periods. Not included in
#'   data version 0.1.0.}
#'   \item{register}{Number of patients on the disease register}
#'   \item{practice_list_size}{Number of patients registered at the GP practice,
#'   for some registers only in the relevant age group}
#'   \item{patient_list_type}{Patients included in `practice_list_size` (e.g.,
#'   "TOTAL" for all patients, "18OV" for patients aged 18 and over). The labels
#'   change between reporting periods. NA for 2014-15.}
#' }
#'
#' Heart failure ("HF") has two disease registers in 2013-14 and 2025-26, one for
#' all heart failure and one for heart failure due to left ventricular systolic
#' dysfunction (LVSD). Use `register_name` to select one of them.
#'
#' Depression ("DEP") only includes new diagnoses in 2023-24. From 2024-25, it
#' includes all patients on the depression register again. The number of new
#' diagnoses in 2023-24 and 2024-25 is in [get_achievement()] (indicator
#' "DEP004", measure "newly_diagnosed").
#'
#' @param version String, specifying data version (e.g., "0.1.0"). If NULL
#' (default), the latest data version available in the installed package version
#' is used. See [qof_versions()].
#'
#' @return Tibble with one row per GP practice and disease register for each
#' reporting period
#'
#' @source NHS England.
#' [Quality and Outcomes Framework](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data)
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Get prevalence for all reporting periods
#' get_prevalence()
#'
#' # Get a specific data version
#' get_prevalence(version = "0.2.0")
#'
#' # Filter to diabetes in 2024-25
#' get_prevalence() |>
#'   dplyr::filter(group_code == "DM", reporting_period == "2024-25")
#' }
get_prevalence <- function(version = NULL) {
  get_dataset("prevalence", version)
}

#' Get yearly QOF achievement for GP practices in England
#'
#' Downloads (if not already cached) and returns the yearly achievement on
#' each Quality and Outcomes Framework (QOF) indicator for GP practices that took
#' part in QOF, from 1st April 2013 onwards. This is a large dataset with over 21 million rows and
#' needs around 1 GB of memory.
#' \describe{
#'   \item{reporting_period}{NHS financial year (e.g., "2024-25")}
#'   \item{start_date}{Start date of the reporting period}
#'   \item{end_date}{End date of the reporting period}
#'   \item{practice_code}{GP practice code}
#'   \item{indicator_code}{QOF indicator code (e.g., "DM012")}
#'   \item{measure}{Type of measure (e.g., "numerator", "denominator",
#'   "achieved_points"). The available measures change between reporting periods,
#'   for example "pcas" (personalised care adjustments) replaced "exceptions"
#'   from 2019-20.}
#'   \item{value}{Count or points for each measure}
#' }
#'
#' @inheritParams get_prevalence
#'
#' @return Tibble with achievement data in long format
#'
#' @source NHS England.
#' [Quality and Outcomes Framework](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data)
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Get achievement for all reporting periods
#' get_achievement()
#'
#' # Filter to achieved points for one indicator
#' get_achievement() |>
#'   dplyr::filter(indicator_code == "DM012", measure == "achieved_points")
#' }
get_achievement <- function(version = NULL) {
  get_dataset("achievement", version)
}

#' Get yearly names and NHS regions of GP practices in England
#'
#' Downloads (if not already cached) and returns the name and NHS region of GP
#' practices that took part in the Quality and Outcomes Framework (QOF), from 1st
#' April 2013 onwards. Region names are written differently across reporting periods,
#' so use `region_ods_code` to group practices.
#' \describe{
#'   \item{reporting_period}{NHS financial year (e.g., "2024-25")}
#'   \item{start_date}{Start date of the reporting period}
#'   \item{end_date}{End date of the reporting period}
#'   \item{practice_code}{GP practice code}
#'   \item{practice_name}{GP practice name}
#'   \item{region_ods_code}{Organisation Data Service (ODS) code of the NHS region}
#'   \item{region_name}{Name of the NHS region}
#' }
#'
#' @inheritParams get_prevalence
#'
#' @return Tibble with one row per GP practice for each reporting period
#'
#' @source NHS England.
#' [Quality and Outcomes Framework](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data)
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Get names and regions for all reporting periods
#' get_geography()
#'
#' # Add region to the prevalence data
#' get_prevalence() |>
#'   dplyr::left_join(
#'     get_geography(),
#'     by = c("reporting_period", "start_date", "end_date", "practice_code")
#'   )
#' }
get_geography <- function(version = NULL) {
  get_dataset("geography", version)
}

#' List available data versions of a QOF dataset
#'
#' Returns all data versions that can be used with the `version` argument of the
#' `get_*()` functions.
#'
#' @param dataset String, specifying dataset name ("prevalence", "achievement",
#' or "geography")
#'
#' @return Character vector of available data versions, newest first
#'
#' @export
#'
#' @examples
#' qof_versions("prevalence")
qof_versions <- function(
  dataset = c("prevalence", "achievement", "geography")
) {
  dataset <- rlang::arg_match(dataset)
  names(get_release_urls(dataset))
}

#' Clear the cache
#'
#' Removes all cached QOF datasets (e.g., to force a fresh download on the next
#' call to a `get_*()` function).
#'
#' @return Invisible character path to cache directory
#'
#' @export
#'
#' @examples
#' \dontrun{
#' qof_cache_clear()
#' }
qof_cache_clear <- function() {
  unlink(get_cache_dir(), recursive = TRUE)
  cli::cli_inform("Cleared cached datasets")
  invisible(get_cache_dir())
}
