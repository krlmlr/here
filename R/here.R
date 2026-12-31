#' Find your files
#'
#' `here()` uses reasonable heuristics to find your project's files,
#' based on the current working directory at the time when the package is loaded.
#' Use it as a drop-in replacement for [file.path()]
#' to locate the files relative to your project root.
#'
#' The path components are taken as is.
#' Relative components are joined to the project root with [file.path()] and are neither normalized nor checked.
#' An empty string yields a doubled separator: `here("a", "", "b")` ends in `a//b`.
#' A zero-length argument such as `NULL` yields `character(0)`.
#' A longer vector gives one path per element, and only arguments of length one are recycled.
#' Drop empty components before the call.
#' On the result, `fs::path_tidy()` collapses repeated separators and drops a trailing one,
#' and `fs::path_norm()` also resolves `..`.
#'
#' This package is intended for interactive use.
#' Use [rprojroot::has_file()] or the other functions in
#' the \pkg{rprojroot} package for more control,
#' or for package development.
#'
#' If `here()` raises an error or otherwise behaves unexpectedly,
#' you may have attached \pkg{plyr} or another package
#' after \pkg{here}.
#' Correct this using
#' [the \pkg{conflicted} package](https://conflicted.r-lib.org/),
#' or use `here::here("data", "df.rda")`.
#'
#' @evalRd roxygen2:::markdown(format_root_section())
#'
#' @param ... `[character]`\cr
#'   Path components below the project root.
#'   Call `here()` without arguments to get the project root itself.
#'   Each argument should be a string containing one or more path components separated by a forward slash `"/"`.
#' @return A character vector of paths that [file.path()] builds from the project root and the components in `...`,
#'   with the length that `file.path()` gives.
#'   The project root is not prepended if the first component is an absolute path.
#' @export
#' @examples
#' here()
#' \dontrun{
#' here("some", "path", "below", "your", "project", "root.txt")
#' here("some/path/below/your/project/root.txt")
#' }
here <- function(...) {
  .root_env$root$f(...)
}

.root_env <- new.env(parent = emptyenv())

set_root_crit <- function(criterion) {
  .root_env$root$crit <- criterion
}

do_refresh_here <- function(path) {
  # Compute both candidates, then decide.
  by_here_file <- find_root_or_null(is_here, path)
  by_any_marker <- find_root_or_null(.root_env$root$crit, path)

  if (!is.null(by_here_file)) {
    # A `.here` file that the search finds takes precedence over the other markers, also over nearer ones.
    # The search is rprojroot's, which gives up after 100 levels.
    # The nearest marker is in the same directory or below it.
    # A marker below it is recorded for `dr_here()` and for the startup message.
    overridden <- NULL
    if (!is.null(by_any_marker) && by_any_marker$dir != by_here_file$dir && !is.null(by_any_marker$desc)) {
      overridden <- by_any_marker[c("dir", "desc")]
    }
    set_fix_fun(by_here_file$f, i_am = FALSE, reason = by_here_file$desc, overridden = overridden)
  } else if (!is.null(by_any_marker)) {
    set_fix_fun(by_any_marker$f, i_am = FALSE, reason = by_any_marker$desc)
  } else {
    set_fix_fun(from_wd$make_fix_file(path = path), i_am = FALSE)
  }
}

# The nearest directory that satisfies `criterion`, starting at `path` and walking up, as a list:
# the function that builds paths below it (`f`), its path (`dir`),
# and the description of its marker (`desc`, see `root_desc_or_null()`).
# Returns `NULL` if there is no such directory.
find_root_or_null <- function(criterion, path) {
  tryCatch(
    {
      f <- criterion$make_fix_file(path = path)
      dir <- f()
      list(f = f, dir = dir, desc = root_desc_or_null(criterion, dir))
    },
    error = function(e) NULL
  )
}

# The description of the first marker in `dir` that satisfies `criterion`, or `NULL` if it cannot be determined.
# A failure here must not lose the root that was found.
# The search has read the same files just before, so their warnings are not shown a second time.
root_desc_or_null <- function(criterion, dir) {
  suppressWarnings(
    tryCatch(get_root_desc(criterion, dir), error = function(e) NULL)
  )
}

# Records the root and what the messages say about it, as of the time when the root is determined.
# `reason` describes the marker of the root.
# It is `NULL` if the working directory is the root because no marker was found or the search failed with an error,
# and if a root was found but the description of its marker could not be computed.
# `overridden` holds `dir` and `desc` of a nearer directory that a `.here` file took precedence over, or is `NULL`.
set_fix_fun <- function(f, i_am, reason = NULL, overridden = NULL) {
  force(f)
  force(i_am)
  .root_env$root$f <- f
  .root_env$root$wd <- getwd()
  .root_env$root$i_am <- i_am
  .root_env$root$reason <- reason
  .root_env$root$overridden <- overridden
}
