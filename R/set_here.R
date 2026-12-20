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
#' The search runs only once.
#' Start a new R session in the project for a new `.here` file to take effect.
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
      message("File .here already exists in ", path)
    }
  } else {
    writeLines(character(), file_path)
    if (verbose) {
      message(
        "Created file .here in ", path, " . ",
        "Please start a new R session in the new project directory."
      )
    }
  }

  invisible(file_path)
}

is_here <- has_file(".here")
