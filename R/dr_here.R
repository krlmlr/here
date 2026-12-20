#' Situation report
#'
#' `dr_here()` shows a message that by default also includes the reason why `here()` is set to a particular directory.
#' Use this function if `here()` gives unexpected results.
#' @param show_reason `[logical(1)]`\cr
#'   Include reason in output of `dr_here()`, defaults to `TRUE`.
#' @return The text of the message, a character scalar, invisibly.
#' @export
#' @examples
#' dr_here()
dr_here <- function(show_reason = TRUE) {
  out <- format_dr_here(show_reason = show_reason)
  message(out)
  invisible(out)
}

format_dr_here <- function(show_reason) {
  paste0(
    "here() starts at ", here(),
    if (show_reason) {
      paste0(
        ".",
        "\n- This directory ", format_reason(),
        format_overridden(hint = TRUE),
        "\n- Initial working directory: ", .root_env$root$wd,
        "\n- Current working directory: ", getwd(),
        NULL
      )
    }
  )
}

format_reason <- function() {
  root <- .root_env$root$f()
  if (any(vapply(.root_env$root$crit$testfun, function(f) f(root), logical(1L)))) {
    get_root_desc(.root_env$root$crit, .root_env$root$f())
  } else {
    paste0(
      "and its parents do not satisfy any of the following criteria:\n",
      format_root_criteria_items(indent = 2), "\n",
      "! Call `here::i_am()` in your scripts and reports, or use `set_here()` to create a `.here` file"
    )
  }
}

# The line on the nearer directory that the `.here` file took precedence over, with a leading newline.
# The directory is remembered from the time when the root was determined, and the files are looked at now.
# Returns `NULL` if there is no such directory, or if the line is no longer true:
# the root does not contain a `.here` file anymore, or the nearer directory does not contain any marker anymore.
# It also returns `NULL` if the nearer directory has a `.here` file of its own by now:
# that file decides in a new session, and the line would suggest otherwise.
# The file name is quoted like in the reason given by `format_reason()`, which this line follows in `dr_here()`.
# With `hint = TRUE`, a second line says how to make the nearer directory the root, worded like the hint in `format_reason()`.
format_overridden <- function(hint = FALSE) {
  dir <- .root_env$root$overridden_dir
  if (is.null(dir)) {
    return(NULL)
  }

  root <- .root_env$root$f()
  if (!is_here$testfun[[1L]](root)) {
    return(NULL)
  }

  desc <- root_desc_or_null(dir)
  if (is.null(desc) || identical(desc, is_here$desc)) {
    return(NULL)
  }

  paste0(
    "\n- The '.here' file in this directory takes precedence over ", dir, ", which ", desc,
    if (hint) {
      paste0(
        "\n! To use that directory as the project root, call `here::i_am()` in your scripts and reports, ",
        "or use `set_here()` to create a `.here` file in it"
      )
    }
  )
}

# The description of the first marker that `dir` contains now, as `dr_here()` shows it for a root.
# Returns `NULL` if it contains none, or if a marker cannot be read.
# This is only a check for the line above, so warnings from reading the files are not shown.
root_desc_or_null <- function(dir) {
  suppressWarnings(
    tryCatch(get_root_desc(.root_env$root$crit, dir), error = function(e) NULL)
  )
}
