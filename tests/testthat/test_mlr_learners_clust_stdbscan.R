skip_if_not_installed("stdbscan")

test_that("autotest", {
  learner = lrn("clust.stdbscan", eps_spatial = 1, eps_temporal = 10, min_pts = 2L)
  expect_learner(learner)

  generate_tasks.LearnerClustSTDBSCAN = function(learner, N = 20L) {
    withr::local_seed(1L)
    dt = tgen("blobs", k = 2L, d = 2L, sd = 0.1, center_box = 10)$generate(N)$data()
    # third column (alphabetically) must be non-negative cumulative time
    dt$z = seq_len(N)
    task = TaskClust$new("sanity", mlr3::as_data_backend(dt))
    list(task)
  }
  registerS3method("generate_tasks", "LearnerClustSTDBSCAN", generate_tasks.LearnerClustSTDBSCAN)

  result = run_autotest(learner)
  expect_true(result, info = result$error)
})

test_that("paramtest", {
  learner = lrn("clust.stdbscan")
  exclude = c(
    "data", # handled by mlr3
    "weights", # handled by mlr3
    "x", # set by stdbscan::st_dbscan()
    "eps", # set by stdbscan::st_dbscan()
    "minPts", # set by stdbscan::st_dbscan()
    "query", # only for neighbor searches
    "sort", # only for neighbor searches
    "shrinkRule" # not supported by stdbscan::st_dbscan()
  )
  result = run_paramtest(
    learner,
    list(stdbscan::st_dbscan, dbscan::dbscan, dbscan::frNN),
    exclude = exclude,
    tag = "train"
  )
  expect_true(result, info = result$error)
})

test_that("Learner properties are respected", {
  geolife_traj = load_dataset("geolife_traj", package = "stdbscan")
  date_time = as.POSIXct(paste(geolife_traj$date, geolife_traj$time), format = "%Y-%m-%d %H:%M:%S", tz = "UTC")
  dt = data.table(
    x = geolife_traj$x,
    y = geolife_traj$y,
    z = as.numeric(date_time - min(date_time))
  )
  task = TaskClust$new("geolife", backend = dt)
  learner = lrn("clust.stdbscan", eps_spatial = 3, eps_temporal = 30, min_pts = 3L)

  # test on multiple paramsets
  parset_list = list(
    list(eps_spatial = 3, eps_temporal = 30, min_pts = 3L),
    list(eps_spatial = 3, eps_temporal = 30, min_pts = 5L),
    list(eps_spatial = 3, eps_temporal = 30, min_pts = 3L, search = "linear"),
    list(eps_spatial = 3, eps_temporal = 30, min_pts = 3L, search = "bdtree")
  )

  for (parset in parset_list) {
    learner$param_set$values = parset

    p = learner$train(task)$predict(task)
    expect_class(learner$native_model, "stdbscan")
    expect_prediction_clust(p, learner)
  }
})

test_that("task without exactly 3 features errors", {
  learner = lrn("clust.stdbscan", eps_spatial = 1, eps_temporal = 10, min_pts = 2L)
  expect_snapshot(learner$train(tsk("usarrests")), error = TRUE)
})

test_that("predicting works when all training observations are noise", {
  task = as_task_clust(data.table(x = c(0, 10, 20), y = c(0, 10, 20), z = c(0, 10, 20)))
  learner = lrn("clust.stdbscan", eps_spatial = 1, eps_temporal = 1, min_pts = 2L)$train(task)
  expect_identical(learner$assignments, integer(task$nrow))
  expect_identical(learner$predict(task)$partition, integer(task$nrow))
})

test_that("weights are respected", {
  tasks = weighted_tasks(data.table(x = datasets::USArrests$Assault, y = datasets::USArrests$UrbanPop, z = 0))
  learner = lrn("clust.stdbscan", eps_spatial = 20, eps_temporal = 1, min_pts = 10L)

  weighted = learner$train(tasks$weighted)$assignments
  expect_identical(weighted, learner$train(tasks$repeated)$assignments[tasks$first])

  learner$use_weights = "ignore"
  expect_false(identical(weighted, learner$train(tasks$weighted)$assignments))
})
