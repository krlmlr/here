# nocov start
format_root_section <- function() {
  paste(
    "\\section{Project root}{",
    "The project root is determined once, when the package is loaded,",
    "starting from the working directory at that time.",
    "It is the nearest directory, the working directory or one of its parents,",
    "that satisfies at least one of the following conditions:",
    format_root_criteria_items(),
    "",
    "The only exception is a `.here` file,",
    "which takes precedence over the other conditions wherever it is in that directory hierarchy.",
    "If no directory satisfies a condition, the working directory is the project root.",
    "",
    "A call to `here::`[here::i_am()] in a script or report declares the project root instead,",
    "and takes precedence over all of the above.",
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

format_root_criteria_items <- function(indent = 0) {
  format <- format(.root_env$root$crit)[-1L]
  format <- gsub("'([^']+)'", "`\\1`", format)
  format <- paste0(strrep(" ", indent), format)
  paste(format, collapse = "\n")
}
