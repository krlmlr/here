test_that("no object is created with rprojroot before the package is loaded", {
  # The scan finds the objects that `.onLoad()` creates, so the check below is not vacuous.
  expect_true("is_here" %in% rprojroot_closures(asNamespace("here")))

  expect_identical(rprojroot_closures(build_time_env()), character())
})
