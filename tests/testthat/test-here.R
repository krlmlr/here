local_project()

test_that("here() finds files", {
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
      "\n- Initial working directory: ", getwd(),
      "\n- Current working directory: ", getwd()
    )
  )
})

test_that("the note on a `.here` file is dropped when the nearer marker is deleted", {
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
