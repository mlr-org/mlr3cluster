test_that("Cluster measures", {
  keys = mlr_measures$keys("clust")
  task = tsk("usarrests")
  learner = lrn("clust.featureless", num_clusters = 2L)
  p = learner$train(task)$predict(task)

  for (key in keys) {
    m = mlr_measures$get(key)
    if (m$task_type == "clust" && require_namespaces(m$packages, quietly = TRUE)) {
      perf = m$score(prediction = p, task = task, learner = learner)
      expect_number(perf, na.ok = FALSE, lower = m$range[1L], upper = m$range[2L])
    }
  }
})

test_that("Measures work with factor and character features via Gower distance", {
  data = data.frame(
    x1 = c(1, 2, 10, 11, 1, 2, 10, 11),
    x2 = factor(c("a", "a", "b", "b", "a", "a", "b", "b")),
    x3 = c("u", "u", "v", "v", "u", "u", "v", "v")
  )
  task = TaskClust$new("mixed", mlr3::as_data_backend(data))
  partition = rep(1:2, each = 4L)
  p = PredictionClust$new(task = task, partition = partition)

  dist_keys = c(
    "clust.silhouette",
    "clust.dunn",
    "clust.dunn2",
    "clust.wb_ratio",
    "clust.pearsongamma",
    "clust.avg_between",
    "clust.avg_within"
  )
  for (key in dist_keys) {
    m = msr(key)
    perf = m$score(prediction = p, task = task)
    expect_number(perf, na.ok = FALSE, lower = m$range[1L], upper = m$range[2L], info = key)
  }
})

test_that("Data measures error on non-numeric features", {
  data = data.frame(
    x1 = c(1, 2, 10, 11, 1, 2, 10, 11),
    x2 = factor(c("a", "a", "b", "b", "a", "a", "b", "b")),
    x3 = c("u", "u", "v", "v", "u", "u", "v", "v")
  )
  task = TaskClust$new("mixed", mlr3::as_data_backend(data))
  p = PredictionClust$new(task = task, partition = rep(1:2, each = 4L))

  expect_snapshot(msr("clust.ch")$score(prediction = p, task = task), error = TRUE)
  expect_snapshot(msr("clust.wss")$score(prediction = p, task = task), error = TRUE)
  expect_snapshot(msr("clust.sse_ratio")$score(prediction = p, task = task), error = TRUE)
  expect_snapshot(msr("clust.davies_bouldin")$score(prediction = p, task = task), error = TRUE)
})

test_that("empty predictions score as NaN", {
  task = tsk("usarrests")
  learner = lrn("clust.featureless")$train(task)
  p = learner$predict(task, row_ids = integer())

  for (key in mlr_measures$keys("clust")) {
    m = msr(key)
    if (require_namespaces(m$packages, quietly = TRUE)) {
      expect_true(is.nan(m$score(prediction = p, task = task)), info = key)
    }
  }
})

test_that("Single-cluster edge cases are handled consistently", {
  task = tsk("usarrests")
  p = PredictionClust$new(task = task, partition = rep.int(1L, task$nrow))

  expect_true(is.nan(msr("clust.silhouette")$score(prediction = p, task = task)))
  expect_true(is.nan(msr("clust.ch")$score(prediction = p, task = task)))
  expect_true(is.nan(msr("clust.dunn")$score(prediction = p, task = task)))
  expect_true(is.nan(msr("clust.dunn2")$score(prediction = p, task = task)))
  expect_true(is.nan(msr("clust.wb_ratio")$score(prediction = p, task = task)))
  expect_true(is.nan(msr("clust.pearsongamma")$score(prediction = p, task = task)))
  expect_true(is.nan(msr("clust.davies_bouldin")$score(prediction = p, task = task)))
  expect_true(is.nan(msr("clust.avg_between")$score(prediction = p, task = task)))

  expect_equal(
    msr("clust.avg_within")$score(prediction = p, task = task),
    cluster_avg_within(as.matrix(stats::dist(task$data())), p$partition)
  )
  expect_equal(msr("clust.entropy")$score(prediction = p, task = task), 0)
  expect_equal(msr("clust.wss")$score(prediction = p, task = task), cluster_wss(as.matrix(task$data()), p$partition))
})

test_that("clust.dbcv prefers density-based clusters and treats cluster 0 as noise", {
  skip_if_not_installed("dbscan")
  withr::local_seed(1L)
  angle = stats::runif(100L, 0, pi)
  data = data.table(
    x = c(cos(angle), 1 - cos(angle)) + stats::rnorm(200L, sd = 0.05),
    y = c(sin(angle), 0.5 - sin(angle)) + stats::rnorm(200L, sd = 0.05)
  )
  task = as_task_clust(data)
  measure = msr("clust.dbcv")
  score = function(partition) measure$score(PredictionClust$new(task = task, partition = partition), task = task)

  moons = rep(1:2, each = 100L)
  kmeans = stats::kmeans(data, centers = 2L, nstart = 10L)$cluster
  expect_gt(score(moons), score(kmeans))
  expect_equal(score(moons), dbscan::dbcv(as.matrix(data), moons)$score)

  # a single cluster plus noise is not a valid clustering
  expect_no_warning(expect_identical(score(rep(0:1, each = 100L)), NaN))
})
