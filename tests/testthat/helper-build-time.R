# The namespace as it is before `.onLoad()` runs.
# It is read from the installed image if there is one, and created by evaluating the sources otherwise.
build_time_env <- function() {
  r_dir <- system.file("R", package = "here")
  env <- new.env(parent = asNamespace("here"))

  if (file.exists(file.path(r_dir, "here.rdb"))) {
    lazyLoad(file.path(r_dir, "here"), envir = env, filter = function(n) n != ".__NAMESPACE__.")
    return(env)
  }

  files <- dir(r_dir, pattern = "[.][Rr]$", full.names = TRUE)
  if (length(files) == 0) {
    skip("Neither the installed image nor the sources of the package are available.")
  }
  for (file in files) {
    sys.source(file, envir = env)
  }
  env
}

# The names of the objects in `env` that hold a closure created by rprojroot,
# directly or in a list, in an environment, or in the environment of another closure.
rprojroot_closures <- function(env) {
  seen <- list(env)

  holds <- function(x) {
    if (is.environment(x)) {
      if (identical(x, topenv(x)) || any(vapply(seen, identical, logical(1), x))) {
        return(FALSE)
      }
      seen <<- c(seen, x)
      x <- as.list(x, all.names = TRUE)
    }

    if (is.function(x) && !is.primitive(x)) {
      identical(topenv(environment(x)), asNamespace("rprojroot")) || holds(environment(x))
    } else if (is.list(x)) {
      any(vapply(x, holds, logical(1)))
    } else {
      FALSE
    }
  }

  objects <- as.list(env, all.names = TRUE)
  sort(names(objects)[vapply(objects, holds, logical(1))])
}
