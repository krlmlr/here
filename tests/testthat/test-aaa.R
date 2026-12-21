test_that("format_root_criteria_items() lists the `.here` file first", {
  items <- strsplit(format_root_criteria_items(), "\n", fixed = TRUE)[[1]]

  expect_identical(items[[1]], "- contains a file `.here`")
  expect_identical(grep(".here", items, fixed = TRUE), 1L)
})
