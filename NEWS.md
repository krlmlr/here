<!-- NEWS.md is maintained by https://fledge.cynkra.com, contributors should not edit this file -->

# here 1.1.0 (2027-01-04)

## Breaking changes

- A `.here` file in the working directory or in a parent directory now takes precedence over all other root markers, also over one in a nearer directory, so the project root changes for sessions that start in or below a nested project, such as a Quarto site or an R package, with a `.here` file further up. In that case, the startup message and `dr_here()` name the overridden directory, but `here::here()` without attaching the package changes the root silently. To keep the old root, remove the `.here` file if you do not need it, call `here::i_am()` in your scripts and reports, or create a `.here` file in the intended root.

  ```r
  # Session started in study/website/, with study/.here and study/website/_quarto.yml
  library(here)
  #> here() starts at /path/to/study
  #> - The '.here' file in this directory takes precedence over /path/to/study/website, which contains a file '_quarto.yml'

  # Make study/website/ the project root again, from the next session on
  set_here()
  #> Created file .here in /path/to/study/website . To use it, start a new R session in that directory, or call `here::i_am(".here")` in this session.
  ```

## Features

- `dr_here()` returns the text of its message invisibly (#159).

- `i_am()` accepts the path of the current script or report as several components, like `here()`; a single argument named `path` still works (#67).

  ```r
  # These two calls declare the same file
  here::i_am("analysis", "report.Rmd")
  here::i_am("analysis/report.Rmd")
  ```

- `set_here()` is again a supported way to mark the project root, and its help page explains how the `.here` file works and has an example.

- `set_here()` says how to use the `.here` file in a new or in the running R session.

## Bug fixes

- `dr_here()` gives the reason that applied when the project root was determined, even if marker files have changed since.

- `set_here()` gives a clear error if `path` is not an existing directory, also for `set_here("")`, which previously tried to create `.here` in the root of the file system.

- `set_here()` stops with an error if `.here` in the target directory is a directory.

## Documentation

- The README states the goals and non-goals of the package (#200).

- The README lists the files and directories that mark the project root.

- The README shows how to install the development version with `pak::pak()` (#190).

- The vignettes describe how to use here in Positron and VS Code, next to RStudio.

- `?here`, `?i_am`, the README, and the vignettes present `here()` as the starting point and `i_am()` as an optional step for more control, and the new `vignette("declare-root")` and `vignette("nested-projects")` cover declaring the project root and projects inside other projects (#132).

- `?here` explains that path components are taken as is, without normalization or checks (#95).

- `?i_am` consistently calls the `uuid` argument by its name, where it said `nonce` in places (#127).


# here 1.0.2 (2025-09-14)

## Features

- Discover VS Code, Quarto and renv projects (#128, #130).

## Chore

- Change maintainer e-mail.

## Documentation

- Fix link to "What they forgot" chapter (@Masterxilo, #101).

- Fixed "heuristics" typo (@t-gummer, #91).


# here 1.0.1 (2020-12-13)

- Adapt to testthat 3.0.1.


# here 1.0.0 (2020-11-15)

## Features

- New `here::i_am()` offers a new recommended way to declare the project root. Instead of relying on special files or directories that indicate the project root, each script and report now can declare its own location relative to the project root (#27).
- `dr_here()` shows the initial and current working directory (#18, #55).

## Documentation

- Improve readme and add "Getting started" vignette (#44, @sharlagelfand). Extend "Getting started" vignette with a detailed description of the behavior and use cases (#55).
- Update `?here` to address conflict with `lubridate::here()` (#37, @nzgwynn).
- New "rmarkdown" vignette (#55).
- `set_here()` is superseded in favor of `here::i_am()` (#61).
- More explicit documentation for the `...` argument to `here()` (#7).

## Internal

- Add testthat tests (#57).
- Use GitHub Actions for checks (#52).
- Requires rprojroot >= 2.0.1.
- Re-license as MIT (#50).
- Added Jennifer Bryan as contributor (#32).


# here 0.1 (2017-01-25)

Initial CRAN release.

- Main function `here()`
    - Uses a fixed root that contains a `.here` file or can be either an RStudio project, an R package, a `remake` project, a Projectile project, or a VCS repository.
    - The root is established at package loading time, and shown with a message.
    - The current working directory is used as a fallback.
- The `set_here()` function creates a `.here` file so that a directory is recognized as root by `here()`.
- The `dr_here()` function explains the reasoning of `here()` for the current session.
