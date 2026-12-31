# here

The goal of the here package is to enable easy file referencing in
[project-oriented workflows](https://rstats.wtf/projects.html). In
contrast to using [`setwd()`](https://rdrr.io/r/base/getwd.html), which
is fragile and dependent on the way you organize your files, here uses
the top-level directory of a project to easily build paths to files.

## Goals and non-goals

here aims to:

- Build paths from the top-level directory of your project with
  [`here()`](https://here.r-lib.org/dev/reference/here.md), as a drop-in
  replacement for
  [`file.path()`](https://rdrr.io/r/base/file.path.html).
- Explain how it arrived at a project root, with
  [`dr_here()`](https://here.r-lib.org/dev/reference/dr_here.md).
- Offer [`i_am()`](https://here.r-lib.org/dev/reference/i_am.md) as the
  step for more control: a script or report declares its own location,
  so that running it from outside the project fails with a descriptive
  message instead of reading the wrong file.
- Stay a thin layer over rprojroot, its only dependency.

It is explicitly not trying to:

- Offer a configurable root criterion: the interface is simple and
  restricted by design, and rprojroot is the more powerful alternative
  when that does not suit your workflow.
- Change the working directory:
  [`here()`](https://here.r-lib.org/dev/reference/here.md) returns
  absolute paths that remain correct even when the working directory
  moves.
- Make switching projects mid-session comfortable:
  [`i_am()`](https://here.r-lib.org/dev/reference/i_am.md) can be called
  again, but a fresh R session is the cleaner and safer way to move to
  another project.

## Installation

Install the released version of here from CRAN:

``` r

install.packages("here")
```

Or the development version from GitHub with:

``` r

# install.packages("pak")
pak::pak("r-lib/here")
```

## Usage

The here package creates paths relative to the top-level directory. Open
your project, attach the package, and call
[`here()`](https://here.r-lib.org/dev/reference/here.md) to get this
directory:

``` r

library(here)
#> here() starts at /home/here
here()
#> [1] "/home/here"
```

You can build a path relative to the top-level directory in order to
read or write a file:

``` r

here("inst", "demo-project", "data", "penguins.csv")
#> [1] "/home/here/inst/demo-project/data/penguins.csv"
readr::write_csv(palmerpenguins::penguins, here("inst", "demo-project", "data", "penguins.csv"))
```

These relative paths work regardless of where the associated source file
lives inside your project, like analysis projects with data and reports
in different subdirectories. See the included [demo
project](https://github.com/r-lib/here/tree/main/inst/demo-project) for
an example.

![Furry creatures leave a dark tangle of broken file paths for a sunny,
flower-lined road to a city labeled
HERE.](https://raw.githubusercontent.com/allisonhorst/stats-illustrations/master/rstats-artwork/here.png)*Illustration
by [Allison Horst](https://github.com/allisonhorst)*

## Project root

The project root is the nearest directory, starting from the working
directory and walking up, that fulfills one of these conditions:

- contains a file `.here`
- contains a file matching `[.]Rproj$` with contents matching
  `^Version:` in the first line
- contains a file `.vscode/settings.json`
- contains a file `_quarto.yml`
- contains a file `renv.lock` with contents matching `"Packages":\s*\{`
- contains a file `DESCRIPTION` with contents matching `^Package:`
- contains a file `remake.yml`
- contains a file `.projectile`
- contains a directory `.git`
- contains a file `.git` with contents matching `^gitdir:`
- contains a directory `.svn`

The only exception is a `.here` file, which as of here 1.1.0 takes
precedence wherever it is found on the way up.

The root is found once, when the package is loaded, and does not follow
later changes of the working directory. If no directory fulfills any of
the above conditions, the initial working directory is the root.
