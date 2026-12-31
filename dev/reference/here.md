# Find your files

`here()` uses reasonable heuristics to find your project's files, based
on the current working directory at the time when the package is loaded.
Use it as a drop-in replacement for
[`file.path()`](https://rdrr.io/r/base/file.path.html) to locate the
files relative to your project root.

## Usage

``` r
here(...)
```

## Arguments

- ...:

  `[character]`  
  Path components below the project root. Call `here()` without
  arguments to get the project root itself. Each argument should be a
  string containing one or more path components separated by a forward
  slash `"/"`.

## Value

A character vector of paths, built with
[`file.path()`](https://rdrr.io/r/base/file.path.html) from the project
root and the components in `...`. The project root is not prepended if
the first component is an absolute path.

## Details

The path components are taken as is. Relative components are joined to
the project root with
[`file.path()`](https://rdrr.io/r/base/file.path.html) and are neither
normalized nor checked. An empty string yields a doubled separator:
`here("a", "", "b")` ends in `a//b`. A zero-length argument such as
`NULL` yields `character(0)`. A longer vector gives one path per
element, and only arguments of length one are recycled. Drop empty
components before the call. On the result,
[`fs::path_tidy()`](https://fs.r-lib.org/reference/path_tidy.html)
collapses repeated separators and drops a trailing one, and
[`fs::path_norm()`](https://fs.r-lib.org/reference/path_math.html) also
resolves `..`.

This package is intended for interactive use. Use
[`rprojroot::has_file()`](https://rprojroot.r-lib.org/reference/root_criterion.html)
or the other functions in the rprojroot package for more control, or for
package development.

If `here()` raises an error or otherwise behaves unexpectedly, you may
have attached plyr or another package after here. Correct this using
[the conflicted package](https://conflicted.r-lib.org/), or use
`here::here("data", "df.rda")`.

## Project root

The project root is determined once, when the package is loaded,
starting from the working directory at that time. It is the nearest
directory, the working directory or one of its parents, that satisfies
at least one of the following conditions:

- contains a file `.here`

- contains a file matching `[.]Rproj$` with contents matching
  `^Version: ` in the first line

- contains a file `.vscode/settings.json`

- contains a file `_quarto.yml`

- contains a file `renv.lock` with contents matching `"Packages":\s*\{`

- contains a file `DESCRIPTION` with contents matching `^Package: `

- contains a file `remake.yml`

- contains a file `.projectile`

- contains a directory `.git`

- contains a file `.git` with contents matching `^gitdir: `

- contains a directory `.svn`

The `.here` file is special: if one exists in the working directory or
in a parent directory, the other conditions are ignored. If no directory
satisfies a condition, the working directory is the project root.

A call to
`here::`[`i_am()`](https://here.r-lib.org/dev/reference/i_am.md) in a
script or report declares the project root instead, and takes precedence
over all of the above. Although not recommended, the project root can be
changed by calling
[`here::i_am()`](https://here.r-lib.org/dev/reference/i_am.md) again.

[`dr_here()`](https://here.r-lib.org/dev/reference/dr_here.md) shows the
project root and the reason why it was chosen.

## Examples

``` r
here()
#> [1] "/home/runner/work/here/here"
if (FALSE) { # \dontrun{
here("some", "path", "below", "your", "project", "root.txt")
here("some/path/below/your/project/root.txt")
} # }
```
