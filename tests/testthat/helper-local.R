# Copies the demo project to a temporary directory, makes it the project root, and returns its path.
local_project <- function(..., .env = parent.frame()) {
  skip_if_not_installed("withr")

  path <- tempfile()
  dir.create(path)
  withr::defer(unlink(path, recursive = TRUE), .env)

  demo_path <- system.file("demo-project", package = "here")
  demo_files <- dir(demo_path, full.names = TRUE)
  file.copy(demo_files, path, recursive = TRUE)

  local_here(path, .env = .env)

  path
}

# Determines the project root from `path`, as at load time, and restores the previous one at the end of the test.
# Skips the test if `path` is below the temporary directory, as the files of the fixtures are, and the root is not.
# The root then comes from a marker above the temporary directory, which is not what a test with a fixture is about:
# a `.here` file there wins over every fixture without one, any other marker over a fixture without a marker.
# With the temporary directory itself as `path`, a test moves the root away from a project and does not look at the result.
local_here <- function(path, ..., .env = parent.frame()) {
  old_root <- .root_env$root
  do_refresh_here(path)
  withr::defer(.root_env$root <- old_root, envir = .env)

  tmp <- paste0(normalizePath(tempdir(), winslash = "/"), "/")
  path <- normalizePath(path, winslash = "/")
  if (startsWith(path, tmp) && !startsWith(here(), tmp)) {
    skip(paste0("A root marker above the temporary directory decides, the project root is ", here()))
  }

  invisible()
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
