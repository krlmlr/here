test_that("i_am() sets the project root", {
  local_project()
  # To reset later on
  local_here(here())
  withr::local_dir(here())

  expect_message(
    here::i_am("prepare/penguins.R", uuid = "115147ca-fedd-42ca-8650-2cb3dad0aebc"),
    "starts at"
  )

  dr <- format_dr_here(show_reason = TRUE)
  dr <- gsub(here(), "<project root>", dr, fixed = TRUE)
  expect_snapshot(writeLines(dr))
})

test_that("i_am() fails with useful message", {
  # To reset later on
  local_here(here())
  withr::local_dir(tempdir())

  expect_snapshot_with_error(
    here::i_am("prepare/penguins.R", uuid = "115147ca-fedd-42ca-8650-2cb3dad0aebc")
  )
})

test_that("i_am() accepts the path as several components", {
  root <- local_project(root_matters = FALSE)
  withr::local_dir(root)

  expect_message(here::i_am("prepare/penguins.R"), "starts at")
  single <- here()

  # Move the root away so that the next call has to set it again
  local_here(tempdir())
  expect_message(here::i_am("prepare", "penguins.R"), "starts at")
  expect_identical(here(), single)

  local_here(tempdir())
  expect_message(
    here::i_am("prepare", "penguins.R", uuid = "115147ca-fedd-42ca-8650-2cb3dad0aebc"),
    "starts at"
  )
  expect_identical(here(), single)
  expect_match(
    format_dr_here(show_reason = TRUE),
    "contains a file 'prepare/penguins.R' with contents '115147ca-fedd-42ca-8650-2cb3dad0aebc'",
    fixed = TRUE
  )

  # The identifier of another file of the project
  expect_error(
    here::i_am("prepare", "penguins.R", uuid = "50208352-4ee9-4401-bb40-9f7ec81050da"),
    "File must contain: 50208352-4ee9-4401-bb40-9f7ec81050da",
    fixed = TRUE
  )
})

test_that("i_am() accepts `path` by name", {
  root <- local_project(root_matters = FALSE)
  withr::local_dir(root)

  expect_message(here::i_am("prepare/penguins.R"), "starts at")
  positional <- here()

  # Move the root away so that the next call has to set it again.
  # The named calls declare another file, and the criterion shows which path was used.
  local_here(tempdir())
  expect_message(here::i_am(path = "analysis/report.Rmd"), "starts at")
  expect_identical(here(), positional)
  expect_match(
    format_dr_here(show_reason = TRUE),
    "contains a file 'analysis/report.Rmd'\n",
    fixed = TRUE
  )

  local_here(tempdir())
  expect_message(
    here::i_am(path = "analysis/report.Rmd", uuid = "50208352-4ee9-4401-bb40-9f7ec81050da"),
    "starts at"
  )
  expect_identical(here(), positional)
  expect_match(
    format_dr_here(show_reason = TRUE),
    "contains a file 'analysis/report.Rmd' with contents '50208352-4ee9-4401-bb40-9f7ec81050da'",
    fixed = TRUE
  )

  # Declare the first file again so that the criterion has to change, too
  expect_message(here::i_am("prepare/penguins.R"), "starts at")
  local_here(tempdir())
  expect_message(
    here::i_am(uuid = "50208352-4ee9-4401-bb40-9f7ec81050da", path = "analysis/report.Rmd"),
    "starts at"
  )
  expect_identical(here(), positional)
  expect_match(
    format_dr_here(show_reason = TRUE),
    "contains a file 'analysis/report.Rmd' with contents '50208352-4ee9-4401-bb40-9f7ec81050da'",
    fixed = TRUE
  )
})

test_that("i_am() accepts an abbreviation of `path`", {
  root <- local_project(root_matters = FALSE)
  withr::local_dir(root)

  expect_message(here::i_am("prepare/penguins.R"), "starts at")
  positional <- here()

  # Move the root away so that the next call has to set it again.
  # The named calls declare another file, and the criterion shows which path was used.
  local_here(tempdir())
  expect_message(here::i_am(pa = "analysis/report.Rmd"), "starts at")
  expect_identical(here(), positional)
  expect_match(
    format_dr_here(show_reason = TRUE),
    "contains a file 'analysis/report.Rmd'\n",
    fixed = TRUE
  )

  local_here(tempdir())
  expect_message(
    here::i_am(uuid = "50208352-4ee9-4401-bb40-9f7ec81050da", p = "analysis/report.Rmd"),
    "starts at"
  )
  expect_identical(here(), positional)
  expect_match(
    format_dr_here(show_reason = TRUE),
    "contains a file 'analysis/report.Rmd' with contents '50208352-4ee9-4401-bb40-9f7ec81050da'",
    fixed = TRUE
  )
})

