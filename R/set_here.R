#' Add a marker file to a project
#'
#' `set_here()` creates an empty file named `.here`, by default in the current directory.
#' This file is one of the markers by which here finds the project root.
#' Use it to mark the root of a project explicitly.
#'
#' When the package is loaded, here searches for a marker
#' and takes the directory that holds it as the project root.
#' The search starts in the working directory and walks up.
#' The section "Project root" in [here()] says how the `.here` file is weighed against the other markers.
#' The search runs only once, and `set_here()` does not change the project root of the running session.
#' To use the file, start a new R session in its directory,
#' or call `here::i_am(".here")` there.
#'
#' Call [i_am()] at the top of a script or report to declare the root there instead,
#' whatever the markers say.
#' Call [dr_here()] to see which marker was used.
#'
#' @param path `[character(1)]`\cr
#'   Directory where to create `.here` file, defaults to the current directory.
#' @param verbose `[logical(1)]`\cr
#'   Verbose output, defaults to `TRUE`.
#' @return The absolute path of the `.here` file, a character scalar, invisibly.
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
#' @export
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

# Assigned in `.onLoad()`, because a criterion created at install time keeps the code of the rprojroot version installed then.
is_here <- NULL
