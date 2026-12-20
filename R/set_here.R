#' Add a marker file to a project
#'
#' `set_here()` creates an empty file named `.here`, by default in the current directory.
#' This file is one of the markers by which here finds the project root.
#' Use it to mark the root of a project where none of the other markers applies.
#'
#' When the package is loaded, here searches for a marker
#' and takes the directory that holds it as the project root.
#' The search starts in the working directory, walks up and stops at the first directory with a marker:
#' a `.here` file further up than an `.Rproj` file, a `.git` directory or another marker is not used.
#' The search runs only once, and `set_here()` does not change the project root of the running session.
#' To use the file, start a new R session in its directory,
#' or call `here::i_am(".here")` as the message of `set_here()` describes.
#'
#' Call [i_am()] at the top of a script or report to declare the root there instead,
#' whatever the markers say.
#' Call [dr_here()] to see which marker was used.
#' The section "Project root" in [here()] lists all markers.
#'
#' @param path `[character(1)]`\cr
#'   Directory where to create `.here` file, defaults to the current directory.
#' @param verbose `[logical(1)]`\cr
#'   Verbose output, defaults to `TRUE`.
#' @return The absolute path of the `.here` file, a character scalar, invisibly.
#' @export
#' @examples
#' # A temporary directory stands in for a project without a marker.
#' project <- tempfile("project")
#' dir.create(project)
#'
#' set_here(project)
#' list.files(project, all.files = TRUE, no.. = TRUE)
#'
#' # An existing file is kept.
#' set_here(project)
#'
#' unlink(project, recursive = TRUE)
#'
#' \dontrun{
#' # In the root directory of your project:
#' set_here()
#' }
set_here <- function(path = ".", verbose = TRUE) {
  path <- normalizePath(path)
  file_path <- file.path(path, ".here")

  if (file.exists(file_path)) {
    if (verbose) {
      message("File .here already exists in ", path, ". ", set_here_hint(path))
    }
  } else {
    writeLines(character(), file_path)
    if (verbose) {
      message("Created file .here in ", path, ". ", set_here_hint(path))
    }
  }

  invisible(file_path)
}

set_here_hint <- function(path) {
  # `here::i_am(".here")` finds the nearest `.here` file at or above the working directory.
  nearest <- tryCatch(find_root(is_here), error = function(e) NULL)

  if (!is.null(nearest) && identical(normalize_dir(nearest), normalize_dir(path))) {
    "To use it in this session, call `here::i_am(\".here\")`."
  } else {
    paste0(
      "To use it, start a new R session in that directory, ",
      "or call `setwd(", encodeString(normalize_dir(path), quote = "\""), ")` ",
      "and then `here::i_am(\".here\")` in this session."
    )
  }
}

# The same form on both sides of the comparison: symbolic links resolved, forward slashes on Windows.
normalize_dir <- function(path) {
  normalizePath(path, winslash = "/", mustWork = FALSE)
}

# Assigned in `.onLoad()`, because a criterion created at install time keeps the code of the rprojroot version installed then.
is_here <- NULL
