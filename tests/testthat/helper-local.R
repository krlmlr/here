# Copies the demo project to a temporary directory, makes it the project root, and returns its path.
# A test that does not look at the root that the lookup finds, for example because it calls `i_am()`,
# passes `root_matters = FALSE`.
local_project <- function(..., root_matters = TRUE, .env = parent.frame()) {
  skip_if_not_installed("withr")

  path <- tempfile()
  dir.create(path)
  withr::defer(unlink(path, recursive = TRUE), .env)

  demo_path <- system.file("demo-project", package = "here")
  demo_files <- dir(demo_path, full.names = TRUE)
  file.copy(demo_files, path, recursive = TRUE)

  local_here(path, root_matters = root_matters, .env = .env)

  path
}

# Determines the project root from `path`, as at load time, and restores the previous one at the end of the test.
# With `root_matters = TRUE`, it skips the test if the environment has decided the root, see below.
local_here <- function(path, ..., root_matters = TRUE, .env = parent.frame()) {
  old_root <- .root_env$root
  do_refresh_here(path)
  withr::defer(.root_env$root <- old_root, envir = .env)

  if (root_matters) {
    skip_if_marker_above_fixtures(path)
  }

  invisible()
}

# Skips the test if a marker in the temporary directory or above it has decided the root for `path`.
# A `.here` file there wins over every fixture without one, any other marker over a fixture without a marker.
# This applies to a `path` below the temporary directory, where the fixtures are.
# With the temporary directory itself as `path`, a test moves the root away and does not look at the result.
#
# The condition must depend on the environment only: the root is the temporary directory or one of its parents,
# and that directory really contains a marker.
# It must never look at where the root is relative to the fixture.
# A root that is elsewhere, or in a parent without a marker, is a failure of the code under test,
# and the test must run and fail.
skip_if_marker_above_fixtures <- function(path) {
  normalize <- function(x) sub("/+$", "", normalizePath(x, winslash = "/"))
  is_below <- function(x, dir) startsWith(x, paste0(dir, "/"))

  tmp <- normalize(tempdir())
  root <- normalize(here())
  if (!is_below(normalize(path), tmp) || !(root == tmp || is_below(tmp, root))) {
    return(invisible())
  }

  # Asked from rprojroot, not from the code under test
  has_marker <- function(testfun) {
    isTRUE(suppressWarnings(tryCatch(testfun(here()), error = function(e) FALSE)))
  }
  if (!any(vapply(c(is_here$testfun, .root_env$root$crit$testfun), has_marker, logical(1)))) {
    return(invisible())
  }

  skip(paste0("A root marker in the temporary directory or above it decides, the project root is ", here()))
}

# Creates a temporary directory with the given files and directories below it, and returns its normalized path.
# A path that ends in a slash is a directory, every other path is a file, created with the directories above it.
# An `.Rproj` file gets the first line that the criterion for RStudio projects looks for, all other files are empty.
local_tree <- function(paths, .env = parent.frame()) {
  skip_if_not_installed("withr")

  root <- tempfile("tree")
  dir.create(root)
  withr::defer(unlink(root, recursive = TRUE), .env)

  for (path in paths) {
    full_path <- file.path(root, path)
    if (grepl("/$", path)) {
      dir.create(full_path, recursive = TRUE, showWarnings = FALSE)
    } else {
      dir.create(dirname(full_path), recursive = TRUE, showWarnings = FALSE)
      writeLines(if (grepl("[.]Rproj$", path)) "Version: 1.0" else character(), full_path)
    }
  }

  normalizePath(root, winslash = "/")
}

# The text of the message that `library(here)` shows, or `NULL` if it shows none.
startup_message <- function() {
  # `load_all()` does not make the hooks of the package available to the helpers.
  on_attach <- get(".onAttach", asNamespace("here"))

  tryCatch(
    {
      on_attach(NULL, "here")
      NULL
    },
    packageStartupMessage = function(cnd) conditionMessage(cnd)
  )
}
