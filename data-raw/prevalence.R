library(tidyverse)
devtools::load_all(quiet = TRUE)

config <- read_config("tidy-qof")
prevalence <- config$datasets$prevalence

tidy_prevalence <- function(path, source) {
  read_csv(
    file.path(path, source$prevalence),
    na = config$missing_values,
    name_repair = janitor::make_clean_names,
    show_col_types = FALSE
  ) |>
    select_columns(prevalence$columns, prevalence$optional_columns)
}

build_periods("qof", tidy_prevalence) |>
  add_period_dates() |>
  mutate(
    group_name = get_labels(group_code, prevalence$labels$group_name),
    # 2013-14 has no patient list type, but list size is the same for every
    # group within a practice, so it is the total list.
    # 2014-15 also has no type, but list size varies by group, so it stays NA.
    patient_list_type = if_else(
      reporting_period == "2013-14",
      "TOTAL",
      patient_list_type
    )
  ) |>
  select(
    reporting_period,
    start_date,
    end_date,
    practice_code,
    group_code,
    group_name,
    register_name,
    register,
    practice_list_size,
    patient_list_type
  ) |>
  check_tidy(prevalence$one_row_per) |>
  write_tidy("prevalence")
