skip_if_not_installed("ClusterR")

test_that("autotest", {
  learner = lrn("clust.MBatchKMeans")
  expect_learner(learner)
  result = run_autotest(learner)
  expect_true(result, info = result$error)
})

test_that("paramtest", {
  learner = lrn("clust.MBatchKMeans")
  result = run_paramtest(learner, ClusterR::MiniBatchKmeans, exclude = "data", tag = "train")
  expect_true(result, info = result$error)

  exclude = c(
    "data", # handled by mlr3
    "CENTROIDS", # the fitted model
    "fuzzy" # set by the predict type
  )
  result = run_paramtest(learner, ClusterR::predict_KMeans, exclude = exclude, tag = "predict")
  expect_true(result, info = result$error)
})

test_that("Learner properties are respected", {
  task = tsk("usarrests")
  learner = lrn("clust.MBatchKMeans")
  expect_learner(learner, task)

  # test on multiple paramsets
  centers = as.matrix(data.table(
    Assault = c(100L, 200L, 150L, 300L),
    Murder = c(11, 3, 10, 5),
    Rape = c(20, 18, 10, 26),
    UrbanPop = c(60L, 54L, 53L, 69L)
  ))

  parset_list = list(
    list(clusters = 2L),
    list(clusters = 4L, CENTROIDS = centers, initializer = "random"),
    list(clusters = 2L, early_stop_iter = 20L, batch_size = 15L, tol = 1e-03)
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

test_that("centroids are matched to features by name", {
  data = data.frame(z = c(10, 11, 100, 101), a = 1:4)
  learner = lrn(
    "clust.MBatchKMeans",
    clusters = 2L,
    CENTROIDS = as.matrix(data[c(1L, 4L), ]),
    batch_size = 4L,
    max_iters = 1L
  )
  learner$train(as_task_clust(data))
  expect_identical(learner$assignments, c(1L, 1L, 2L, 2L))
})
