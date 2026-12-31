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
      "or create a `.here` file in that directory",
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
      "or create a `.here` file in that directory",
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
      "or create a `.here` file in that directory",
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
  expect_null(.root_env$root$overridden)
  expect_null(format_overridden())
})

test_that("the reason and the note stay when the nearer marker is removed", {
  root <- local_tree(c(".here", "website/_quarto.yml"))
  local_here(file.path(root, "website"))

  expect_identical(.root_env$root$reason, "contains a file '.here'")
  expect_identical(
    .root_env$root$overridden,
    list(dir = file.path(root, "website"), desc = "contains a file '_quarto.yml'")
  )
  dr <- format_dr_here(show_reason = TRUE)
  startup <- startup_message()
  expect_match(dr, "takes precedence", fixed = TRUE)
  expect_match(startup, "takes precedence", fixed = TRUE)

  unlink(file.path(root, "website", "_quarto.yml"))

  expect_identical(here(), root)
  expect_identical(format_dr_here(show_reason = TRUE), dr)
  expect_identical(startup_message(), startup)
})

test_that("the note on a `.here` file names the marker that the nearer directory had", {
  root <- local_tree(c(".here", "website/_quarto.yml"))
  local_here(file.path(root, "website"))

  note <- paste0(
    "\n- The '.here' file in this directory takes precedence over ", root, "/website, ",
    "which contains a file '_quarto.yml'"
  )
  expect_identical(format_overridden(), note)

  # Another marker replaces it, one that comes earlier in the list
  unlink(file.path(root, "website", "_quarto.yml"))
  writeLines("Version: 1.0", file.path(root, "website", "website.Rproj"))
  expect_identical(format_overridden(), note)
})

test_that("the note on a `.here` file names the first of several markers of the nearer directory", {
  root <- local_tree(c(".here", "website/_quarto.yml", "website/.git/"))
  local_here(file.path(root, "website"))

  note <- paste0(
    "\n- The '.here' file in this directory takes precedence over ", root, "/website, ",
    "which contains a file '_quarto.yml'"
  )
  expect_identical(.root_env$root$overridden$desc, "contains a file '_quarto.yml'")
  expect_identical(format_overridden(), note)

  # A marker that comes earlier in the list is added after the root was determined
  writeLines("Version: 1.0", file.path(root, "website", "website.Rproj"))
  expect_identical(format_overridden(), note)
})

test_that("the note on a `.here` file stays when the nearer directory gets its own `.here` file", {
  root <- local_tree(c(".here", "website/_quarto.yml"))
  local_here(file.path(root, "website"))

  dr <- format_dr_here(show_reason = TRUE)
  startup <- startup_message()
  expect_match(dr, "takes precedence", fixed = TRUE)

  # The root is remembered, the new file decides in a new session
  file.create(file.path(root, "website", ".here"))

  expect_identical(here(), root)
  expect_identical(format_dr_here(show_reason = TRUE), dr)
  expect_identical(startup_message(), startup)
})

test_that("the reason and the note stay when the `.here` file is deleted", {
  root <- local_tree(c(".here", ".git/", "website/_quarto.yml"))
  local_here(file.path(root, "website"))

  dr <- format_dr_here(show_reason = TRUE)
  startup <- startup_message()
  expect_match(dr, "contains a file '.here'", fixed = TRUE)
  expect_match(dr, "takes precedence", fixed = TRUE)

  # Another marker of the root is still there
  unlink(file.path(root, ".here"))
  expect_identical(here(), root)
  expect_identical(format_dr_here(show_reason = TRUE), dr)
  expect_identical(startup_message(), startup)

  # No marker is left
  unlink(file.path(root, ".git"), recursive = TRUE)
  unlink(file.path(root, "website", "_quarto.yml"))
  expect_identical(format_dr_here(show_reason = TRUE), dr)
  expect_identical(startup_message(), startup)
})

test_that("the reason stays when the marker of the root is deleted", {
  root <- local_tree("website/_quarto.yml")
  local_here(file.path(root, "website"))

  dr <- format_dr_here(show_reason = TRUE)
  expect_match(dr, "\n- This directory contains a file '_quarto.yml'\n", fixed = TRUE)

  unlink(file.path(root, "website", "_quarto.yml"))

  expect_identical(format_dr_here(show_reason = TRUE), dr)
})

