skip_if_not_installed("dbscan")

test_that("autotest", {
  learner = lrn("clust.optics", eps = 1, eps_cl = 1)
  expect_learner(learner)
  result = run_autotest(learner)
  expect_true(result, info = result$error)
})

test_that("paramtest", {
  learner = lrn("clust.optics")
  exclude = c(
    "x", # handled by mlr3
    "object", # the fitted model
    "query", # only for neighbor searches
    "sort" # only for neighbor searches
  )
  result = run_paramtest(
    learner,
    list(dbscan::optics, dbscan::extractDBSCAN, dbscan::frNN),
    exclude = exclude,
    tag = "train"
  )
  expect_true(result, info = result$error)
})

test_that("Learner properties are respected", {
  task = tsk("usarrests")
  learner = lrn("clust.optics")
  expect_learner(learner, task)

  # test on multiple paramsets
  parset_list = list(
    list(eps_cl = 25),
    list(eps = 50, eps_cl = 20),
    list(eps_cl = 25, search = "linear"),
    list(eps_cl = 25, search = "bdtree", shrinkRule = "centroid")
  )

  for (parset in parset_list) {
    learner$param_set$values = parset

    p = learner$train(task)$predict(task)
    expect_class(learner$native_model, "optics")
    expect_prediction_clust(p, learner)
  }
})

test_that("predicting works when all training observations are noise", {
  task = tsk("usarrests")
  learner = lrn("clust.optics", eps_cl = 0.01)$train(task)
  expect_identical(learner$assignments, integer(task$nrow))
  expect_identical(learner$predict(task)$partition, integer(task$nrow))
})
