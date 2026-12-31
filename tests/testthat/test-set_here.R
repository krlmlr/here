test_that("set_here() creates file", {
  path <- local_project()

  expect_message(set_here(path = path), "[Cc]reated file")
  expect_true(file.exists(file.path(path, ".here")))
  expect_message(set_here(path = path), "already exists")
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
      "Created file .here in ", normalizePath(dir), " . ",
      "To use it, start a new R session in that directory, ",
      "or call `here::i_am(\".here\")` in this session.\n"
    )
  )
  expect_identical(file.size(file.path(dir, ".here")), 0)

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
      "Created file .here in ", normalizePath(dir), " . ",
      "To use it, start a new R session in that directory, ",
      "or call `here::i_am(\".here\")` in this session.\n"
    )
  )

  expect_message(here::i_am(".here"), "starts at")
  expect_identical(
    normalizePath(here(), winslash = "/"),
    normalizePath(dir, winslash = "/")
  )
})

test_that("set_here() looks past other markers when it chooses the hint", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  sub <- file.path(dir, "sub")
  dir.create(file.path(sub, ".git"), recursive = TRUE)
  # To reset later on
  local_here(tempdir())
  withr::local_dir(sub)

  # `here::i_am(".here")` looks for a `.here` file only, the `.git` directory does not stop it
  expect_identical(
    capture_messages(set_here("..")),
    paste0(
      "Created file .here in ", normalizePath(dir), " . ",
      "To use it, start a new R session in that directory, ",
      "or call `here::i_am(\".here\")` in this session.\n"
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
      "Created file .here in ", normalizePath(sub), " . ",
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
      "Created file .here in ", normalizePath(other), " . ",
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
      "Created file .here in ", normalizePath(dir), " . ",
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
      "File .here already exists in ", normalizePath(dir), " . ",
      "To use it, start a new R session in that directory, ",
      "or call `here::i_am(\".here\")` in this session.\n"
    )
  )
  expect_identical(
    capture_messages(set_here("sub")),
    paste0(
      "File .here already exists in ", normalizePath(sub), " . ",
      "To use it, start a new R session in that directory, ",
      "or call `setwd(", encodeString(normalizePath(sub, winslash = "/"), quote = "\""), ")` ",
      "and then `here::i_am(\".here\")` in this session.\n"
    )
  )
})

test_that("set_here() says that the directory is the project root already, without a marker", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  # No marker: the project root is the directory where the search starts
  local_here(dir)
  skip_if_not(
    identical(normalizePath(here(), winslash = "/"), normalizePath(dir, winslash = "/")),
    "A marker above the temporary directory"
  )
  withr::local_dir(dir)

  expect_identical(
    capture_messages(set_here()),
    paste0(
      "Created file .here in ", normalizePath(dir), " . ",
      "This directory is already the project root of this session.\n"
    )
  )
  expect_identical(
    capture_messages(set_here()),
    paste0(
      "File .here already exists in ", normalizePath(dir), " . ",
      "This directory is already the project root of this session.\n"
    )
  )
})

test_that("set_here() says that the directory is the project root already, with a .here file", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  sub <- file.path(dir, "sub")
  dir.create(sub)
  writeLines(character(), file.path(dir, ".here"))
  # A session that started below the directory with the file
  local_here(sub)
  withr::local_dir(sub)

  expect_identical(
    capture_messages(set_here("..")),
    paste0(
      "File .here already exists in ", normalizePath(dir), " . ",
      "This directory is already the project root of this session.\n"
    )
  )
})

test_that("set_here() says that the directory is the project root already, with another marker", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  other <- withr::local_tempdir()
  dir.create(file.path(dir, ".git"))
  local_here(dir)
  # The working directory does not matter
  withr::local_dir(other)

  expect_identical(
    capture_messages(set_here(dir)),
    paste0(
      "Created file .here in ", normalizePath(dir), " . ",
      "This directory is already the project root of this session.\n"
    )
  )
})

