library(tidyverse)
devtools::load_all(quiet = TRUE)

config <- read_config("tidy-qof")
geography <- config$datasets$geography

tidy_geography <- function(path, source) {
  read_csv(
    file.path(path, source$geography),
    na = config$missing_values,
    name_repair = janitor::make_clean_names,
    show_col_types = FALSE
  ) |>
    select_columns(geography$columns)
}

build_periods("qof", tidy_geography) |>
  add_period_dates() |>
  check_tidy(geography$one_row_per) |>
  write_tidy("geography")