test_that("i_am() fails if `path` is combined with other path arguments", {
  expect_error(
    here::i_am("prepare", path = "penguins.R"),
    "The path must be passed either as unnamed arguments or as `path`, not both.",
    fixed = TRUE
  )
  expect_error(
    here::i_am(p = "prepare/penguins.R", path = "prepare/penguins.R"),
    "The path must be passed as `path` only once, got `p`, `path`.",
    fixed = TRUE
  )
})

test_that("i_am() fails without a path", {
  expect_error(
    here::i_am(),
    "The path to the current script or report is missing, pass it as one or more unnamed arguments.",
    fixed = TRUE
  )
  expect_error(
    here::i_am(uuid = "115147ca-fedd-42ca-8650-2cb3dad0aebc"),
    "The path to the current script or report is missing",
    fixed = TRUE
  )
})

test_that("i_am() fails for a named argument other than `path`", {
  expect_error(
    here::i_am("prepare/penguins.R", uid = "115147ca-fedd-42ca-8650-2cb3dad0aebc"),
    "Arguments in `...` are path components and must not be named, got `uid`.",
    fixed = TRUE
  )
  expect_error(
    here::i_am(paths = "prepare/penguins.R"),
    "must not be named, got `paths`.",
    fixed = TRUE
  )
})

test_that("i_am() fails for a component that is not a string", {
  expect_error(
    here::i_am("prepare", 1),
    "Path component 2 in `...` must be a character vector of length one and not `NA`.",
    fixed = TRUE
  )
  expect_error(
    here::i_am(c("prepare", "penguins.R")),
    "Path component 1 in `...` must be a character vector of length one and not `NA`.",
    fixed = TRUE
  )
  expect_error(
    here::i_am("prepare", NA_character_),
    "Path component 2 in `...` must be a character vector of length one and not `NA`.",
    fixed = TRUE
  )
  expect_error(
    here::i_am(path = c("prepare", "penguins.R")),
    "`path` must be a character vector of length one and not `NA`.",
    fixed = TRUE
  )
})

test_that("i_am() shows the joined path if the project is not found", {
  withr::local_dir(tempdir())

  expect_snapshot_with_error(
    here::i_am("prepare", "penguins.R")
  )
})

test_that("i_am() overrides a `.here` file and drops its note", {
  root <- local_tree(c(".here", "website/_quarto.yml", "website/posts/first.qmd"))
  local_here(file.path(root, "website"))
  withr::local_dir(file.path(root, "website"))

  expect_identical(here(), root)
  expect_match(format_dr_here(show_reason = TRUE), "takes precedence", fixed = TRUE)

  expect_message(here::i_am("posts/first.qmd"), paste0("here() starts at ", root, "/website"), fixed = TRUE)

  expect_identical(here(), file.path(root, "website"))
  expect_null(.root_env$root$overridden)
  expect_identical(
    format_dr_here(show_reason = TRUE),
    paste0(
      "here() starts at ", root, "/website.",
      "\n- This directory contains a file 'posts/first.qmd'",
      "\n- Initial working directory: ", root, "/website",
      "\n- Current working directory: ", root, "/website"
    )
  )
  expect_null(startup_message())
})

test_that("i_am() records the reason when it is called", {
  root <- local_tree("analysis/report.R")
  local_here(root)
  withr::local_dir(root)
  # Without a final newline, reading the file gives a warning
  cat("some-identifier", file = "analysis/report.R")

  suppressWarnings(
    expect_message(here::i_am("analysis/report.R", uuid = "some-identifier"), "starts at")
  )
  dr <- format_dr_here(show_reason = TRUE)
  expect_match(
    dr,
    "\n- This directory contains a file 'analysis/report.R' with contents 'some-identifier'",
    fixed = TRUE
  )

  unlink("analysis/report.R")

  expect_identical(format_dr_here(show_reason = TRUE), dr)
})
