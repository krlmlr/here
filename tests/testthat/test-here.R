test_that("here() finds files", {
  local_project()

  expect_true(file.exists(here("analysis/report.Rmd")))
})

test_that("local_here() restores the project root", {
  skip_if_not_installed("withr")

  old_root <- .root_env$root
  path <- withr::local_tempdir()

  local({
    local_here(path)
    expect_equal(normalizePath(here()), normalizePath(path))
  })

  expect_type(.root_env$root, "list")
  expect_identical(.root_env$root, old_root)
  expect_equal(here(), old_root$f())
})

test_that("a `.here` file takes precedence over a nearer RStudio project", {
  root <- local_tree(c(".here", "project/project.Rproj", "project/analysis/"))
  local_here(file.path(root, "project", "analysis"))

  expect_identical(here(), root)
  expect_identical(here("project", "analysis"), file.path(root, "project", "analysis"))
  expect_identical(
    format_dr_here(show_reason = TRUE),
    paste0(
      "here() starts at ", root, ".",
      "\n- This directory contains a file '.here'",
      "\n- The '.here' file in this directory takes precedence over ", root, "/project, ",
      "which contains a file matching '[.]Rproj$' with contents matching '^Version: ' in the first line",
      "\n! To use that directory as the project root, call `here::i_am()` in your scripts and reports, ",
      "or use `set_here()` to create a `.here` file in it",
      "\n- Initial working directory: ", getwd(),
      "\n- Current working directory: ", getwd()
    )
  )
  expect_identical(format_dr_here(show_reason = FALSE), paste0("here() starts at ", root))
})

test_that("a `.here` file takes precedence over a nearer Quarto project", {
  root <- local_tree(c(".here", ".git/", "website/_quarto.yml"))
  local_here(file.path(root, "website"))

  expect_identical(here(), root)
  expect_identical(
    format_dr_here(show_reason = TRUE),
    paste0(
      "here() starts at ", root, ".",
      "\n- This directory contains a file '.here'",
      "\n- The '.here' file in this directory takes precedence over ", root, "/website, ",
      "which contains a file '_quarto.yml'",
      "\n! To use that directory as the project root, call `here::i_am()` in your scripts and reports, ",
      "or use `set_here()` to create a `.here` file in it",
      "\n- Initial working directory: ", getwd(),
      "\n- Current working directory: ", getwd()
    )
  )
})

test_that("a `.here` file takes precedence over a nearer Git repository", {
  # The `.here` file is two levels above the repository
  root <- local_tree(c(".here", "work/repo/.git/", "work/repo/R/"))
  local_here(file.path(root, "work", "repo", "R"))

  expect_identical(here(), root)
  expect_identical(
    format_dr_here(show_reason = TRUE),
    paste0(
      "here() starts at ", root, ".",
      "\n- This directory contains a file '.here'",
      "\n- The '.here' file in this directory takes precedence over ", root, "/work/repo, ",
      "which contains a directory '.git'",
      "\n! To use that directory as the project root, call `here::i_am()` in your scripts and reports, ",
      "or use `set_here()` to create a `.here` file in it",
      "\n- Initial working directory: ", getwd(),
      "\n- Current working directory: ", getwd()
    )
  )
})

test_that("a `.here` file decides if the criterion finds no marker at all", {
  old_root <- .root_env$root
  withr::defer(.root_env$root <- old_root)
  # As after `i_am()`, the criterion does not list the `.here` file, and no directory has its marker
  set_root_crit(has_file("a-marker-that-no-directory-has"))

  root <- local_tree(c(".here", "project/"))
  local_here(file.path(root, "project"))

  expect_identical(here(), root)
  expect_null(.root_env$root$overridden_dir)
  expect_null(format_overridden())
})

test_that("the note on a `.here` file is dropped when the nearer directory has no marker left", {
  root <- local_tree(c(".here", "website/_quarto.yml"))
  local_here(file.path(root, "website"))

  expect_match(format_dr_here(show_reason = TRUE), "takes precedence", fixed = TRUE)
  expect_match(startup_message(), "takes precedence", fixed = TRUE)

  unlink(file.path(root, "website", "_quarto.yml"))

  expect_identical(here(), root)
  expect_identical(
    format_dr_here(show_reason = TRUE),
    paste0(
      "here() starts at ", root, ".",
      "\n- This directory contains a file '.here'",
      "\n- Initial working directory: ", getwd(),
      "\n- Current working directory: ", getwd()
    )
  )
  expect_identical(startup_message(), paste0("here() starts at ", root, "\n"))
})

