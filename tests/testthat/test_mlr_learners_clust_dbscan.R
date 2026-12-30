skip_if_not_installed("dbscan")

test_that("autotest", {
  learner = lrn("clust.dbscan", eps = 1)
  expect_learner(learner)
  result = run_autotest(learner)
  expect_true(result, info = result$error)
})

test_that("paramtest", {
  learner = lrn("clust.dbscan")
  exclude = c(
    "x", # handled by mlr3
    "weights", # handled by mlr3
    "query", # only for neighbor searches
    "sort" # only for neighbor searches
  )
  result = run_paramtest(learner, list(dbscan::dbscan, dbscan::frNN), exclude = exclude, tag = "train")
  expect_true(result, info = result$error)
})

test_that("Learner properties are respected", {
  task = tsk("usarrests")
  learner = lrn("clust.dbscan", eps = 25)
  expect_learner(learner, task)

  # test on multiple paramsets
  parset_list = list(
    list(eps = 25),
    list(eps = 25, minPts = 10L),
    list(eps = 25, search = "linear"),
    list(eps = 25, search = "bdtree", shrinkRule = "centroid")
  )

  for (parset in parset_list) {
    learner$param_set$values = parset

    p = learner$train(task)$predict(task)
    expect_class(learner$native_model, "dbscan_fast")
    expect_prediction_clust(p, learner)
  }
})

test_that("predicting works when all training observations are noise", {
  task = tsk("usarrests")
  learner = lrn("clust.dbscan", eps = 0.01)$train(task)
  expect_identical(learner$assignments, integer(task$nrow))
  expect_identical(learner$predict(task)$partition, integer(task$nrow))
})

test_that("weights are respected", {
  tasks = weighted_tasks(tsk("usarrests")$data())
  learner = lrn("clust.dbscan", eps = 20, minPts = 10L)

  weighted = learner$train(tasks$weighted)$assignments
  expect_identical(weighted, learner$train(tasks$repeated)$assignments[tasks$first])

  learner$use_weights = "ignore"
  expect_false(identical(weighted, learner$train(tasks$weighted)$assignments))
})
