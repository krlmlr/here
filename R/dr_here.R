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

# Why the root was chosen, as recorded when it was determined.
format_reason <- function() {
  reason <- .root_env$root$reason
  if (!is.null(reason)) {
    reason
  } else {
    paste0(
      "and its parents do not satisfy any of the following criteria:\n",
      format_root_criteria_items(indent = 2), "\n",
      "! Call `here::i_am()` in your scripts and reports, or use `set_here()` to create a `.here` file"
    )
  }
}

# The line on the nearer directory that the `.here` file took precedence over, with a leading newline,
# or `NULL` if there is no such directory.
# It describes the files as they were when the root was determined.
# The file name is quoted like in the reason given by `format_reason()`, which this line follows in `dr_here()`.
# With `hint = TRUE`, a second line says how to make the nearer directory the root, worded like the hint in `format_reason()`.
format_overridden <- function(hint = FALSE) {
  overridden <- .root_env$root$overridden
  if (is.null(overridden)) {
    return(NULL)
  }

  paste0(
    "\n- The '.here' file in this directory takes precedence over ", overridden$dir, ", which ", overridden$desc,
    if (hint) {
      paste0(
        "\n! To use that directory as the project root, call `here::i_am()` in your scripts and reports, ",
        "or create a `.here` file in that directory"
      )
    }
  )
}
