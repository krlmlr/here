# A `transform` for `expect_snapshot()` that replaces the directory `dir` by a placeholder in the messages of `set_here()`.
# The messages show the directory as `normalizePath()` gives it, with symbolic links resolved and with backslashes on Windows,
# and in the `setwd()` call of the hint with forward slashes, as a quoted and escaped string.
# The transform fails if the name of the directory is still there afterwards, so that no path ends up in a snapshot file.
# Pass a directory with a name that occurs nowhere else in the output, such as a temporary one.
scrub_dir <- function(dir, placeholder = "<directory>") {
  native <- normalizePath(dir)
  forward <- normalizePath(dir, winslash = "/")
  quoted <- encodeString(forward, quote = "\"")
  name <- basename(forward)

  function(lines) {
    lines <- gsub(quoted, paste0("\"", placeholder, "\""), lines, fixed = TRUE)
    lines <- gsub(native, placeholder, lines, fixed = TRUE)
    lines <- gsub(forward, placeholder, lines, fixed = TRUE)

    if (any(grepl(name, lines, fixed = TRUE))) {
      stop("The scrubbed output still contains the name of the directory, `", name, "`.", call. = FALSE)
    }
    lines
  }
}
