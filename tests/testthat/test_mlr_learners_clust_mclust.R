skip_if_not_installed("mclust")

test_that("autotest", {
  learner = lrn("clust.mclust")
  expect_learner(learner)
  result = run_autotest(learner)
  expect_true(result, info = result$error)
})

test_that("paramtest", {
  learner = lrn("clust.mclust")
  result = run_paramtest(learner, mclust::Mclust, exclude = "data", tag = "train")
  expect_true(result, info = result$error)
})

test_that("Learner properties are respected", {
  task = tsk("usarrests")
  learner = lrn("clust.mclust")
  expect_learner(learner, task)

  # test on multiple paramsets
  parset_list = list(
    list(G = 1:4, modelNames = "EII"),
    list(initialization = list(noise = 1)),
    list(G = 3)
  )

  for (type in c("partition", "prob")) {
    learner$predict_type = type
    for (parset in parset_list) {
      learner$param_set$values = parset

      p = learner$train(task)$predict(task)
      expect_prediction_clust(p, learner)
    }
  }
})