test_that("the note on a `.here` file names the marker that the nearer directory has now", {
  root <- local_tree(c(".here", "website/_quarto.yml"))
  local_here(file.path(root, "website"))

  note <- function(desc) {
    paste0("\n- The '.here' file in this directory takes precedence over ", root, "/website, which ", desc)
  }
  expect_identical(format_overridden(), note("contains a file '_quarto.yml'"))

  # A second marker that comes later in the list
  dir.create(file.path(root, "website", ".git"))
  expect_identical(format_overridden(), note("contains a file '_quarto.yml'"))

  # The marker is replaced by the other one
  unlink(file.path(root, "website", "_quarto.yml"))
  expect_identical(format_overridden(), note("contains a directory '.git'"))
  expect_identical(
    format_dr_here(show_reason = TRUE),
    paste0(
      "here() starts at ", root, ".",
      "\n- This directory contains a file '.here'",
      note("contains a directory '.git'"),
      "\n! To use that directory as the project root, call `here::i_am()` in your scripts and reports, ",
      "or use `set_here()` to create a `.here` file in it",
      "\n- Initial working directory: ", getwd(),
      "\n- Current working directory: ", getwd()
    )
  )
  expect_identical(startup_message(), paste0("here() starts at ", root, note("contains a directory '.git'"), "\n"))

  # A second marker that comes earlier in the list
  writeLines("Version: 1.0", file.path(root, "website", "website.Rproj"))
  expect_identical(
    format_overridden(),
    note("contains a file matching '[.]Rproj$' with contents matching '^Version: ' in the first line")
  )
})

test_that("the note on a `.here` file is dropped when the nearer directory gets its own `.here` file", {
  root <- local_tree(c(".here", "website/_quarto.yml"))
  local_here(file.path(root, "website"))

  expect_match(format_dr_here(show_reason = TRUE), "takes precedence", fixed = TRUE)

  # The root is remembered, the new file decides in a new session
  file.create(file.path(root, "website", ".here"))

  expect_identical(here(), root)
  expect_null(format_overridden())
  expect_identical(startup_message(), paste0("here() starts at ", root, "\n"))
})

test_that("the note on a `.here` file is dropped when the `.here` file is deleted", {
  root <- local_tree(c(".here", "website/_quarto.yml"))
  local_here(file.path(root, "website"))

  expect_match(format_dr_here(show_reason = TRUE), "takes precedence", fixed = TRUE)
  expect_match(startup_message(), "takes precedence", fixed = TRUE)

  # The root is remembered, the reason is not
  without_marker <- paste0(
    "here() starts at ", root, ".",
    "\n- This directory and its parents do not satisfy any of the following criteria:\n",
    format_root_criteria_items(indent = 2),
    "\n! Call `here::i_am()` in your scripts and reports, or use `set_here()` to create a `.here` file",
    "\n- Initial working directory: ", getwd(),
    "\n- Current working directory: ", getwd()
  )

  # The nearer marker is still there
  unlink(file.path(root, ".here"))
  expect_identical(here(), root)
  expect_identical(format_dr_here(show_reason = TRUE), without_marker)
  expect_identical(startup_message(), paste0("here() starts at ", root, "\n"))

  # The nearer marker is deleted as well
  unlink(file.path(root, "website", "_quarto.yml"))
  expect_identical(format_dr_here(show_reason = TRUE), without_marker)
  expect_identical(startup_message(), paste0("here() starts at ", root, "\n"))
})

test_that("the note on a `.here` file is dropped when the `.here` file is deleted next to another marker", {
  root <- local_tree(c(".here", ".git/", "website/_quarto.yml"))
  local_here(file.path(root, "website"))

  expect_match(format_dr_here(show_reason = TRUE), "takes precedence", fixed = TRUE)
  expect_match(startup_message(), "takes precedence", fixed = TRUE)

  unlink(file.path(root, ".here"))

  # The root is remembered, and the reason names the marker that is left
  expect_identical(here(), root)
  expect_identical(
    format_dr_here(show_reason = TRUE),
    paste0(
      "here() starts at ", root, ".",
      "\n- This directory contains a directory '.git'",
      "\n- Initial working directory: ", getwd(),
      "\n- Current working directory: ", getwd()
    )
  )
  expect_identical(startup_message(), paste0("here() starts at ", root, "\n"))
})