test_that("set_here() says that the directory is the project root already, after i_am()", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  writeLines("1", file.path(dir, "script.R"))
  # To reset later on
  local_here(tempdir())
  withr::local_dir(dir)
  expect_message(here::i_am("script.R"), "starts at")

  expect_identical(
    capture_messages(set_here()),
    paste0(
      "Created file .here in ", normalizePath(dir), " . ",
      "This directory is already the project root of this session.\n"
    )
  )
})

test_that("set_here() gives the hint for a directory that is not the project root", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  sub <- file.path(dir, "sub")
  dir.create(sub)
  dir.create(file.path(dir, ".git"))
  local_here(dir)
  withr::local_dir(dir)

  # The project root is the working directory, the file goes below it
  expect_identical(
    capture_messages(set_here("sub")),
    paste0(
      "Created file .here in ", normalizePath(sub), " . ",
      "To use it, start a new R session in that directory, ",
      "or call `setwd(", encodeString(normalizePath(sub, winslash = "/"), quote = "\""), ")` ",
      "and then `here::i_am(\".here\")` in this session.\n"
    )
  )

  # The project root is below the directory of the file
  local_here(sub)
  withr::local_dir(sub)
  expect_identical(
    capture_messages(set_here("..")),
    paste0(
      "Created file .here in ", normalizePath(dir), " . ",
      "To use it, start a new R session in that directory, ",
      "or call `setwd(", encodeString(normalizePath(dir, winslash = "/"), quote = "\""), ")` ",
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
  expect_identical(file.size(file_path), 0)

  # The file exists now
  expect_silent(out <- withVisible(set_here(dir, verbose = FALSE)))
  expect_identical(out, list(value = file_path, visible = FALSE))
})

test_that("set_here() fails if .here is a directory", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  sub <- file.path(dir, "sub")
  dir.create(file.path(sub, ".here"), recursive = TRUE)
  # To reset later on
  local_here(tempdir())
  withr::local_dir(sub)

  msg <- paste0(
    ".here in ", normalizePath(sub), " is a directory, not a file.\n",
    "Remove or rename it, and try again."
  )
  expect_error(set_here(), msg, fixed = TRUE)
  expect_error(set_here(verbose = FALSE), msg, fixed = TRUE)
  withr::local_dir(dir)
  expect_error(set_here("sub"), msg, fixed = TRUE)

  # Nothing is written
  expect_true(dir.exists(file.path(sub, ".here")))
  expect_identical(list.files(sub, all.files = TRUE, no.. = TRUE), ".here")
  expect_identical(list.files(file.path(sub, ".here"), all.files = TRUE, no.. = TRUE), character())

  # A directory is not a marker, `here::i_am(".here")` looks for a file.
  # A `.here` file above the temporary directory would make the call succeed.
  # Without a marker above, the project root is the directory where the search starts.
  local_here(sub)
  skip_if_not(
    identical(normalizePath(here(), winslash = "/"), normalizePath(sub, winslash = "/")),
    "A marker above the temporary directory"
  )
  withr::local_dir(sub)
  expect_error(here::i_am(".here"), "Could not find associated project")
})

test_that("set_here() messages for the working directory", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  # To reset later on
  local_here(tempdir())
  withr::local_dir(dir)

  expect_snapshot(transform = scrub_dir(dir), {
    set_here()
    set_here()
  })
  expect_identical(file.size(file.path(dir, ".here")), 0)
})

test_that("set_here() messages for another directory", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  other <- withr::local_tempdir()
  # To reset later on
  local_here(tempdir())
  withr::local_dir(dir)

  expect_snapshot(transform = scrub_dir(other), {
    set_here(other)
    set_here(other)
  })
  expect_identical(file.size(file.path(other, ".here")), 0)
})

test_that("set_here() messages for the project root of this session", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  dir.create(file.path(dir, ".git"))
  local_here(dir)
  withr::local_dir(dir)

  expect_snapshot(transform = scrub_dir(dir), {
    set_here()
    set_here()
  })
  expect_identical(file.size(file.path(dir, ".here")), 0)
})

