local_project <- function(..., .env = parent.frame()) {
  skip_if_not_installed("withr")

  path <- tempfile()
  dir.create(path)

  demo_path <- system.file("demo-project", package = "here")
  demo_files <- dir(demo_path, full.names = TRUE)
  file.copy(demo_files, path, recursive = TRUE)

  local_here(path, .env = .env)

  withr::defer(unlink(path, recursive = TRUE), .env)
  path
}

local_here <- function(path, ..., .env = parent.frame()) {
  old_root <- .root_env$root
  do_refresh_here(path)
  withr::defer(.root_env$root <- old_root, envir = .env)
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
