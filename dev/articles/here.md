# here

The here package helps build file paths that start at the top-level
directory of a project. This is in contrast to using
[`setwd()`](https://rdrr.io/r/base/getwd.html), which is fragile and
dependent on the way you order your files on your computer. Read more
about project-oriented workflows:

- What They Forgot to Teach You About R: [“Project-oriented
  workflow”](https://rstats.wtf/projects.html) chapter by Jenny Bryan
  and Jim Hester

- [“Project-oriented
  workflow”](https://www.tidyverse.org/blog/2017/12/workflow-vs-script/)
  blog post by Jenny Bryan

- R for data science: [“Workflow:
  projects”](https://r4ds.had.co.nz/workflow-projects.html) chapter by
  Hadley Wickham

## Basic usage

For demonstration, this article uses a data analysis project that lives
in `/home/runner/work/_temp/Library/here/demo-project` on my machine.
This is the *project root*. The path will most likely be different on
your machine, the here package helps deal with this situation.

The project has the following structure:

    #> /home/runner/work/_temp/Library/here/demo-project
    #> ├── analysis
    #> │   └── report.Rmd
    #> ├── data
    #> │   └── penguins.csv
    #> ├── demo-project.Rproj
    #> └── prepare
    #>     └── penguins.R

You can review the project on
[GitHub](https://github.com/r-lib/here/tree/main/inst/demo-project) and
also download a copy.

To start working on this project in RStudio, open the
`demo-project.Rproj` file. This ensures that the [working
directory](https://en.wikipedia.org/wiki/Working_directory) is set to
the project root. In Positron, or in VS Code with the R extension, open
the `demo-project` folder instead, with “Open Folder”. An R session then
starts in this folder by default. Other development environments may
have a different notion of a project. Either way, here works once the
project is open, which means that the working directory is the project
root or a subdirectory of it. Opening only the `.R` or the `.Rmd` file
may be insufficient! You can check with:

``` r

getwd()
#> [1] "/home/runner/work/_temp/Library/here/demo-project"
```

(See
[`vignette("rmarkdown")`](https://here.r-lib.org/dev/articles/rmarkdown.md)
for an example where the working directory is set to a subdirectory on
start.)

With the project open, attach the package:

``` r

library(here)
#> here() starts at /home/runner/work/_temp/Library/here/demo-project
```

The message shows the project root that here has found. No further setup
is needed. The [`here()`](https://here.r-lib.org/dev/reference/here.md)
function returns the same directory:

``` r

here()
#> [1] "/home/runner/work/_temp/Library/here/demo-project"
```

To use here without attaching it, call
[`here::here()`](https://here.r-lib.org/dev/reference/here.md). It
returns the same paths without showing a message.

## Project-relative paths

Pass a path below the project root to
[`here()`](https://here.r-lib.org/dev/reference/here.md) to get the full
path to a file:

``` r

here("data", "penguins.csv")
#> [1] "/home/runner/work/_temp/Library/here/demo-project/data/penguins.csv"
readr::read_csv(
  here("data", "penguins.csv"),
  col_types = list(.default = readr::col_guess()),
  n_max = 3
)
#> # A tibble: 3 × 8
#>   species island    bill_length_mm bill_depth_mm flipper_length_mm
#>   <chr>   <chr>              <dbl>         <dbl>             <dbl>
#> 1 Adelie  Torgersen           39.1          18.7               181
#> 2 Adelie  Torgersen           39.5          17.4               186
#> 3 Adelie  Torgersen           40.3          18                 195
#> # ℹ 3 more variables: body_mass_g <dbl>, sex <chr>, year <dbl>
```

The path is always relative to the project root, wherever the script or
report that builds it lives inside the project.

[`here()`](https://here.r-lib.org/dev/reference/here.md) works very
similarly to [`file.path()`](https://rdrr.io/r/base/file.path.html) or
[`fs::path()`](https://fs.r-lib.org/reference/path.html), you can pass
path components or entire subpaths:

``` r

here("data/penguins.csv")
#> [1] "/home/runner/work/_temp/Library/here/demo-project/data/penguins.csv"
```

Like [`file.path()`](https://rdrr.io/r/base/file.path.html) and unlike
[`fs::path()`](https://fs.r-lib.org/reference/path.html),
[`here()`](https://here.r-lib.org/dev/reference/here.md) takes the
components as is. An empty string such as in
`here("data", "", "penguins.csv")` yields a doubled separator.

[`here()`](https://here.r-lib.org/dev/reference/here.md) returns
absolute paths. This makes it safe to pass these paths to other
functions, even if the working directory is changed along the way.

If the first argument to
[`here()`](https://here.r-lib.org/dev/reference/here.md) is an absolute
path (starting with `/`, `\`, `~`, `<drive letter>:/` or
`<drive letter>:\`), it is returned unchanged with the remaining
arguments appended, whereas a later argument is always appended as is.
This means that you can safely use both absolute and project-relative
paths in [`here()`](https://here.r-lib.org/dev/reference/here.md).

``` r

data_path <- here("data")
here(data_path)
#> [1] "/home/runner/work/_temp/Library/here/demo-project/data"
here(data_path, "penguins.csv")
#> [1] "/home/runner/work/_temp/Library/here/demo-project/data/penguins.csv"
```

## The project root

### Markers

When the package is loaded, here looks at the working directory and then
at each of its parent directories in turn. It looks for a directory that
satisfies at least one of the following conditions:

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

An RStudio project file is only one of these markers. A Git repository,
an R package, a Quarto project or an renv project is found in the same
way, with no `.Rproj` file. here looks for the markers itself, so it
finds them whichever editor the project is open in: the `.Rproj` file
marks the demo project in Positron and VS Code as well.

The `.here` file is an exception: as of here 1.1.0, the nearest such
file in the directory hierarchy defines the project root. The output of
[`library(here)`](https://here.r-lib.org/) and
[`dr_here()`](https://here.r-lib.org/dev/reference/dr_here.md) indicates
when that happens.

If neither the working directory nor any of its parents has a marker,
the working directory itself becomes the project root. This can happen
with a folder that is opened in Positron or VS Code and is not also a
Git repository, an R package or the like. Use
[`set_here()`](https://here.r-lib.org/dev/reference/set_here.md) to mark
the top of such a project, see [Mark the project with a `.here`
file](https://here.r-lib.org/dev/articles/declare-root.html#here-file)
in
[`vignette("declare-root")`](https://here.r-lib.org/dev/articles/declare-root.md).

### Pinned root

here searches for the project root once, when the package is loaded, and
does not look for it again. The package is loaded by its first use in
the session: by [`library(here)`](https://here.r-lib.org/), by a call
such as [`here::here()`](https://here.r-lib.org/dev/reference/here.md),
or by another package that uses it. Changing the working directory
afterwards does not change the project root:

``` r

setwd("analysis")
getwd()
#> [1] "/home/runner/work/_temp/Library/here/demo-project/analysis"
here()
#> [1] "/home/runner/work/_temp/Library/here/demo-project"
setwd("..")
```

(I suggest steering clear of ever changing the working directory. This
may not always be feasible, in particular if the working directory is
changed by code that you do not control.)

For the same reason, the project root stays the same if you move on to
another project in the same session. This is by design: it keeps the
interface as simple as possible, and it gently nudges you to start
afresh when focusing on another project. [Start a fresh R
session](https://rstats.wtf/source-and-blank-slates) for each project.
See [Long-running
sessions](https://here.r-lib.org/dev/articles/declare-root.html#long-running-sessions)
in
[`vignette("declare-root")`](https://here.r-lib.org/dev/articles/declare-root.md)
for an escape hatch.

### Situation report

The [`dr_here()`](https://here.r-lib.org/dev/reference/dr_here.md)
function shows the project root and the marker that here has found
there:

``` r

dr_here()
#> here() starts at /home/runner/work/_temp/Library/here/demo-project.
#> - This directory contains a file matching '[.]Rproj$' with contents matching '^Version: ' in the first line
#> - Initial working directory: /home/runner/work/_temp/Library/here/demo-project
#> - Current working directory: /home/runner/work/_temp/Library/here/demo-project
```

The `show_reason` argument can be set to `FALSE` to reduce the output to
one line:

``` r

dr_here(show_reason = FALSE)
#> here() starts at /home/runner/work/_temp/Library/here/demo-project
```

Call [`dr_here()`](https://here.r-lib.org/dev/reference/dr_here.md)
first if [`here()`](https://here.r-lib.org/dev/reference/here.md)
returns a path that you do not expect.

### More control

[`here()`](https://here.r-lib.org/dev/reference/here.md) has no
arguments that change how the project root is found. A script or a
project can declare the project root instead of leaving it to the
working directory, see
[`vignette("declare-root")`](https://here.r-lib.org/dev/articles/declare-root.md).
A call to [`here::i_am()`](https://here.r-lib.org/dev/reference/i_am.md)
in a script or report takes precedence over all markers. See
[`vignette("nested-projects")`](https://here.r-lib.org/dev/articles/nested-projects.md)
for a project that lives inside another one. For everything beyond that,
use the rprojroot package, see [below](#under-the-hood-rprojroot).

## Conflicts with other packages

A package that is attached after here can export a
[`here()`](https://here.r-lib.org/dev/reference/here.md) function of its
own, which then masks our
[`here()`](https://here.r-lib.org/dev/reference/here.md) function. One
example is [plyr](https://github.com/hadley/plyr):

``` r

library(plyr)
#> 
#> Attaching package: 'plyr'
#> The following object is masked from 'package:here':
#> 
#>     here
here()
#> Error in `here()`:
#> ! argument "f" is missing, with no default
```

One way to work around this problem is to use
[`here::here()`](https://here.r-lib.org/dev/reference/here.md):

``` r

here::here()
#> [1] "/home/runner/work/_temp/Library/here/demo-project"
```

The conflicted package offers an alternative: it detects that
[`here()`](https://here.r-lib.org/dev/reference/here.md) is exported
from more than one package and allows you to use neither until you
indicate a preference.

``` r

library(conflicted)
here()
#> Error:
#> ! [conflicted] here found in 2 packages.
#> Either pick the one you want with `::`:
#> • plyr::here
#> • here::here
#> Or declare a preference with `conflicts_prefer()`:
#> • `conflicts_prefer(plyr::here)`
#> • `conflicts_prefer(here::here)`

conflicted::conflict_prefer("here", "here")
#> [conflicted] Will prefer here::here over
#> any other package.
here()
#> [1] "/home/runner/work/_temp/Library/here/demo-project"
```

## Under the hood: rprojroot

The here package has a very simple and restricted interface, by design.
The underlying logic is provided by the much more powerful rprojroot
package. If the default behavior of here does not suit your workflow for
one reason or another, the rprojroot package may be a better
alternative. It is also recommended to import rprojroot and not here
from other packages.

The following example shows how to find an RStudio project starting from
a directory:

``` r

library(rprojroot)
find_root(is_rstudio_project, file.path(project_path, "analysis"))
#> [1] "/home/runner/work/_temp/Library/here/demo-project"
```

Arbitrary criteria can be defined. See
[`vignette("rprojroot", package = "rprojroot")`](https://rprojroot.r-lib.org/articles/rprojroot.html)
for an introduction.
