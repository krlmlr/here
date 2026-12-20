test_that("set_here() creates file", {
  local_project()

  expect_message(set_here(path = here()), "[Cc]reated file")
  expect_true(file.exists(here(".here")))
  expect_message(set_here(path = here()), "already exists")
})

test_that("set_here() in the working directory hints at i_am()", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  # To reset later on
  local_here(tempdir())
  withr::local_dir(dir)

  expect_identical(
    capture_messages(set_here()),
    paste0(
      "Created file .here in ", normalizePath(dir), ". ",
      "To use it in this session, call `here::i_am(\".here\")`.\n"
    )
  )

  expect_message(here::i_am(".here"), "starts at")
  expect_identical(
    normalizePath(here(), winslash = "/"),
    normalizePath(dir, winslash = "/")
  )
})

test_that("set_here() in a parent of the working directory hints at i_am()", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  dir.create(file.path(dir, "sub"))
  # To reset later on
  local_here(tempdir())
  withr::local_dir(file.path(dir, "sub"))

  expect_identical(
    capture_messages(set_here("..")),
    paste0(
      "Created file .here in ", normalizePath(dir), ". ",
      "To use it in this session, call `here::i_am(\".here\")`.\n"
    )
  )

  expect_message(here::i_am(".here"), "starts at")
  expect_identical(
    normalizePath(here(), winslash = "/"),
    normalizePath(dir, winslash = "/")
  )
})

test_that("set_here() below the working directory hints at setwd()", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  sub <- file.path(dir, "sub")
  dir.create(sub)
  withr::local_dir(dir)

  expect_identical(
    capture_messages(set_here("sub")),
    paste0(
      "Created file .here in ", normalizePath(sub), ". ",
      "To use it, start a new R session in that directory, ",
      "or call `setwd(", encodeString(normalizePath(sub, winslash = "/"), quote = "\""), ")` ",
      "and then `here::i_am(\".here\")` in this session.\n"
    )
  )
})

test_that("set_here() in an unrelated directory hints at setwd()", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  other <- withr::local_tempdir()
  withr::local_dir(dir)

  expect_identical(
    capture_messages(set_here(other)),
    paste0(
      "Created file .here in ", normalizePath(other), ". ",
      "To use it, start a new R session in that directory, ",
      "or call `setwd(", encodeString(normalizePath(other, winslash = "/"), quote = "\""), ")` ",
      "and then `here::i_am(\".here\")` in this session.\n"
    )
  )
})

test_that("set_here() above a nearer .here file hints at setwd()", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  sub <- file.path(dir, "sub")
  dir.create(sub)
  writeLines(character(), file.path(sub, ".here"))
  withr::local_dir(sub)

  # `here::i_am(".here")` would find the file in the working directory
  expect_identical(
    capture_messages(set_here("..")),
    paste0(
      "Created file .here in ", normalizePath(dir), ". ",
      "To use it, start a new R session in that directory, ",
      "or call `setwd(", encodeString(normalizePath(dir, winslash = "/"), quote = "\""), ")` ",
      "and then `here::i_am(\".here\")` in this session.\n"
    )
  )
})

test_that("set_here() gives the hint for an existing file", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  sub <- file.path(dir, "sub")
  dir.create(sub)
  writeLines(character(), file.path(dir, ".here"))
  writeLines(character(), file.path(sub, ".here"))
  withr::local_dir(dir)

  expect_identical(
    capture_messages(set_here()),
    paste0(
      "File .here already exists in ", normalizePath(dir), ". ",
      "To use it in this session, call `here::i_am(\".here\")`.\n"
    )
  )
  expect_identical(
    capture_messages(set_here("sub")),
    paste0(
      "File .here already exists in ", normalizePath(sub), ". ",
      "To use it, start a new R session in that directory, ",
      "or call `setwd(", encodeString(normalizePath(sub, winslash = "/"), quote = "\""), ")` ",
      "and then `here::i_am(\".here\")` in this session.\n"
    )
  )
})

test_that("set_here() prints a setwd() call that works for a path with a quote", {
  skip_if_not_installed("withr")
  # Windows does not allow a double quote in a file name
  skip_on_os("windows")

  dir <- withr::local_tempdir()
  project <- file.path(dir, "my \"project\"")
  dir.create(project)
  # To reset later on
  local_here(tempdir())
  withr::local_dir(dir)

  msg <- capture_messages(set_here(project))
  expect_match(msg, "or call `setwd(", fixed = TRUE)
  call <- sub("^.*or call `(setwd\\(.*\\))` and then .*$", "\\1", msg)

  # Run the call as printed
  eval(parse(text = call))
  expect_identical(
    normalizePath(getwd(), winslash = "/"),
    normalizePath(project, winslash = "/")
  )

  expect_message(here::i_am(".here"), "starts at")
  expect_identical(
    normalizePath(here(), winslash = "/"),
    normalizePath(project, winslash = "/")
  )
})

test_that("set_here() is silent with `verbose = FALSE`", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  file_path <- file.path(normalizePath(dir), ".here")

  expect_silent(out <- withVisible(set_here(dir, verbose = FALSE)))
  expect_identical(out, list(value = file_path, visible = FALSE))
  expect_true(file.exists(file_path))

  # The file exists now
  expect_silent(out <- withVisible(set_here(dir, verbose = FALSE)))
  expect_identical(out, list(value = file_path, visible = FALSE))
})

test_that("set_here() does not change the project root", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  # To reset later on
  local_here(tempdir())
  withr::local_dir(dir)
  root <- here()

  suppressMessages(set_here())
  expect_identical(here(), root)
})
