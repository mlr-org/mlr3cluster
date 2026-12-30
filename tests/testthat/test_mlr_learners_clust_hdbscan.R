skip_if_not_installed("dbscan")

test_that("autotest", {
  learner = lrn("clust.hdbscan", minPts = 5L)
  expect_learner(learner)
  result = run_autotest(learner)
  expect_true(result, info = result$error)
})

test_that("paramtest", {
  learner = lrn("clust.hdbscan")
  result = run_paramtest(learner, dbscan::hdbscan, exclude = "x", tag = "train")
  expect_true(result, info = result$error)
})

test_that("Learner properties are respected", {
  task = tsk("usarrests")
  learner = lrn("clust.hdbscan", minPts = 5L)
  expect_learner(learner, task)

  # test on multiple paramsets
  parset_list = list(
    list(),
    list(minPts = 5L, min_cluster_size = 10L),
    list(minPts = 5L, gen_hdbscan_tree = TRUE),
    list(minPts = 5L, gen_simplified_tree = TRUE),
    list(minPts = 5L, gen_hdbscan_tree = TRUE, gen_simplified_tree = TRUE)
  )

  for (parset in parset_list) {
    learner$param_set$values = parset

    p = learner$train(task)$predict(task)
    expect_class(learner$native_model, "hdbscan")
    expect_prediction_clust(p, learner)
  }
})

test_that("predicting works when all training observations are noise", {
  task = tsk("usarrests")
  learner = lrn("clust.hdbscan", minPts = 45L)$train(task)
  expect_identical(learner$assignments, integer(task$nrow))
  expect_identical(learner$predict(task)$partition, integer(task$nrow))
})
