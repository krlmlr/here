# A `transform` for `expect_snapshot()` that replaces the directory `dir` by a placeholder in the messages of `set_here()`.
# The messages show the directory as `normalizePath()` gives it, with symbolic links resolved and with backslashes on Windows,
# and in the `setwd()` call of the hint with forward slashes, as a quoted and escaped string.
scrub_dir <- function(dir, placeholder = "<directory>") {
  native <- normalizePath(dir)
  forward <- normalizePath(dir, winslash = "/")
  quoted <- encodeString(forward, quote = "\"")

  function(lines) {
    lines <- gsub(quoted, paste0("\"", placeholder, "\""), lines, fixed = TRUE)
    lines <- gsub(native, placeholder, lines, fixed = TRUE)
    gsub(forward, placeholder, lines, fixed = TRUE)
  }
}
