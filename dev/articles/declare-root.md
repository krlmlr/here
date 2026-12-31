# Declaring the project root

[`here()`](https://here.r-lib.org/dev/reference/here.md) finds the
project root from the working directory, once, when the package is
loaded. This works for most projects, see
[`vignette("here")`](https://here.r-lib.org/dev/articles/here.md). This
article shows two ways to declare the project root: a `.here` file per
project, or, for even more control, a call to
[`here::i_am()`](https://here.r-lib.org/dev/reference/i_am.md) in each
script or report. The `.here` file marks the root for sessions that
start in the project or below. Only a check in the script itself, such
as [`here::i_am()`](https://here.r-lib.org/dev/reference/i_am.md),
protects a script that runs from elsewhere.

## Mark the project with a `.here` file

A `.here` file declares the project root once for the whole project,
without a call in each script.
[`set_here()`](https://here.r-lib.org/dev/reference/set_here.md) creates
the file, by default in the working directory.

The first use is a directory without any marker. To start, let’s create
a temporary project for demonstration:

``` r

folder_path <- file.path(tempfile(), "folder")
dir.create(file.path(folder_path, "scripts"), recursive = TRUE)
writeLines('print("Hello, world!")', file.path(folder_path, "scripts", "script.R"))
fs::dir_tree(folder_path)
#> /tmp/RtmpmNRmDj/file2b8c775f4186/folder
#> └── scripts
#>     └── script.R
```

When starting in the `scripts` directory, the here package does not find
any project, and falls back to the working directory:

``` r

library(here)
#> here() starts at /tmp/RtmpmNRmDj/file2b8c775f4186/folder/scripts
```

Use [`set_here()`](https://here.r-lib.org/dev/reference/set_here.md) to
define the project root:

``` r

here::set_here(folder_path)
#> Created file .here in /tmp/RtmpmNRmDj/file2b8c775f4186/folder . To use it, start a new R session in that directory, or call `here::i_am(".here")` in this session.
fs::dir_tree(folder_path, all = TRUE)
#> /tmp/RtmpmNRmDj/file2b8c775f4186/folder
#> ├── .here
#> └── scripts
#>     └── script.R
```

A new session that starts in `scripts/` finds the file:

``` r

library(here)
#> here() starts at /tmp/RtmpmNRmDj/file2b8c775f4186/folder
```

As of here 1.1.0, the file also takes precedence over the other markers
that are listed in
[`vignette("here")`](https://here.r-lib.org/dev/articles/here.md). The
next example creates a project with a `.here` file and a Quarto project
in a subdirectory:

``` r

survey_path <- file.path(tempfile(), "survey")
dir.create(file.path(survey_path, "report"), recursive = TRUE)
writeLines(character(), file.path(survey_path, "report", "_quarto.yml"))
here::set_here(survey_path)
#> Created file .here in /tmp/RtmpmNRmDj/file2b8c235af9cd/survey . To use it, start a new R session in that directory, or call `setwd("/tmp/RtmpmNRmDj/file2b8c235af9cd/survey")` and then `here::i_am(".here")` in this session.
fs::dir_tree(survey_path, all = TRUE)
#> /tmp/RtmpmNRmDj/file2b8c235af9cd/survey
#> ├── .here
#> └── report
#>     └── _quarto.yml
```

A new session that starts in `survey/` finds the file:

``` r

library(here)
#> here() starts at /tmp/RtmpmNRmDj/file2b8c235af9cd/survey
dr_here()
#> here() starts at /tmp/RtmpmNRmDj/file2b8c235af9cd/survey.
#> - This directory contains a file '.here'
#> - Initial working directory: /tmp/RtmpmNRmDj/file2b8c235af9cd/survey
#> - Current working directory: /tmp/RtmpmNRmDj/file2b8c235af9cd/survey
```

The file decides even when a directory nearer to the working directory
has another marker. A new session that starts in `survey/report/` passes
over `_quarto.yml`, with an explicit message:

``` r

library(here)
#> here() starts at /tmp/RtmpmNRmDj/file2b8c235af9cd/survey
#> - The '.here' file in this directory takes precedence over /tmp/RtmpmNRmDj/file2b8c235af9cd/survey/report, which contains a file '_quarto.yml'
```

[`dr_here()`](https://here.r-lib.org/dev/reference/dr_here.md) shows the
same line. Without a `.here` file in the working directory or above, the
nearest of the other markers decides, which is `_quarto.yml` in this
example. See
[`vignette("nested-projects")`](https://here.r-lib.org/dev/articles/nested-projects.md)
for more on a project that lives inside another one.

See the rprojroot package for criteria of your own, with an introduction
in
[`vignette("rprojroot", package = "rprojroot")`](https://rprojroot.r-lib.org/articles/rprojroot.html).

## A script that runs outside its project

A `.here` file does not help when a script runs in a session that did
not start in its project.
[`here()`](https://here.r-lib.org/dev/reference/here.md) then goes wrong
without notice.

This example uses the demo project from
[`vignette("here")`](https://here.r-lib.org/dev/articles/here.md):

    #> /home/runner/work/_temp/Library/here/demo-project
    #> ├── analysis
    #> │   └── report.Rmd
    #> ├── data
    #> │   └── penguins.csv
    #> ├── demo-project.Rproj
    #> └── prepare
    #>     └── penguins.R

If you open `demo-project.Rproj` first, and then run
`prepare/penguins.R`, the script runs as desired. However,
double-clicking `penguins.R` in the file manager opens it in whatever
project or directory happens to be active, in this example another
project:

``` r

getwd()
#> [1] "/tmp/RtmpmNRmDj/file2b8c6fbc69a6/other-project"
library(here)
#> here() starts at /tmp/RtmpmNRmDj/file2b8c6fbc69a6/other-project
here("data", "penguins.csv")
#> [1] "/tmp/RtmpmNRmDj/file2b8c6fbc69a6/other-project/data/penguins.csv"
```

The path points into the other project, without any error or warning. A
script that uses it fails later, or it reads or overwrites a file of the
same name that belongs to the other project.

### Stop early with `file.exists()`

Even if you always work inside a project, your collaborators may not be
aware. To give an early warning when this situation arises, use the
following pattern in your scripts and reports:

``` r

if (!file.exists(here("prepare/penguins.R"))) {
  stop("Please open demo-project.Rproj to run this script.")
}
#> Error:
#> ! Please open demo-project.Rproj to run this script.
```

The check passes in every project that has a file at this path. The
following section describes the built-in method to achieve this kind of
control.

## Declare the location of a script with `i_am()`

[`here::i_am()`](https://here.r-lib.org/dev/reference/i_am.md) takes the
path to the current script or report, relative to the project root.
Unlike the check above, which tests the root that here found when it was
loaded, it looks for the file from the current working directory upward,
and sets the project root. Called at the top of the script, it turns the
situation above into an early and clear error:

``` r

here::i_am("prepare/penguins.R")
#> Error:
#> ! Could not find associated project in working directory or any parent directory.
#> - Path in project: prepare/penguins.R
#> - Current working directory: /tmp/RtmpmNRmDj/file2b8c6fbc69a6/other-project
#> Please open the project associated with this file and try again.
```

In a session that starts in the demo project, the same call succeeds and
shows the project root:

``` r

here::i_am("prepare/penguins.R")
#> here() starts at /home/runner/work/_temp/Library/here/demo-project
library(here)
here("data", "penguins.csv")
#> [1] "/home/runner/work/_temp/Library/here/demo-project/data/penguins.csv"
```

[`i_am()`](https://here.r-lib.org/dev/reference/i_am.md) looks for
`prepare/penguins.R` in the working directory and then in each of its
parent directories in turn. The first directory that contains this file
at this exact path becomes the project root. The markers that here looks
for otherwise play no role. [`library(here)`](https://here.r-lib.org/)
shows no message of its own after
[`i_am()`](https://here.r-lib.org/dev/reference/i_am.md).
[`dr_here()`](https://here.r-lib.org/dev/reference/dr_here.md) gives the
file as the reason:

``` r

dr_here()
#> here() starts at /home/runner/work/_temp/Library/here/demo-project.
#> - This directory contains a file 'prepare/penguins.R'
#> - Initial working directory: /home/runner/work/_temp/Library/here/demo-project
#> - Current working directory: /home/runner/work/_temp/Library/here/demo-project
```

Add the call at the top of each script, and in the first chunk of each
report. The path can be given in one piece or as several components, as
for [`here()`](https://here.r-lib.org/dev/reference/here.md):

``` r

here::i_am("prepare", "penguins.R")
#> here() starts at /home/runner/work/_temp/Library/here/demo-project
```

### When the file moves

The call states where the file lives, so it must change when the file is
renamed or moved within the project. Until then,
[`i_am()`](https://here.r-lib.org/dev/reference/i_am.md) fails with the
error shown above, or finds another directory that happens to contain a
file at the old relative path.

### The same path in two projects

[`i_am()`](https://here.r-lib.org/dev/reference/i_am.md) accepts any
project that has a file at the given path. Suppose that the other
project has a `prepare/penguins.R` file of its own:

``` r

dir.create(file.path(other_path, "prepare"))
writeLines('here::i_am("prepare/penguins.R")', file.path(other_path, "prepare", "penguins.R"))
```

In a session that starts in the other project, the call
`here::i_am("prepare/penguins.R")` from above succeeds, with the wrong
project root:

``` r

here::i_am("prepare/penguins.R")
#> here() starts at /tmp/RtmpmNRmDj/file2b8c6fbc69a6/other-project
```

The `uuid` argument guards against a different file at the same path,
not against a copy or a second clone of the same project. With it,
[`i_am()`](https://here.r-lib.org/dev/reference/i_am.md) also requires
that the first 100 lines of the file contain the given string. The
string is part of the call, so a file that calls
[`i_am()`](https://here.r-lib.org/dev/reference/i_am.md) in its first
100 lines contains it. This is the first line of `prepare/penguins.R` in
the demo project:

    here::i_am("prepare/penguins.R", uuid = "115147ca-fedd-42ca-8650-2cb3dad0aebc")

The file in the other project does not contain this string, and the call
fails:

``` r

here::i_am("prepare/penguins.R", uuid = "115147ca-fedd-42ca-8650-2cb3dad0aebc")
#> Error:
#> ! Could not find associated project in working directory or any parent directory.
#> - Path in project: prepare/penguins.R
#> - File must contain: 115147ca-fedd-42ca-8650-2cb3dad0aebc
#> - Current working directory: /tmp/RtmpmNRmDj/file2b8c6fbc69a6/other-project
#> Please open the project associated with this file and try again.
```

Use
[`uuid::UUIDgenerate()`](https://rdrr.io/pkg/uuid/man/UUIDgenerate.html)
to create a universally unique identifier:

``` r

uuid::UUIDgenerate()
#> [1] "4f1a4a81-8c5b-4bc2-89ca-d55bb4c1ea2b"
```

Each file needs an identifier of its own: create a new one when you save
a script or report under a new name. The `uuid` argument is
experimental, see
[`?here::i_am`](https://here.r-lib.org/dev/reference/i_am.md).

### Change the project root

Each call to [`i_am()`](https://here.r-lib.org/dev/reference/i_am.md)
that succeeds sets the project root again, and a call that fails keeps
the previous root.

It is advisable to [start a fresh R
session](https://rstats.wtf/source-and-blank-slates) as often as
possible, especially before focusing on another project. There still may
be legitimate cases when it is desirable to reset the project root.

To start, let’s create a temporary project for demonstration:

``` r

temp_project_path <- tempfile()
dir.create(temp_project_path)
scripts_path <- file.path(temp_project_path, "scripts")
dir.create(scripts_path)
script_path <- file.path(scripts_path, "script.R")
writeLines(
  c(
    'here::i_am("scripts/script.R")',
    'print("Hello, world!")'
  ),
  script_path
)
fs::dir_tree(temp_project_path)
#> /tmp/RtmpmNRmDj/file2b8c29998e64
#> └── scripts
#>     └── script.R
writeLines(readLines(script_path))
#> here::i_am("scripts/script.R")
#> print("Hello, world!")
```

The `script.R` file contains a call to
[`here::i_am()`](https://here.r-lib.org/dev/reference/i_am.md) to
declare its location. Running it from the current working directory will
fail:

``` r

source(script_path, echo = TRUE)
#> 
#> > here::i_am("scripts/script.R")
#> Error:
#> ! Could not find associated project in working directory or any parent directory.
#> - Path in project: scripts/script.R
#> - Current working directory: /tmp/RtmpmNRmDj/file2b8c6fbc69a6/other-project
#> Please open the project associated with this file and try again.
```

To reset the project root mid-session, change the working directory with
[`setwd()`](https://rdrr.io/r/base/getwd.html). Now, the subsequent call
to [`here::i_am()`](https://here.r-lib.org/dev/reference/i_am.md) from
within `script.R` works:

``` r

setwd(temp_project_path)
```

``` r

source(script_path, echo = TRUE)
#> 
#> > here::i_am("scripts/script.R")
#> here() starts at /tmp/RtmpmNRmDj/file2b8c29998e64
#> 
#> > print("Hello, world!")
#> [1] "Hello, world!"
```

To reiterate: a fresh session is almost always the better, cleaner,
safer, and more robust solution. Use this approach only as a last
resort.

### Long-running sessions

In some workflows, interactive sessions are expensive to restart. The
[`i_am()`](https://here.r-lib.org/dev/reference/i_am.md) function can be
used to change the project root for such sessions. Change the working
directory to the project, use
[`set_here()`](https://here.r-lib.org/dev/reference/set_here.md) to
create a `.here` file, and call `here::i_am(".here")`. (The advantage of
using a file named `.here` is that the root is more likely to be found
the next time.)

The session below started in the other project, and the work then moved
to a new directory:

``` r

library(here)
#> here() starts at /tmp/RtmpmNRmDj/file2b8c6fbc69a6/other-project
new_path <- file.path(tempfile(), "new-project")
dir.create(new_path, recursive = TRUE)
```

``` r

setwd(new_path)
here()
#> [1] "/tmp/RtmpmNRmDj/file2b8c6fbc69a6/other-project"
here::set_here()
#> Created file .here in /tmp/RtmpmNRmDj/file2b8c773cb23e/new-project . To use it, start a new R session in that directory, or call `here::i_am(".here")` in this session.
here::i_am(".here")
#> here() starts at /tmp/RtmpmNRmDj/file2b8c773cb23e/new-project
here()
#> [1] "/tmp/RtmpmNRmDj/file2b8c773cb23e/new-project"
```

These lines are for the console only: a script or report declares its
own path with [`i_am()`](https://here.r-lib.org/dev/reference/i_am.md).
