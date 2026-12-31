#' Declare location of current script or report
#'
#' A call to `here::i_am("<project-relative path>.<ext>")` at the top of your R script
#' or in the first chunk of your rmarkdown document declares where this file lives in the project.
#' The call is optional: `here()` often finds the right project root without this call.
#' With it, subsequent calls to `here()` will refer to the implied project root.
#' If the current working directory is outside of the project where the script or report is intended to run,
#' the call will fail with a descriptive message.
#'
#' Without this call, `here()` uses the project root
#' that was found from the working directory when the package was loaded,
#' and gives no error when the script runs from outside its project.
#' The `i_am()` function offers a stronger way to define the project root:
#' it will ensure that the project root actually contains a file in that location,
#' optionally checking for file contents that uniquely identify the file via the `uuid` argument.
#'
#' `i_am()` has no means of determining whether the path it is given is that of the file that is running.
#' It looks for a file with this relative path,
#' in the working directory and then in each parent directory in turn,
#' and takes the first directory where it finds one as the project root.
#' With `uuid`, only a file that contains this string in its first 100 lines counts.
#' Any file that identifies the project can therefore be named:
#' `here::i_am(".here")` declares the directory of the nearest `.here` file, see `vignette("declare-root")`.
#'
#' After the script or report is renamed or moved within the project, this function fails or gives the wrong root.
#' Update the `i_am()` call to reflect the new location.
#' If you use the `uuid` argument for extra safety, be sure to change it
#' when you save an existing script or report under a new name.
#'
#' @param ... `[character(1)]`\cr
#'   The path to the current script or report, relative to the project root,
#'   as one or more unnamed components.
#'   The components are joined with [file.path()] and taken as is, like the arguments to [here()]:
#'   `i_am("analysis", "report.Rmd")` and `i_am("analysis/report.Rmd")` declare the same file.
#'   Passing an absolute path raises an error.
#'   A single argument named `path` is still accepted,
#'   for compatibility with calls written for earlier versions.
#'   Arguments must otherwise be unnamed.
#' @param uuid `[character(1)]`\cr
#'   `r lifecycle::badge("experimental")`
#'
#'   If not `NULL`, a unique string that is matched against the first 100 lines of the file.
#'   Use [uuid::UUIDgenerate()] to create a unique string that can be used as a `uuid` argument.
#'
#' @return This function is called for its side effects.
#' @export
#' @examples
#' \dontrun{
#' here::i_am("prepare/penguins.R")
#' here::i_am("prepare", "penguins.R")
#' here::i_am("analysis/report.Rmd", uuid = "f9e884084b84794d762a535f3facec85")
#' }
i_am <- function(..., uuid = NULL) {
  path <- i_am_path(list(...))

  criterion <- has_file(path, contents = uuid, n = 100, fixed = TRUE)
  tryCatch(
    root_fun <- criterion$make_fix_file(),
    error = function(e) {
      stop(
        "Could not find associated project in working directory or any parent directory.\n",
        "- Path in project: ", path, "\n",
        if (!is.null(uuid)) {
          paste0("- File must contain: ", uuid, "\n")
        },
        "- Current working directory: ", mockable_getwd(), "\n",
        "Please open the project associated with this file and try again.",
        call. = FALSE
      )
    }
  )

  set_root_crit(criterion)
  set_fix_fun(root_fun, i_am = TRUE, reason = root_desc_or_null(criterion, root_fun()))
  dr_here(show_reason = FALSE)
  invisible()
}

i_am_path <- function(args) {
  if (length(args) == 0) {
    stop(
      "The path to the current script or report is missing, ",
      "pass it as one or more unnamed arguments.",
      call. = FALSE
    )
  }

  arg_names <- names(args)
  if (is.null(arg_names)) {
    arg_names <- rep("", length(args))
  }

  # Calls written for the signature `i_am(path, ..., uuid = NULL)` may name the path.
  # R's partial matching accepted abbreviations of the name too.
  is_path <- arg_names %in% c("p", "pa", "pat", "path")

  other <- arg_names[arg_names != "" & !is_path]
  if (length(other) > 0) {
    stop(
      "Arguments in `...` are path components and must not be named, got ",
      paste0("`", other, "`", collapse = ", "),
      ".",
      call. = FALSE
    )
  }

  if (!any(is_path)) {
    for (i in seq_along(args)) {
      check_path_component(args[[i]], paste0("Path component ", i, " in `...`"))
    }
    return(do.call(file.path, unname(args)))
  }

  if (sum(is_path) > 1) {
    stop(
      "The path must be passed as `path` only once, got ",
      paste0("`", arg_names[is_path], "`", collapse = ", "),
      ".",
      call. = FALSE
    )
  }
  if (length(args) > 1) {
    stop("The path must be passed either as unnamed arguments or as `path`, not both.", call. = FALSE)
  }

  check_path_component(args[[1]], "`path`")
  args[[1]]
}

check_path_component <- function(x, what) {
  if (!is.character(x) || length(x) != 1 || is.na(x)) {
    stop(what, " must be a character vector of length one and not `NA`.", call. = FALSE)
  }
}

mockable_getwd <- function() {
  if (identical(Sys.getenv("TESTTHAT"), "true")) {
    "<working directory>"
  } else {
    getwd()
  }
}