test_that("set_here() message for a .here directory", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  dir.create(file.path(dir, ".here"))
  withr::local_dir(dir)

  expect_snapshot(error = TRUE, transform = scrub_dir(dir), {
    set_here()
  })
  expect_true(dir.exists(file.path(dir, ".here")))
})

test_that("set_here() prints nothing with `verbose = FALSE`", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  withr::local_dir(dir)

  # Nothing is printed, the transform is there in case that changes
  expect_snapshot(transform = scrub_dir(dir), {
    set_here(verbose = FALSE)
    set_here(verbose = FALSE)
  })
  expect_identical(file.size(file.path(dir, ".here")), 0)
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

test_that("set_here() fails if path does not exist", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  withr::local_dir(dir)

  msg <- "`path` is not an existing directory: \"no-such-directory\""
  expect_no_warning(expect_error(set_here("no-such-directory"), msg, fixed = TRUE))
  expect_no_warning(expect_error(set_here("no-such-directory", verbose = FALSE), msg, fixed = TRUE))
  expect_identical(list.files(dir, all.files = TRUE, no.. = TRUE), character())
})

test_that("set_here() fails if path is a file", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  withr::local_dir(dir)
  writeLines("1", "file.txt")

  msg <- "`path` is not an existing directory: \"file.txt\""
  expect_no_warning(expect_error(set_here("file.txt"), msg, fixed = TRUE))
  expect_identical(list.files(dir, all.files = TRUE, no.. = TRUE), "file.txt")
  expect_identical(readLines("file.txt"), "1")
})

test_that("set_here() rejects an empty path", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  withr::local_dir(dir)

  # Only the check is called: if it let `""` pass, `set_here("")` would write into the root of the file system.
  # The other tests show that `set_here()` runs the check before it writes.
  expect_no_warning(expect_error(check_dir_path(""), "`path` is not an existing directory: \"\"", fixed = TRUE))
  expect_identical(list.files(dir, all.files = TRUE, no.. = TRUE), character())
})

test_that("set_here() fails if path is not a single string", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  dir.create(file.path(dir, "sub"))
  withr::local_dir(dir)

  msg <- "`path` must be a character vector of length one and not `NA`."
  for (path in list(NA_character_, NULL, character(), c(".", "sub"), 1)) {
    expect_no_warning(expect_error(set_here(path), msg, fixed = TRUE))
  }
  expect_identical(list.files(dir, all.files = TRUE, recursive = TRUE, include.dirs = TRUE, no.. = TRUE), "sub")
})

test_that("set_here() messages for an invalid path", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  withr::local_dir(dir)

  expect_snapshot(error = TRUE, transform = scrub_dir(dir), {
    set_here("no-such-directory")
  })
  expect_snapshot(error = TRUE, transform = scrub_dir(dir), {
    set_here(NA_character_)
  })
  expect_identical(list.files(dir, all.files = TRUE, no.. = TRUE), character())
})

test_that("set_here() accepts relative and absolute paths, with and without a trailing slash", {
  skip_if_not_installed("withr")

  dir <- withr::local_tempdir()
  sub <- file.path(dir, "sub")
  dir.create(sub)
  withr::local_dir(dir)
  file_path <- file.path(normalizePath(sub), ".here")

  for (path in c("sub", "sub/", normalizePath(sub), paste0(normalizePath(sub, winslash = "/"), "/"))) {
    expect_identical(set_here(path, verbose = FALSE), file_path)
    expect_true(file.exists(file_path))
    unlink(file_path)
  }
})

test_that("set_here() accepts a symbolic link to a directory", {
  skip_if_not_installed("withr")
  skip_on_os("windows")

  dir <- withr::local_tempdir()
  sub <- file.path(dir, "sub")
  dir.create(sub)
  withr::local_dir(dir)
  skip_if_not(file.symlink("sub", "link"), "Symbolic links")

  expect_identical(set_here("link", verbose = FALSE), file.path(normalizePath(sub), ".here"))
  expect_true(file.exists(file.path(sub, ".here")))
})
