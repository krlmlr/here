# Projects inside other projects

In some projects, the R part lives side by side with other content.
Think of a Quarto site, an R package or an app in a subdirectory of a
larger repository. Then more than one directory has a marker, and here
picks one of them by the rules in
[`vignette("here")`](https://here.r-lib.org/dev/articles/here.md). This
article shows how to make another directory the project root: one
further up, or one below the directory where the session starts.

The examples use copies of the two example projects in
`system.file("nested-projects", package = "here")`, each with an added
`.git` directory, because a package cannot contain hidden files.

## The root is above a nearer marker

A repository holds data and a Quarto site that reads the data:

    #> /tmp/RtmpJnizeY/file21c6560ccf24/study
    #> ├── .git
    #> ├── data
    #> │   └── answers.csv
    #> └── site
    #>     ├── _quarto.yml
    #>     └── index.qmd

Quarto renders `index.qmd` with `site/` as the working directory. The
nearest marker is `site/_quarto.yml`, so the paths start at the site and
not at the repository:

``` r

library(here)
#> here() starts at /tmp/RtmpJnizeY/file21c6560ccf24/study/site
here("data", "answers.csv")
#> [1] "/tmp/RtmpJnizeY/file21c6560ccf24/study/site/data/answers.csv"
```

As of here 1.1.0, one `.here` file at the top of the repository changes
this for all scripts and reports below it. Commit the file with the
project, because a clone without it falls back to the nearer marker.
[`set_here()`](https://here.r-lib.org/dev/reference/set_here.md) creates
the file in the directory that it is given, and `study_path` holds the
path of the repository shown above:

``` r

here::set_here(study_path)
#> Created file .here in /tmp/RtmpJnizeY/file21c6560ccf24/study . To use it, start a new R session in that directory, or call `here::i_am(".here")` in this session.
```

A new session in `site/` starts at the repository, and the message names
the marker that was passed over:

``` r

library(here)
#> here() starts at /tmp/RtmpJnizeY/file21c6560ccf24/study
#> - The '.here' file in this directory takes precedence over /tmp/RtmpJnizeY/file21c6560ccf24/study/site, which contains a file '_quarto.yml'
here("data", "answers.csv")
#> [1] "/tmp/RtmpJnizeY/file21c6560ccf24/study/data/answers.csv"
```

[`here::here()`](https://here.r-lib.org/dev/reference/here.md) gives the
same paths and shows no such message when the package is used without
attaching it.

Without a `.here` file, a call to
[`here::i_am()`](https://here.r-lib.org/dev/reference/i_am.md) at the
top of each script or report does the same, with the path as seen from
the repository:

``` r

here::i_am("site/index.qmd")
#> here() starts at /tmp/RtmpJnizeY/file21c6560ccf24/study
```

An unwanted `.here` file further up loses to a `.here` file in the
project itself, because the nearest one decides. A call to
[`here::i_am()`](https://here.r-lib.org/dev/reference/i_am.md) in each
script or report is the alternative, because it overrides all markers.

## The root is below the directory where the session starts

An app lives in a subdirectory of a repository, is developed from the
top of the repository, and is deployed alone:

    #> /tmp/RtmpJnizeY/file21c66dc7714c/dashboard
    #> ├── .git
    #> └── app
    #>     ├── app.R
    #>     └── data
    #>         └── sales.csv

here looks at the working directory and above, never below. A session
that starts in `dashboard/` has its project root there, and the path to
the data lacks `app/`:

``` r

library(here)
#> here() starts at /tmp/RtmpJnizeY/file21c66dc7714c/dashboard
here("data", "sales.csv")
#> [1] "/tmp/RtmpJnizeY/file21c66dc7714c/dashboard/data/sales.csv"
```

Shiny runs an app with the directory of the app as the working
directory. A call to `here::i_am("app.R")` at the top of `app.R`
therefore finds the file right there, and declares `app/` as the project
root. This holds when the app is started with `shiny::runApp("app")`.
Run in the console of a session in `dashboard/`, the call fails and the
project root stays as it is. For that case, change the working directory
to `app/` before the call, see [Change the project
root](https://here.r-lib.org/dev/articles/declare-root.html#change-the-project-root)
in
[`vignette("declare-root")`](https://here.r-lib.org/dev/articles/declare-root.md).

``` r

getwd()
#> [1] "/tmp/RtmpJnizeY/file21c66dc7714c/dashboard/app"
here::i_am("app.R")
#> here() starts at /tmp/RtmpJnizeY/file21c66dc7714c/dashboard/app
here("data", "sales.csv")
#> [1] "/tmp/RtmpJnizeY/file21c66dc7714c/dashboard/app/data/sales.csv"
```

The same call works in a copy of `app/` alone, where no directory has a
marker:

``` r

getwd()
#> [1] "/tmp/RtmpJnizeY/file21c620dce9c6/server/app"
here::i_am("app.R")
#> here() starts at /tmp/RtmpJnizeY/file21c620dce9c6/server/app
library(here)
here("data", "sales.csv")
#> [1] "/tmp/RtmpJnizeY/file21c620dce9c6/server/app/data/sales.csv"
```

## Build your own `here()`

here is deliberately small:
[`here()`](https://here.r-lib.org/dev/reference/here.md) has no
arguments that change how the project root is found. The underlying
rprojroot package offers the greatest flexibility. It contains a set of
prebuilt *root criteria* that separate the logic of detecting a project
root from walking the directory tree. Each criterion makes a function
that works like
[`here()`](https://here.r-lib.org/dev/reference/here.md), with a root
that is found once, when the function is created. This one starts at the
Git repository, in a session that starts in `dashboard/app/`:

``` r

my_here <- rprojroot::is_git_root$make_fix_file()
formals(my_here)
#> $...
my_here("app", "data", "sales.csv")
#> [1] "/tmp/RtmpJnizeY/file21c66dc7714c/dashboard/app/data/sales.csv"
```

[`rprojroot::is_r_package`](https://rprojroot.r-lib.org/reference/criteria.html)
and the other criteria in
[`?rprojroot::criteria`](https://rprojroot.r-lib.org/reference/criteria.html)
work in the same way.

The downside of this approach is that the somewhat awkward
`my_here <- ...` code needs to be copied into each file instead of
[`library(here)`](https://here.r-lib.org/). If you use a package to
define frequently used functions, perhaps `my_here` can find a place
there.

``` r

# Define when loading the package
#' Paths relative to the Git repository
#'
#' @param ... Path components below the root.
#' @export
my_here <- NULL

.onLoad <- function(libname, pkgname) {
  my_here <<- tryCatch(
    rprojroot::is_git_root$make_fix_file(),
    error = function(e) rprojroot::from_wd$make_fix_file()
  )
}

.onAttach <- function(libname, pkgname) {
  packageStartupMessage("my_here() starts at ", my_here())
}
```

Outside a Git repository, `my_here()` falls back to the working
directory, as [`here()`](https://here.r-lib.org/dev/reference/here.md)
does when it finds no marker, so the package also installs and loads
there.

See
[`vignette("rprojroot", package = "rprojroot")`](https://rprojroot.r-lib.org/articles/rprojroot.html)
for an introduction.