test_that("a missing marker stays the reason when a marker is created later", {
  root <- local_tree("project/")
  local_here(file.path(root, "project"))

  dr <- format_dr_here(show_reason = TRUE)
  expect_match(dr, "do not satisfy any of the following criteria", fixed = TRUE)

  file.create(file.path(root, "project", ".here"))

  expect_identical(format_dr_here(show_reason = TRUE), dr)
})

test_that("the messages do not look at the files", {
  root <- local_tree(c(".here", "website/_quarto.yml"))
  local_here(file.path(root, "website"))

  dr <- format_dr_here(show_reason = TRUE)
  startup <- startup_message()

  # Every criterion fails when asked, and the directories are gone
  fail <- function(path) stop("The files must not be looked at.")
  .root_env$root$crit$testfun <- rep(list(fail), length(.root_env$root$crit$testfun))
  failing_is_here <- is_here
  failing_is_here$testfun <- list(fail)
  local_mocked_bindings(
    get_root_desc = function(...) stop("The files must not be looked at."),
    is_here = failing_is_here
  )
  unlink(root, recursive = TRUE)

  expect_identical(format_dr_here(show_reason = TRUE), dr)
  expect_identical(startup_message(), startup)
})

test_that("the root is found even if the description of its marker fails", {
  root <- local_tree(c(".here", "website/_quarto.yml"))
  local_mocked_bindings(get_root_desc = function(...) {
    warning("cannot open file")
    stop("cannot open the connection")
  })

  expect_no_warning(local_here(file.path(root, "website"), .env = environment()))

  expect_identical(here(), root)
  expect_null(.root_env$root$reason)
  expect_null(.root_env$root$overridden)
})

test_that("recording the reason adds no warnings from reading the markers", {
  root <- local_tree(c(".here", "pkg/"))
  # Without a final newline, reading the file gives a warning
  cat("Package: pkg", file = file.path(root, "pkg", "DESCRIPTION"))
  pkg <- file.path(root, "pkg")

  count_warnings <- function(code) {
    n <- 0L
    withCallingHandlers(code, warning = function(w) {
      n <<- n + 1L
      invokeRestart("muffleWarning")
    })
    n
  }
  from_search <- count_warnings(.root_env$root$crit$make_fix_file(path = pkg))
  expect_gt(from_search, 0L)
  expect_identical(count_warnings(local_here(pkg, .env = environment())), from_search)

  expect_no_warning(dr <- format_dr_here(show_reason = TRUE))
  expect_match(
    dr,
    paste0(
      "takes precedence over ", pkg, ", which contains a file 'DESCRIPTION' with contents matching '^Package: '"
    ),
    fixed = TRUE
  )
  expect_no_warning(startup_message())
})

test_that("the nearest marker wins without a `.here` file", {
  root <- local_tree(c(".git/", "website/_quarto.yml", "website/posts/"))
  local_here(file.path(root, "website", "posts"))

  expect_identical(here(), file.path(root, "website"))
  expect_null(.root_env$root$overridden)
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

test_that("the reason names the first of several markers of the root", {
  root <- local_tree(c("website/_quarto.yml", "website/.git/"))
  local_here(file.path(root, "website"))

  expect_identical(here(), file.path(root, "website"))
  expect_identical(.root_env$root$reason, "contains a file '_quarto.yml'")
  expect_identical(format_reason(), "contains a file '_quarto.yml'")
})

test_that("a `.here` file next to another marker gives no note", {
  root <- local_tree(c("project/.here", "project/.git/", "project/project.Rproj", "project/R/"))
  local_here(file.path(root, "project", "R"))

  expect_identical(here(), file.path(root, "project"))
  expect_null(.root_env$root$overridden)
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
  expect_null(.root_env$root$overridden)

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
      "or create a `.here` file in that directory",
      "\n- Initial working directory: ", getwd(),
      "\n- Current working directory: ", getwd()
    )
  )
})

test_that("a `.here` file below the start path is not used", {
  root <- local_tree(c(".git/", "project/sub/.here"))
  local_here(file.path(root, "project"))

  expect_identical(here(), root)
  expect_null(.root_env$root$overridden)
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
  expect_null(.root_env$root$overridden)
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
