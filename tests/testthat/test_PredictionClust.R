test_that("Construction", {
  task = tsk("usarrests")
  p = PredictionClust$new(row_ids = task$row_ids, partition = rep.int(1L, nrow(task$data())))
  expect_prediction(p)
  expect_prediction_clust(p)

  expect_prediction(c(p, p))
})

test_that("partition derived from prob uses cluster labels", {
  prob = matrix(c(0.1, 0.9, 0.8, 0.2), nrow = 2L, byrow = TRUE, dimnames = list(NULL, c("3", "7")))
  p = PredictionClust$new(row_ids = 1:2, prob = prob)
  expect_identical(p$partition, c(7L, 3L))
})

test_that("partition derived from prob falls back to positions for non-integer labels", {
  prob = matrix(c(0.1, 0.9, 0.8, 0.2), nrow = 2L, byrow = TRUE, dimnames = list(NULL, c("a", "b")))
  expect_no_warning({
    p = PredictionClust$new(row_ids = 1:2, prob = prob)
  })
  expect_identical(p$partition, c(2L, 1L))
})

test_that("partition labels must appear among the prob column labels", {
  prob = matrix(c(0.1, 0.9, 0.8, 0.2), nrow = 2L, byrow = TRUE, dimnames = list(NULL, c("3", "7")))
  p = PredictionClust$new(row_ids = 1:2, partition = c(7L, 3L), prob = prob)
  expect_prediction_clust(p)

  expect_snapshot(error = TRUE, {
    PredictionClust$new(row_ids = 1:2, partition = c(1L, 2L), prob = prob)
  })
})

test_that("partition check falls back to positions for non-integer prob labels", {
  prob = matrix(c(0.1, 0.9, 0.8, 0.2), nrow = 2L, byrow = TRUE, dimnames = list(NULL, c("a", "b")))
  p = PredictionClust$new(row_ids = 1:2, partition = c(2L, 1L), prob = prob)
  expect_prediction_clust(p)

  expect_snapshot(error = TRUE, {
    PredictionClust$new(row_ids = 1:2, partition = c(2L, 3L), prob = prob)
  })
})

test_that("Internally constructed Prediction", {
  task = tsk("usarrests")
  learner = lrn("clust.featureless", num_clusters = 1L)
  p = learner$train(task)$predict(task)
  expect_prediction(p)
  expect_prediction_clust(p)
})

test_that("filter works", {
  task = tsk("usarrests")
  learner = lrn("clust.featureless", num_clusters = 1L)
  p = learner$train(task)$predict(task)
  pdata = p$data

  pdata = filter_prediction_data(pdata, row_ids = 1:3)
  expect_set_equal(pdata$row_ids, 1:3)
  expect_integer(pdata$partition, len = 3L)
})

test_that("as_prediction_clust", {
  task = tsk("usarrests")
  learner = lrn("clust.featureless", num_clusters = 3L, predict_type = "prob")
  p = learner$train(task)$predict(task)

  tab = as.data.table(p)
  p2 = as_prediction_clust(tab)
  expect_equal(tab, as.data.table(p2))

  # data.frame input must also work (would previously error on `with = FALSE`)
  df = data.frame(row_ids = 1:3, partition = c(1L, 2L, 1L))
  expect_class(as_prediction_clust(df), "PredictionClust")

  df = data.frame(
    row_ids = 1:3,
    partition = c(1L, 2L, 1L),
    prob.1 = c(0.7, 0.2, 0.6),
    prob.2 = c(0.3, 0.8, 0.4)
  )
  p3 = as_prediction_clust(df)
  expect_class(p3, "PredictionClust")
  expect_matrix(p3$prob, nrows = 3L, ncols = 2L)

  # columns not prefixed with 'prob.' are stored as extra data
  p4 = as_prediction_clust(data.frame(row_ids = 1L, partition = 12L, prob.12 = 1, weights_raw = 0.5))
  expect_identical(colnames(p4$prob), "12")
  expect_null(p4$weights)
  expect_identical(p4$extra, list(weights_raw = 0.5))
})

