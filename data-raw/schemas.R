# Lists the raw column names in every reporting period, to see what has changed
library(tidyverse)
devtools::load_all(quiet = TRUE)

read_columns <- function(files, period) {
  file.path("data-raw", "raw", "qof", period, files) |>
    map(\(file) names(read_csv(file, n_max = 0, show_col_types = FALSE))) |>
    unlist() |>
    unique()
}

read_config("raw-qof")$periods |>
  imap(\(source, period) {
    source[names(source) != "url"] |>
      map(\(files) tibble(column = read_columns(files, period))) |>
      list_rbind(names_to = "dataset")
  }) |>
  list_rbind(names_to = "period") |>
  arrange(desc(period), dataset, column) |>
  write_csv("inst/schemas/qof-schemas.csv")
