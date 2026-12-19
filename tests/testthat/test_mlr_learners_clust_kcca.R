skip_if_not_installed("flexclust")

test_that("autotest", {
  learner = lrn("clust.kcca")
  expect_learner(learner)
  task = generate_tasks(learner)
  learner$train(task[[1L]])
  expect_class(learner$model, "kcca")
  p = learner$predict(task[[1L]])
  expect_prediction_clust(p, learner)
})

test_that("paramtest", {
  learner = lrn("clust.kcca")
  exclude = c(
    "x", # handled by mlr3
    "control", # built from the control parameters
    "ntry", # only used by flexclust::qtclust()
    "min.size", # only used by flexclust::qtclust()
    "subsampling" # only used by flexclust::qtclust()
  )
  result = run_paramtest(
    learner,
    list(flexclust::kcca, slotNames("flexclustControl")),
    exclude = exclude,
    tag = "train"
  )
  expect_true(result, info = result$error)
})

test_that("Learner properties are respected", {
  task = tsk("usarrests")
  learner = lrn("clust.kcca")
  expect_learner(learner, task)

  parset_list = list(
    list(k = 2L),
    list(k = 3L, family = "kmedians"),
    list(k = 3L, family = "angle"),
    list(k = 3L, iter.max = 50L, tolerance = 1e-4),
    list(k = 3L, classify = "simann", simann = c(0.3, 0.95))
  )

  for (parset in parset_list) {
    learner$param_set$values = parset
    p = learner$train(task)$predict(task)
    expect_prediction_clust(p, learner)
  }
})
