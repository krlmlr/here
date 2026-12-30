#' Add a marker file to a project
#'
#' `set_here()` creates an empty file named `.here`, by default in the current directory.
#' This file is one of the markers by which here finds the project root.
#' Use it to mark the root of a project explicitly.
#'
#' When the package is loaded, here searches for a marker
#' and takes the directory that holds it as the project root.
#' The search starts in the working directory and walks up, and a `.here` file takes precedence over other markers.
#'
#' The search runs only once, and `set_here()` does not change the project root of the running session.
#' To use the file, start a new R session in its directory,
#' or call `here::i_am(".here")` there.
#'
#' Call [i_am()] at the top of a script or report to declare the root there instead,
#' whatever the markers say.
#' Call [dr_here()] to see which marker was used.
#'
#' @param path `[character(1)]`\cr
#'   Existing directory where to create `.here` file, defaults to the current directory.
#' @param verbose `[logical(1)]`\cr
#'   Verbose output, defaults to `TRUE`.
#' @return The absolute path of the `.here` file, a character scalar, invisibly.
#' @examples
#' # A temporary directory stands in for a project without a marker.
#' project <- tempfile("project")
#' dir.create(project)
#' old <- setwd(project)
#'
#' set_here()
#' list.files(all.files = TRUE, no.. = TRUE)
#'
#' # An existing file is kept.
#' set_here()
#'
#' # Cleanup
#' setwd(old)
#' unlink(project, recursive = TRUE)
#'
#' \dontrun{
#' # In the root directory of your project:
#' set_here()
#' }
#' @export
set_here <- function(path = ".", verbose = TRUE) {
  check_dir_path(path)
  path <- normalizePath(path)
  file_path <- file.path(path, ".here")

  # A directory does not mark the project root, the criterion looks for a file.
  if (dir.exists(file_path)) {
    stop(
      ".here in ", path, " is a directory, not a file.\n",
      "Remove or rename it, and try again.",
      call. = FALSE
    )
  }

  if (file.exists(file_path)) {
    if (verbose) {
      message("File .here already exists in ", path, " . ", set_here_hint(path))
    }
  } else {
    writeLines(character(), file_path)
    if (verbose) {
      message("Created file .here in ", path, " . ", set_here_hint(path))
    }
  }

  invisible(file_path)
}

# Runs before `normalizePath()`, which returns `""` for `""`: `file.path("", ".here")` is in the root of the file system.
check_dir_path <- function(path) {
  check_path_component(path, "`path`")
  if (!nzchar(path) || !dir.exists(path)) {
    stop("`path` is not an existing directory: ", encodeString(path, quote = "\""), call. = FALSE)
  }
}

set_here_hint <- function(path) {
  dir <- normalize_dir(path)

  if (identical(normalize_dir(here()), dir)) {
    return("This directory is already the project root of this session.")
  }

  # `here::i_am(".here")` finds the nearest `.here` file at or above the working directory.
  nearest <- tryCatch(find_root(is_here), error = function(e) NULL)
  if (!is.null(nearest) && identical(normalize_dir(nearest), dir)) {
    go_there <- ""
  } else {
    go_there <- paste0("`setwd(", encodeString(dir, quote = "\""), ")` and then ")
  }

  paste0(
    "To use it, start a new R session in that directory, ",
    "or call ", go_there, "`here::i_am(\".here\")` in this session."
  )
}

# The same form on both sides of a comparison: symbolic links resolved, forward slashes on Windows.
normalize_dir <- function(path) {
  normalizePath(path, winslash = "/", mustWork = FALSE)
}

# Assigned in `.onLoad()`, because a criterion created at install time keeps the code of the rprojroot version installed then.
is_here <- NULL
