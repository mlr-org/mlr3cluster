skip_if_not_installed("RWeka")
skip_on_cran()

test_that("autotest", {
  learner = lrn("clust.em")
  expect_learner(learner)
  result = run_autotest(learner)
  expect_true(result, info = result$error)
})

test_that("paramtest", {
  learner = lrn("clust.em")
  result = run_paramtest(learner, list(weka_args("weka/clusterers/EM")), tag = "train")
  expect_true(result, info = result$error)
})

test_that("Learner properties are respected", {
  task = tsk("usarrests")
  learner = lrn("clust.em")
  expect_learner(learner, task)

  # test on multiple paramsets
  parset_list = list(
    list(I = 200L, num_slots = 5L),
    list(output_debug_info = TRUE, K = 5L),
    list(M = 1e-3, ll_iter = 1L, ll_cv = 1L),
    list(do_not_check_capabilities = TRUE),
    list(O = TRUE)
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

test_that("logical features are encoded the same way in train and predict", {
  task = as_task_clust(data.table(x = seq_len(20L) / 100, lgl = rep(c(TRUE, FALSE), 10L)))
  learner = lrn("clust.em")$train(task)
  rows = which(task$data()$lgl)
  expect_identical(learner$predict(task, row_ids = rows)$partition, learner$assignments[rows])
})
