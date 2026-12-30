skip_if_not_installed("e1071")
skip_if_not_installed("clue")

test_that("autotest", {
  learner = lrn("clust.cmeans")
  expect_learner(learner)
  result = run_autotest(learner)
  expect_true(result, info = result$error)
})

test_that("paramtest", {
  learner = lrn("clust.cmeans")
  result = run_paramtest(learner, e1071::cmeans, exclude = c("x", "weights"), tag = "train")
  expect_true(result, info = result$error)
})

test_that("Learner properties are respected", {
  task = tsk("usarrests")
  learner = lrn("clust.cmeans")
  expect_learner(learner, task)

  # test on multiple paramsets
  centers = data.table(
    Assault = c(100L, 200L, 150L, 300L),
    Murder = c(11, 3, 10, 5),
    Rape = c(20, 18, 10, 26),
    UrbanPop = c(60L, 54L, 53L, 69L)
  )

  parset_list = list(
    list(centers = 2L),
    list(centers = centers),
    list(centers = as.matrix(centers)),
    list(centers = 2L, dist = "manhattan", m = 3)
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

test_that("weights are respected", {
  data = tsk("usarrests")$data()
  tasks = weighted_tasks(data)
  learner = lrn("clust.cmeans", centers = data[c(1L, 6L)], iter.max = 1000L)

  centers = learner$train(tasks$weighted)$model$centers
  expect_equal(centers, learner$train(tasks$repeated)$model$centers, tolerance = 1e-4)

  learner$use_weights = "ignore"
  unweighted = learner$train(tasks$weighted)$model$centers
  expect_equal(unweighted, learner$train(tsk("usarrests"))$model$centers)
  expect_false(isTRUE(all.equal(centers, unweighted, tolerance = 1e-4)))
})

test_that("weights are subset during resampling", {
  task = weighted_tasks(tsk("usarrests")$data())$weighted
  expect_no_error(resample(task, lrn("clust.cmeans"), rsmp("cv", folds = 3L)))
})
