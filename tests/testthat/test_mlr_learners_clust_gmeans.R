skip_if_not_installed("gmeans")

test_that("autotest", {
  learner = lrn("clust.gmeans")
  expect_learner(learner)
  result = run_autotest(learner)
  expect_true(result, info = result$error)
})

test_that("paramtest", {
  learner = lrn("clust.gmeans")
  exclude = c(
    "x", # handled by mlr3
    "centers", # chosen by gmeans::gmeans()
    "nstart" # not exposed
  )
  result = run_paramtest(learner, list(gmeans::gmeans, stats::kmeans), exclude = exclude, tag = "train")
  expect_true(result, info = result$error)

  result = run_paramtest(learner, getS3method("predict", "gmeans"), exclude = c("object", "newdata"), tag = "predict")
  expect_true(result, info = result$error)
})

test_that("Learner properties are respected", {
  task = tsk("usarrests")
  learner = lrn("clust.gmeans")
  expect_learner(learner, task)

  # test on multiple paramsets
  parset_list = list(
    list(),
    list(k_init = 3L, k_max = 8L),
    list(k_init = 2L, k_max = Inf),
    list(k_max = 4L, level = 0.01, iter.max = 20L, algorithm = "Lloyd")
  )

  for (parset in parset_list) {
    learner$param_set$values = parset

    p = learner$train(task)$predict(task)
    expect_prediction_clust(p, learner)
  }
})
