skip_if_not_installed("skmeans")

test_that("autotest", {
  learner = lrn("clust.skmeans")
  expect_learner(learner)
  task = generate_tasks(learner)
  learner$train(task[[1L]])
  expect_class(learner$model, "skmeans")
  p = learner$predict(task[[1L]])
  expect_prediction_clust(p, learner)
})

test_that("paramtest", {
  learner = lrn("clust.skmeans")
  exclude = c(
    "x", # handled by mlr3
    "weights", # handled by mlr3
    "control", # built from the control parameters
    learner$param_set$ids(tags = "control") # control parameters, which are not formal arguments
  )
  result = run_paramtest(learner, skmeans::skmeans, exclude = exclude, tag = "train")
  expect_true(result, info = result$error)
})

test_that("Learner properties are respected", {
  task = tsk("usarrests")
  learner = lrn("clust.skmeans")
  expect_learner(learner, task)

  parset_list = list(
    list(k = 2L),
    list(k = 3L, method = "pclust"),
    list(k = 3L, method = "genetic", maxiter = 5L, popsize = 4L),
    list(k = 3L, start = "S"),
    list(k = 3L, method = "pclust", maxchains = 5L),
    list(k = 3L, method = "LIHC", maxchains = 5L)
  )

  for (parset in parset_list) {
    learner$param_set$values = parset
    p = learner$train(task)$predict(task)
    expect_prediction_clust(p, learner)
  }
})

test_that("weights are respected", {
  data = tsk("usarrests")$data()
  tasks = weighted_tasks(data)
  learner = lrn("clust.skmeans", method = "pclust", start = list(as.matrix(data[c(1L, 6L)])))
  prototypes = function(task) {
    x = learner$train(task)$model$prototypes
    x / sqrt(rowSums(x^2))
  }

  weighted = prototypes(tasks$weighted)
  expect_equal(weighted, prototypes(tasks$repeated))

  learner$use_weights = "ignore"
  expect_false(isTRUE(all.equal(weighted, prototypes(tasks$weighted))))
})
