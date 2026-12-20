test_that("format_root_criteria_items() lists the `.here` file first", {
  items <- strsplit(format_root_criteria_items(), "\n", fixed = TRUE)[[1]]

  expect_identical(items[[1]], "- contains a file `.here`")
  expect_identical(grep(".here", items, fixed = TRUE), 1L)
})

test_that("format_root_criteria_items(here_file = FALSE) omits only the `.here` file", {
  items <- strsplit(format_root_criteria_items(), "\n", fixed = TRUE)[[1]]

  expect_identical(
    format_root_criteria_items(here_file = FALSE),
    paste(items[-1], collapse = "\n")
  )
  expect_identical(
    format_root_criteria_items(indent = 2, here_file = FALSE),
    paste0("  ", items[-1], collapse = "\n")
  )
})

test_that("format_root_criteria_items(here_file = FALSE) finds the `.here` file by its description", {
  old_root <- .root_env$root
  withr::defer(.root_env$root <- old_root)

  # Not in the first position
  set_root_crit(is_quarto_project | is_here | is_vcs_root)
  expect_identical(
    format_root_criteria_items(here_file = FALSE),
    paste(
      "- contains a file `_quarto.yml`",
      "- contains a directory `.git`",
      "- contains a file `.git` with contents matching `^gitdir: `",
      "- contains a directory `.svn`",
      sep = "\n"
    )
  )

  # Not in the list
  set_root_crit(is_quarto_project | is_vcs_root)
  expect_error(format_root_criteria_items(here_file = FALSE), "must list the `.here` file", fixed = TRUE)
  expect_identical(
    format_root_criteria_items(),
    paste(
      "- contains a file `_quarto.yml`",
      "- contains a directory `.git`",
      "- contains a file `.git` with contents matching `^gitdir: `",
      "- contains a directory `.svn`",
      sep = "\n"
    )
  )
})
