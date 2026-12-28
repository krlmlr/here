# Declare location of current script or report

A call to `here::i_am("<project-relative path>.<ext>")` at the top of
your R script or in the first chunk of your rmarkdown document declares
where this file lives in the project. The call is optional:
[`here()`](https://here.r-lib.org/dev/reference/here.md) often finds the
right project root without this call. With it, subsequent calls to
[`here()`](https://here.r-lib.org/dev/reference/here.md) will refer to
the implied project root. If the current working directory is outside of
the project where the script or report is intended to run, the call will
fail with a descriptive message.

## Usage

``` r
i_am(..., uuid = NULL)
```

## Arguments

- ...:

  `[character(1)]`  
  The path to the current script or report, relative to the project
  root, as one or more unnamed components. The components are joined
  with [`file.path()`](https://rdrr.io/r/base/file.path.html) and taken
  as is, like the arguments to
  [`here()`](https://here.r-lib.org/dev/reference/here.md):
  `i_am("analysis", "report.Rmd")` and `i_am("analysis/report.Rmd")`
  declare the same file. Passing an absolute path raises an error. A
  single argument named `path` is still accepted, for compatibility with
  calls written for earlier versions. Arguments must otherwise be
  unnamed.

- uuid:

  `[character(1)]`  
  **\[experimental\]**

  If not `NULL`, a unique string that is matched against the first 100
  lines of the file. Use
  [`uuid::UUIDgenerate()`](https://rdrr.io/pkg/uuid/man/UUIDgenerate.html)
  to create a unique string that can be used as a `uuid` argument.

## Value

This function is called for its side effects.

## Details

Without this call,
[`here()`](https://here.r-lib.org/dev/reference/here.md) uses the
project root that was found from the working directory when the package
was loaded, and gives no error when the script runs from outside its
project. The `i_am()` function offers a stronger way to define the
project root: it will ensure that the project root actually contains a
file in that location, optionally checking for file contents that
uniquely identify the file via the `uuid` argument.

`i_am()` has no means of determining whether the path it is given is
that of the file that is running. It looks for a file with this relative
path, in the working directory and then in each parent directory in
turn, and takes the first directory where it finds one as the project
root. With `uuid`, only a file that contains this string in its first
100 lines counts. Any file that identifies the project can therefore be
named: `here::i_am(".here")` declares the directory of the nearest
`.here` file, see
[`vignette("declare-root")`](https://here.r-lib.org/dev/articles/declare-root.md).

After the script or report is renamed or moved within the project, this
function fails or gives the wrong root. Update the `i_am()` call to
reflect the new location. If you use the `uuid` argument for extra
safety, be sure to change it when you save an existing script or report
under a new name.

## Examples

``` r
if (FALSE) { # \dontrun{
here::i_am("prepare/penguins.R")
here::i_am("prepare", "penguins.R")
here::i_am("analysis/report.Rmd", uuid = "f9e884084b84794d762a535f3facec85")
} # }
```
