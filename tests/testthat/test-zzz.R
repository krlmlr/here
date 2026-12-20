test_that("no object is created with rprojroot before the package is loaded", {
  # The scan finds the objects that `.onLoad()` creates, so the check below is not vacuous.
  expect_true("is_here" %in% rprojroot_closures(asNamespace("here")))

  expect_identical(rprojroot_closures(build_time_env()), character())
})

test_that("the startup message names the directory that a `.here` file takes precedence over", {
  root <- local_tree(c(".here", ".git/", "website/_quarto.yml"))
  local_here(file.path(root, "website"))

  expect_identical(
    startup_message(),
    paste0(
      "here() starts at ", root,
      "\n- The `.here` file in this directory takes precedence over ", root, "/website, ",
      "which contains a file '_quarto.yml'\n"
    )
  )
})

test_that("the startup message is one line if no `.here` file takes precedence", {
  root <- local_tree(c(".git/", "website/_quarto.yml"))

  # The nearest marker
  local_here(file.path(root, "website"))
  expect_identical(startup_message(), paste0("here() starts at ", root, "/website\n"))

  # A `.here` file next to another marker
  file.create(file.path(root, "website", ".here"))
  local_here(file.path(root, "website"))
  expect_identical(startup_message(), paste0("here() starts at ", root, "/website\n"))

  # No marker
  empty <- local_tree(character())
  local_here(empty)
  expect_identical(startup_message(), paste0("here() starts at ", empty, "\n"))
})
