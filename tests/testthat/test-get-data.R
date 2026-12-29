test_that("datasets are downloaded once and then read from the cache", {
  withr::local_envvar(R_USER_CACHE_DIR = withr::local_tempdir())
  data <- tibble::tibble(practice_code = "A81001", register = 48)
  local_mocked_bindings(
    download_file = function(url, path) {
      dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
      nanoparquet::write_parquet(data, path)
    }
  )

  expect_message(get_prevalence(), "Downloading \"prevalence\"")
  expect_message(get_achievement(), "Downloading \"achievement\"")
  expect_message(get_geography(), "Downloading \"geography\"")

  expect_no_message(result <- get_prevalence())
  expect_equal(result, data)

  expect_message(qof_cache_clear(), "Cleared")
  expect_message(get_prevalence(), "Downloading")
})

test_that("unknown datasets and versions give a clear error", {
  local_mocked_bindings(
    get_release_urls = function(dataset) c("0.2.0" = "b", "0.1.0" = "a")
  )

  expect_snapshot(error = TRUE, {
    qof_versions("unknown")
    get_prevalence(version = "0.0.0")
    get_prevalence(version = c("0.1.0", "0.2.0"))
  })
})

test_that("releases have a link to their Parquet file, newest version first", {
  for (dataset in names(read_config("releases")$datasets)) {
    urls <- get_release_urls(dataset)
    versions <- numeric_version(names(urls))
    expect_equal(versions, sort(unique(versions), decreasing = TRUE))
    expect_match(urls, paste0("^https://github.com/.+/", dataset, ".parquet$"))
  }
})
