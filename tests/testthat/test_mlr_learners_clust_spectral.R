skip_if_not_installed("kernlab")

test_that("autotest", {
  learner = lrn("clust.specc")
  expect_learner(learner)
  result = run_autotest(learner)
  expect_true(result, info = result$error)
})

test_that("paramtest", {
  learner = lrn("clust.specc")
  exclude = c(
    "x", # handled by mlr3
    "na.action", # not exposed
    "kpar", # built from the kernel parameters
    "sigma", # passed in `kpar`
    "degree", # passed in `kpar`
    "scale", # passed in `kpar`
    "offset", # passed in `kpar`
    "order" # passed in `kpar`
  )
  result = run_paramtest(learner, s4_local(getMethod(kernlab::specc, "matrix")), exclude = exclude, tag = "train")
  expect_true(result, info = result$error)
})

test_that("Learner properties are respected", {
  task = tsk("usarrests")
  learner = lrn("clust.specc")
  expect_learner(learner, task)

  parset_list = list(
    list(centers = 2L, kernel = "polydot", degree = 2L),
    list(centers = 3L, kernel = "rbfdot"),
    list(centers = 3L, kernel = "vanilladot")
  )

  for (parset in parset_list) {
    learner$param_set$values = parset

    p = suppressWarnings(learner$train(task)$predict(task))
    expect_prediction_clust(p, learner)
  }
})

test_that("kernel is used without kernel parameters", {
  task = tsk("usarrests")
  learner = lrn("clust.specc", kernel = "vanilladot")
  learner$train(task)
  expect_class(kernlab::kernelf(learner$model), "vanillakernel")
})

test_that("predict on training data matches assignments", {
  task = tsk("usarrests")
  learner = lrn("clust.specc", centers = 3L)
  learner$train(task)
  p = suppressWarnings(learner$predict(task))
  expect_identical(p$partition, learner$assignments)
})
