# nocov start
format_root_section <- function() {
  paste(
    "\\section{Project root}{",
    "The project root is determined once, when the package is loaded,",
    "starting from the working directory at that time.",
    "",
    "A file named `.here` decides:",
    "if the working directory or one of its parent directories contains such a file,",
    "the nearest of these directories is the project root.",
    "This holds even if a directory below it, nearer to the working directory,",
    "satisfies one of the conditions listed next.",
    "",
    "Without a `.here` file, the project root is the nearest directory,",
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

# The `.here` file comes first, see `.onLoad()`.
# The help page describes it apart from the other markers, and omits it from the list with `here_file = FALSE`.
format_root_criteria_items <- function(indent = 0, here_file = TRUE) {
  format <- format(.root_env$root$crit)[-1L]
  if (!here_file) {
    format <- format[-1L]
  }
  format <- gsub("'([^']+)'", "`\\1`", format)
  format <- paste0(strrep(" ", indent), format)
  paste(format, collapse = "\n")
}