test_that("as_prediction_clust() coerces a whole-numbered partition to integer", {
  df = data.frame(row_ids = c(1, 2, 3), partition = c(1, 2, 1))
  p = as_prediction_clust(df)
  expect_integer(p$partition, len = 3L)
  expect_identical(p$partition, c(1L, 2L, 1L))
})

test_that("as_prediction_clust() rejects a non-integral partition", {
  expect_snapshot(
    error = TRUE,
    as_prediction_clust(data.frame(row_ids = 1:3, partition = c(1.5, 2, 3)))
  )
})

test_that("combining empty and non-empty prob predictions works", {
  task = tsk("usarrests")
  learner = lrn("clust.featureless", num_clusters = 3L, predict_type = "prob")
  learner$train(task)
  p_full = learner$predict(task, row_ids = 1:10)
  p_empty = learner$predict(task, row_ids = integer())

  combined = c(p_empty, p_full)
  expect_prediction(combined)
  expect_identical(combined$row_ids, 1:10)
  expect_matrix(combined$prob, nrows = 10L, ncols = 3L)

  combined = c(p_empty, p_empty)
  expect_prediction(combined)
  expect_matrix(combined$prob, nrows = 0L)

  # a prediction filtered to zero rows keeps its k columns, unlike the empty placeholder
  p_filtered = learner$predict(task, row_ids = 1:10)$filter(integer())
  combined = c(p_empty, p_filtered)
  expect_prediction(combined)
  expect_matrix(combined$prob, nrows = 0L, ncols = 3L)
})

test_that("combined and empty prediction data keep the PredictionData class", {
  task = tsk("usarrests")
  learner = lrn("clust.featureless")$train(task)
  p1 = learner$predict(task, row_ids = 1:5)
  p2 = learner$predict(task, row_ids = 6:10)
  expect_class(c(p1$data, p2$data), c("PredictionDataClust", "PredictionData"))

  pdata = mlr3::create_empty_prediction_data(task, learner)
  expect_class(pdata, c("PredictionDataClust", "PredictionData"))
})

test_that("resampling with an empty test set works", {
  rr = resample(tsk("usarrests"), lrn("clust.featureless"), rsmp("holdout", ratio = 1))
  expect_r6_class(rr, "ResampleResult")
  pred = rr$prediction()
  expect_prediction(pred)
  expect_integer(pred$row_ids, len = 0L)
})

test_that("combining empty prob predictions with conflicting clusters errors", {
  task = tsk("usarrests")
  learner3 = lrn("clust.featureless", num_clusters = 3L, predict_type = "prob")$train(task)
  learner4 = lrn("clust.featureless", num_clusters = 4L, predict_type = "prob")$train(task)
  p3 = learner3$predict(task, row_ids = 1:5)$filter(integer())
  p4 = learner4$predict(task, row_ids = 1:5)$filter(integer())
  expect_error(c(p3, p4), "Different number of clusters", class = "Mlr3ErrorInput")

  # a filtered-empty prediction still constrains the number of clusters
  p3_full = learner3$predict(task, row_ids = 1:5)
  expect_error(c(p3_full, p4), "Different number of clusters", class = "Mlr3ErrorInput")
  combined = c(p3_full, p3)
  expect_matrix(combined$prob, nrows = 5L, ncols = 3L)
})

test_that("combining prob predictions aligns columns by cluster label", {
  prob = c(0.9, 0.2, 0.1, 0.8)
  p1 = PredictionClust$new(row_ids = 1:2, prob = matrix(prob, nrow = 2L, dimnames = list(NULL, c("1", "2"))))
  p2 = PredictionClust$new(row_ids = 3:4, prob = matrix(prob, nrow = 2L, dimnames = list(NULL, c("2", "1"))))
  combined = c(p1, p2)
  expect_prediction(combined)
  expect_identical(combined$partition, c(1L, 2L, 2L, 1L))
  expect_identical(colnames(combined$prob), c("1", "2"))
  expect_identical(unname(combined$prob[, "1"]), c(0.9, 0.2, 0.1, 0.8))

  p3 = PredictionClust$new(row_ids = 5:6, prob = matrix(prob, nrow = 2L, dimnames = list(NULL, c("3", "4"))))
  expect_error(c(p1, p3), "Different cluster labels", class = "Mlr3ErrorInput")
})

