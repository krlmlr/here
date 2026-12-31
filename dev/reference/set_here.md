# Add a marker file to a project

`set_here()` creates an empty file named `.here`, by default in the
current directory. This file is one of the markers by which here finds
the project root. Use it to mark the root of a project explicitly.

## Usage

``` r
set_here(path = ".", verbose = TRUE)
```

## Arguments

- path:

  `[character(1)]`  
  Existing directory where to create `.here` file, defaults to the
  current directory.

- verbose:

  `[logical(1)]`  
  Verbose output, defaults to `TRUE`.

## Value

The absolute path of the `.here` file, a character scalar, invisibly.

## Details

When the package is loaded, here searches for a marker and takes the
directory that holds it as the project root. The search starts in the
working directory and walks up, and a `.here` file takes precedence over
other markers.

The search runs only once, and `set_here()` does not change the project
root of the running session. To use the file, start a new R session in
its directory, or call `here::i_am(".here")` there.

Call [`i_am()`](https://here.r-lib.org/dev/reference/i_am.md) at the top
of a script or report to declare the root there instead, whatever the
markers say. Call
[`dr_here()`](https://here.r-lib.org/dev/reference/dr_here.md) to see
which marker was used.

## Examples

``` r
# A temporary directory stands in for a project without a marker.
project <- tempfile("project")
dir.create(project)
old <- setwd(project)

set_here()
#> Created file .here in /tmp/Rtmpy9a7zi/project21ad1e35c81b . To use it, start a new R session in that directory, or call `here::i_am(".here")` in this session.
list.files(all.files = TRUE, no.. = TRUE)
#> [1] ".here"

# An existing file is kept.
set_here()
#> File .here already exists in /tmp/Rtmpy9a7zi/project21ad1e35c81b . To use it, start a new R session in that directory, or call `here::i_am(".here")` in this session.

# Cleanup
setwd(old)
unlink(project, recursive = TRUE)

if (FALSE) { # \dontrun{
# In the root directory of your project:
set_here()
} # }
```
