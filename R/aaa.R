# nocov start
format_root_section <- function() {
  paste(
    "\\section{Project root}{",
    "The project root is determined once, when the package is loaded,",
    "starting from the working directory at that time.",
    "",
    "A file named `.here` decides:",
    "if such a file is found in the working directory or in one of its parent directories,",
    "the project root is the directory with a `.here` file that is nearest to the working directory.",
    "This holds even if a directory below it, nearer to the working directory,",
    "satisfies one of the conditions listed next.",
    "If a `.here` file further up is not wanted, remove it, create one in the project itself,",
    "or declare the project root with `here::i_am()`.",
    "",
    "If no `.here` file is found, the project root is the nearest directory,",
    "the working directory or one of its parents,",
    "that satisfies at least one of the following conditions:",
    format_root_criteria_items(here_file = FALSE),
    "",
    "If no such directory is found, the working directory is the project root.",
    "",
    "A call to `here::`[here::i_am()] in a script or report declares the project root instead,",
    "and takes precedence over a `.here` file and over all conditions above.",
    "Although not recommended, the project root can be changed by calling `here::i_am()` again.",
    "",
    "[dr_here()] shows the project root and the reason why it was chosen.",
    "",
    "In all cases, `here()` appends its arguments as path components",
    "to the root directory.",
    "}",
    sep = "\n"
  )
}
# nocov end

# The help page and the README describe the `.here` file apart from the other markers,
# and omit it from the list with `here_file = FALSE`.
# Its item is selected by its description, not by its position in the criterion that `.onLoad()` builds.
format_root_criteria_items <- function(indent = 0, here_file = TRUE) {
  format <- format(.root_env$root$crit)[-1L]
  if (!here_file) {
    is_here_item <- format == paste0("- ", is_here$desc)
    if (sum(is_here_item) != 1L) {
      stop("The root criterion must list the `.here` file exactly once.")
    }
    format <- format[!is_here_item]
  }
  format <- gsub("'([^']+)'", "`\\1`", format)
  format <- paste0(strrep(" ", indent), format)
  paste(format, collapse = "\n")
}