test_that("prob matrices need unique column names", {
  prob = matrix(c(0.9, 0.2, 0.1, 0.8), nrow = 2L, dimnames = list(NULL, c("1", "1")))
  expect_error(PredictionClust$new(row_ids = 1:2, prob = prob), "unique colnames")
  expect_error(PredictionClust$new(row_ids = 1:2, prob = unname(prob)), "Must have colnames")
})

test_that("as.data.table works for unchecked prob-only predictions", {
  prob = matrix(c(0.7, 0.3, 0.2, 0.8), nrow = 2L, byrow = TRUE, dimnames = list(NULL, c("1", "2")))
  p = PredictionClust$new(row_ids = 1:2, prob = prob, check = FALSE)
  tab = as.data.table(p)
  expect_named(tab, c("row_ids", "partition", "prob.1", "prob.2"))
  expect_identical(tab$partition, c(NA_integer_, NA_integer_))
})

test_that("construction of empty PredictionDataClust", {
  task = tsk("usarrests")

  learner = lrn("clust.featureless", predict_type = "partition")
  learner$train(task)
  pred = learner$predict(task, row_ids = integer())
  expect_prediction(pred)
  expect_set_equal(pred$predict_types, "partition")
  expect_integer(pred$row_ids, len = 0L)
  expect_numeric(pred$partition, len = 0L)
  expect_null(pred$prob)
  expect_data_table(as.data.table(pred), nrows = 0L, ncols = 2L)

  learner = lrn("clust.featureless", predict_type = "prob")
  learner$train(task)
  pred = learner$predict(task, row_ids = integer())
  expect_prediction(pred)
  expect_set_equal(pred$predict_types, c("partition", "prob"))
  expect_integer(pred$row_ids, len = 0L)
  expect_numeric(pred$partition, len = 0L)
  expect_matrix(pred$prob, nrows = 0L, ncols = 0L)
  expect_data_table(as.data.table(pred), nrows = 0L, ncols = 2L)
  expect_named(as.data.table(pred), c("row_ids", "partition"))
})

test_that("measure weights are carried through the prediction", {
  withr::local_seed(1)
  data = as.data.frame(datasets::USArrests)
  data$w = runif(nrow(data), 1, 2)
  task = as_task_clust(data)
  task$set_col_roles("w", "weights_measure")

  learner = lrn("clust.featureless", predict_type = "prob")
  p = learner$train(task)$predict(task)
  expect_numeric(p$weights, len = task$nrow, any.missing = FALSE)
  expect_equal(p$weights, data$w)
  expect_named(as.data.table(p), c("row_ids", "partition", "prob.1", "weights"))

  # filtering keeps the weights aligned with the retained rows
  pf = p$filter(p$row_ids[c(3L, 7L, 11L)])
  expect_numeric(pf$weights, len = 3L)
  expect_equal(pf$weights, data$w[c(3L, 7L, 11L)])

  # combining preserves the weights
  pc = c(learner$predict(task, 1:10), learner$predict(task, 11:20))
  expect_numeric(pc$weights, len = 20L)
  expect_equal(pc$weights, data$w[1:20])

  # round trip via data.table
  expect_identical(as_prediction_clust(as.data.table(p))$data, p$data)

  # empty predict sets carry a zero-length weights vector
  pe = learner$predict(task, row_ids = integer())
  expect_numeric(pe$weights, len = 0L)
})

test_that("combining weighted and unweighted predictions errors", {
  withr::local_seed(1)
  data = as.data.frame(datasets::USArrests)
  data$w = runif(nrow(data), 1, 2)
  task_weighted = as_task_clust(data)
  task_weighted$set_col_roles("w", "weights_measure")
  task = as_task_clust(as.data.frame(datasets::USArrests))

  learner = lrn("clust.featureless")
  a = learner$train(task_weighted)$predict(task_weighted)
  b = learner$train(task)$predict(task)
  expect_snapshot(error = TRUE, c(a, b))
})

