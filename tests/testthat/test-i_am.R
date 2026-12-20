local_project()

test_that("i_am() sets the project root", {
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
  root <- local_project()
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
})

test_that("i_am() accepts `path` by name", {
  root <- local_project()
  withr::local_dir(root)

  expect_message(here::i_am("prepare/penguins.R"), "starts at")
  positional <- here()

  # Move the root away so that the next call has to set it again
  local_here(tempdir())
  expect_message(here::i_am(path = "prepare/penguins.R"), "starts at")
  expect_identical(here(), positional)

  local_here(tempdir())
  expect_message(
    here::i_am(path = "prepare/penguins.R", uuid = "115147ca-fedd-42ca-8650-2cb3dad0aebc"),
    "starts at"
  )
  expect_identical(here(), positional)

  local_here(tempdir())
  expect_message(
    here::i_am(uuid = "115147ca-fedd-42ca-8650-2cb3dad0aebc", path = "prepare/penguins.R"),
    "starts at"
  )
  expect_identical(here(), positional)
})

test_that("i_am() accepts an abbreviation of `path`", {
  root <- local_project()
  withr::local_dir(root)

  expect_message(here::i_am("prepare/penguins.R"), "starts at")
  positional <- here()

  # Move the root away so that the next call has to set it again
  local_here(tempdir())
  expect_message(here::i_am(pa = "prepare/penguins.R"), "starts at")
  expect_identical(here(), positional)

  local_here(tempdir())
  expect_message(
    here::i_am(uuid = "115147ca-fedd-42ca-8650-2cb3dad0aebc", p = "prepare/penguins.R"),
    "starts at"
  )
  expect_identical(here(), positional)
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
  # To reset later on
  local_project()
  withr::local_dir(tempdir())

  expect_snapshot_with_error(
    here::i_am("prepare", "penguins.R")
  )
})
