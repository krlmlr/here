# Created in `.onLoad()`, because a criterion created at install time keeps the code of the rprojroot version installed then.
is_here <- NULL

# nocov start
#' @import rprojroot
.onLoad <- function(libname, pkgname) {
  is_here <<- has_file(".here")
  set_root_crit(is_here | is_rstudio_project | is_vscode_project | is_quarto_project | is_renv_project | is_r_package | is_remake_project | is_projectile_project | is_vcs_root)
  do_refresh_here(".")
}
# nocov end

.onAttach <- function(libname, pkgname) {
  if (!isTRUE(.root_env$root$i_am)) {
    packageStartupMessage(paste0(format_dr_here(show_reason = FALSE), format_overridden()))
  }
}
