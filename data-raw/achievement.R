library(tidyverse)
devtools::load_all(quiet = TRUE)

config <- read_config("tidy-qof")
achievement <- config$datasets$achievement

tidy_achievement <- function(path, source) {
  data <- read_csv(
    file.path(path, source$achievement),
    na = config$missing_values,
    name_repair = janitor::make_clean_names,
    show_col_types = FALSE
  )

  # 2013-14 and 2014-15 have one column per measure
  if (!"measure" %in% names(data)) {
    data <- data |>
      pivot_longer(
        c(numerator, denominator, achieved_points),
        names_to = "measure",
        values_to = "value",
        values_drop_na = TRUE
      )
  }

  data |>
    select_columns(achievement$columns) |>
    mutate(
      measure = str_to_lower(measure),
      value = as.double(value)
    )
}

build_periods("qof", tidy_achievement) |>
  add_period_dates() |>
  check_tidy(achievement$one_row_per) |>
  write_tidy("achievement")