test_that("extra and raw are stored", {
  extra = list(dist = c(0.1, 0.2, 0.3))
  raw = list(a = 1, b = "hello")
  p = PredictionClust$new(row_ids = 1:3, partition = c(1L, 2L, 1L), extra = extra, raw = raw)
  expect_identical(p$extra, extra)
  expect_identical(p$raw, raw)
  expect_prediction(p)

  tab = as.data.table(p)
  expect_names(names(tab), identical.to = c("row_ids", "partition", "dist"))
  p2 = as_prediction_clust(tab)
  expect_identical(p2$extra, extra)
  expect_identical(p2$partition, p$partition)

  expect_error(
    PredictionClust$new(row_ids = 1:3, partition = c(1L, 2L, 1L), extra = list(dist = 1:2)),
    "Extra data must have the same length as the number of predictions",
    class = "Mlr3ErrorLearnerPredict"
  )
})

test_that("extra data may not use reserved column names", {
  for (nm in c("row_ids", "partition", "weights", "prob.1")) {
    extra = set_names(list(1:3), nm)
    expect_error(
      PredictionClust$new(row_ids = 1:3, partition = c(1L, 2L, 1L), extra = extra),
      "reserved prediction column names",
      class = "Mlr3ErrorInput"
    )
  }
})

test_that("as_prediction() does not check prediction data by default", {
  pdata = set_class(list(row_ids = 1:3, partition = c(1, 2, 1)), c("PredictionDataClust", "PredictionData"))
  expect_double(as_prediction(pdata)$data$partition)
  expect_integer(as_prediction(pdata, check = TRUE)$data$partition)
})

test_that("learners can return extra and raw", {
  LearnerExtra = R6::R6Class(
    "LearnerExtra",
    inherit = LearnerClustFeatureless,
    private = list(
      .predict = function(task) {
        result = super$.predict(task)
        result$extra = list(dist = seq_len(task$nrow))
        if (self$predict_raw) {
          result$raw = "raw"
        }
        result
      }
    )
  )

  task = tsk("usarrests")
  learner = LearnerExtra$new()$train(task)
  p = learner$predict(task)
  expect_identical(p$extra, list(dist = seq_len(task$nrow)))
  expect_null(p$raw)

  learner$predict_raw = TRUE
  p = learner$predict(task)
  expect_identical(p$raw, "raw")

  rr = resample(task, learner, rsmp("cv", folds = 2L))
  p = rr$prediction()
  expect_numeric(p$extra$dist, len = task$nrow)
  expect_list(p$raw, len = 2L)
})

test_that("extra data is filtered and combined", {
  extra = list(dist = c(0.1, 0.2, 0.3, 0.4))
  p = PredictionClust$new(row_ids = 1:4, partition = c(1L, 2L, 1L, 2L), extra = extra, raw = "raw")
  p$filter(c(2L, 4L))
  expect_identical(p$extra, list(dist = c(0.2, 0.4)))
  expect_identical(p$raw, "raw")

  p1 = PredictionClust$new(row_ids = 1:2, partition = c(1L, 2L), extra = list(dist = c(0.1, 0.2)), raw = "a")
  p2 = PredictionClust$new(row_ids = 3:4, partition = c(1L, 2L), extra = list(dist = c(0.3, 0.4)), raw = "b")
  combined = c(p1, p2)
  expect_identical(combined$extra, list(dist = c(0.1, 0.2, 0.3, 0.4)))
  expect_identical(combined$raw, list("a", "b"))

  p_overlap = PredictionClust$new(row_ids = 2:3, partition = c(1L, 2L), extra = list(dist = c(0.5, 0.6)))
  combined = c(p1, p_overlap, keep_duplicates = FALSE)
  expect_identical(combined$row_ids, 1:3)
  expect_identical(combined$extra, list(dist = c(0.1, 0.5, 0.6)))

  p3 = PredictionClust$new(row_ids = 3:4, partition = c(1L, 2L))
  expect_error(c(p1, p3), "extra data", class = "Mlr3ErrorInput")
})
