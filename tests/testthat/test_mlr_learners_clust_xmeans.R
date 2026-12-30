skip_on_cran()
skip_if_not_installed("RWeka")

test_that("autotest", {
  learner = lrn("clust.xmeans")
  expect_learner(learner)
  result = run_autotest(learner)
  expect_true(result, info = result$error)
})

test_that("paramtest", {
  learner = lrn("clust.xmeans")
  RWeka::WPM("load-package", "XMeans")
  result = run_paramtest(learner, list(weka_args("weka/clusterers/XMeans")), tag = "train")
  expect_true(result, info = result$error)
})

test_that("C is not reset when other parameters are set", {
  learner = lrn("clust.xmeans", S = 11L)
  learner$train(tsk("usarrests"))
  expect_identical(rJava::.jcall(learner$model$clusterer, "D", "getCutOffFactor"), 0.5)
})

test_that("Learner properties are respected", {
  task = tsk("usarrests")
  learner = lrn("clust.xmeans")
  expect_learner(learner, task)

  # test on multiple paramsets
  parset_list = list(
    list(use_kdtree = TRUE),
    list(L = 2L),
    list(I = 5L),
    list(do_not_check_capabilities = TRUE)
  )

  for (parset in parset_list) {
    learner$param_set$values = parset

    p = learner$train(task)$predict(task)
    expect_prediction_clust(p, learner)
  }
})

test_that("marshaled model can be serialized", {
  task = tsk("usarrests")
  learner = lrn("clust.xmeans")$train(task)
  partition = learner$predict(task)$partition

  learner$marshal()
  learner = unserialize(serialize(learner, NULL))
  learner$unmarshal()
  expect_identical(learner$predict(task)$partition, partition)
})