test_that("the note on a `.here` file adds no warnings from reading the nearer marker", {
  root <- local_tree(c(".here", "pkg/"))
  # Without a final newline, reading the file gives a warning
  cat("Package: pkg", file = file.path(root, "pkg", "DESCRIPTION"))
  suppressWarnings(local_here(file.path(root, "pkg"), .env = environment()))
  expect_warning(
    get_root_desc(.root_env$root$crit, file.path(root, "pkg")),
    "incomplete final line",
    fixed = TRUE
  )

  expect_no_warning(note <- format_overridden())
  expect_identical(
    note,
    paste0(
      "\n- The '.here' file in this directory takes precedence over ", root, "/pkg, ",
      "which contains a file 'DESCRIPTION' with contents matching '^Package: '"
    )
  )
  expect_no_warning(startup_message())
})

test_that("the nearest marker wins without a `.here` file", {
  root <- local_tree(c(".git/", "website/_quarto.yml", "website/posts/"))
  local_here(file.path(root, "website", "posts"))

  expect_identical(here(), file.path(root, "website"))
  expect_null(.root_env$root$overridden_dir)
  expect_identical(
    format_dr_here(show_reason = TRUE),
    paste0(
      "here() starts at ", root, "/website.",
      "\n- This directory contains a file '_quarto.yml'",
      "\n- Initial working directory: ", getwd(),
      "\n- Current working directory: ", getwd()
    )
  )
  expect_identical(format_dr_here(show_reason = FALSE), paste0("here() starts at ", root, "/website"))
})

test_that("a `.here` file next to another marker gives no note", {
  root <- local_tree(c("project/.here", "project/.git/", "project/project.Rproj", "project/R/"))
  local_here(file.path(root, "project", "R"))

  expect_identical(here(), file.path(root, "project"))
  expect_null(.root_env$root$overridden_dir)
  expect_identical(
    format_dr_here(show_reason = TRUE),
    paste0(
      "here() starts at ", root, "/project.",
      "\n- This directory contains a file '.here'",
      "\n- Initial working directory: ", getwd(),
      "\n- Current working directory: ", getwd()
    )
  )
})

test_that("the nearer of two `.here` files wins", {
  root <- local_tree(c(".here", "inner/.here", "inner/website/_quarto.yml"))

  # Without a nearer marker
  local_here(file.path(root, "inner"))
  expect_identical(here(), file.path(root, "inner"))
  expect_null(.root_env$root$overridden_dir)

  # With a nearer marker
  local_here(file.path(root, "inner", "website"))
  expect_identical(here(), file.path(root, "inner"))
  expect_identical(
    format_dr_here(show_reason = TRUE),
    paste0(
      "here() starts at ", root, "/inner.",
      "\n- This directory contains a file '.here'",
      "\n- The '.here' file in this directory takes precedence over ", root, "/inner/website, ",
      "which contains a file '_quarto.yml'",
      "\n! To use that directory as the project root, call `here::i_am()` in your scripts and reports, ",
      "or use `set_here()` to create a `.here` file in it",
      "\n- Initial working directory: ", getwd(),
      "\n- Current working directory: ", getwd()
    )
  )
})

test_that("a `.here` file below the start path is not used", {
  root <- local_tree(c(".git/", "project/sub/.here"))
  local_here(file.path(root, "project"))

  expect_identical(here(), root)
  expect_null(.root_env$root$overridden_dir)
  expect_identical(
    format_dr_here(show_reason = TRUE),
    paste0(
      "here() starts at ", root, ".",
      "\n- This directory contains a directory '.git'",
      "\n- Initial working directory: ", getwd(),
      "\n- Current working directory: ", getwd()
    )
  )
})

test_that("the start path is the root without a marker", {
  root <- local_tree("project/")
  local_here(file.path(root, "project"))

  expect_identical(here(), file.path(root, "project"))
  expect_null(.root_env$root$overridden_dir)
  expect_identical(
    format_dr_here(show_reason = TRUE),
    paste0(
      "here() starts at ", root, "/project.",
      "\n- This directory and its parents do not satisfy any of the following criteria:\n",
      format_root_criteria_items(indent = 2),
      "\n! Call `here::i_am()` in your scripts and reports, or use `set_here()` to create a `.here` file",
      "\n- Initial working directory: ", getwd(),
      "\n- Current working directory: ", getwd()
    )
  )
})
