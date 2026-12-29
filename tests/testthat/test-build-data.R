test_that("every reporting period has a link and files for all datasets", {
  for (period in read_config("raw-qof")$periods) {
    expect_named(period, c("url", "achievement", "prevalence", "geography"))
    expect_match(period$url, "^https://files.digital.nhs.uk/.+zip$")
  }
})

test_that("build_periods() combines all reporting periods", {
  local_mocked_bindings(
    read_config = function(name) {
      list(
        periods = list("2024-25" = list(url = "b"), "2023-24" = list(url = "a"))
      )
    },
    download_raw = function(url, path) invisible(path)
  )

  result <- build_periods("qof", \(path, source) {
    tibble::tibble(url = source$url)
  })

  expect_equal(
    result,
    tibble::tibble(
      reporting_period = c("2024-25", "2023-24"),
      url = c("b", "a")
    )
  )
})

test_that("download_raw() extracts zip files and only downloads once", {
  withr::local_dir(withr::local_tempdir())
  writeLines("a", "raw.csv")
  utils::zip("raw.zip", "raw.csv", flags = "-q")
  url <- paste0("file://", normalizePath("raw.zip"))

  expect_message(download_raw(url, "2024-25"), "Downloading")
  expect_equal(list.files("2024-25"), "raw.csv")
  expect_no_message(download_raw(url, "2024-25"))
})

test_that("download_raw() removes the folder if the zip file is broken", {
  withr::local_dir(withr::local_tempdir())
  writeLines("not a zip file", "raw.zip")
  url <- paste0("file://", normalizePath("raw.zip"))

  expect_error(suppressMessages(download_raw(url, "2024-25")), "extract")
  expect_false(dir.exists("2024-25"))
})

test_that("select_columns() uses the raw name available in each period", {
  data <- tibble::tibble(practicecode = "A", other = 1)
  columns <- list(code = c("code", "practicecode"))
  optional_columns <- list(name = "name")

  expect_equal(
    select_columns(data, columns, optional_columns),
    tibble::tibble(code = "A")
  )
  expect_snapshot(error = TRUE, {
    select_columns(data, c(columns, optional_columns))
  })
})

test_that("get_labels() needs a label for every code", {
  labels <- list(HF = "Heart failure", OB = "Obesity")

  expect_equal(get_labels(c("OB", "HF"), labels), c("Obesity", "Heart failure"))
  expect_snapshot(get_labels(c("OB", "NEW"), labels), error = TRUE)
})

test_that("add_period_dates() uses the financial year by default", {
  data <- tibble::tibble(reporting_period = "2024-25")

  result <- add_period_dates(data)
  expect_equal(result$start_date, as.Date("2024-04-01"))
  expect_equal(result$end_date, as.Date("2025-03-31"))

  result <- add_period_dates(data, start = "08-01", end = "07-31")
  expect_equal(result$start_date, as.Date("2024-08-01"))
  expect_equal(result$end_date, as.Date("2025-07-31"))
})

test_that("check_tidy() stops if there are duplicate rows", {
  data <- tibble::tibble(id = c(1, 2), name = c("a", NA))

  expect_equal(check_tidy(data, "id"), data)
  # Missing values count as equal
  expect_snapshot(check_tidy(data[c(2, 2), ], "name"), error = TRUE)
})
