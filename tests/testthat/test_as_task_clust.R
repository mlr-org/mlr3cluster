test_that("as_task_clust.TaskClust clones on request", {
  task = tsk("usarrests")
  expect_identical(as_task_clust(task), task)
  expect_false(identical(as_task_clust(task, clone = TRUE), task))
})

test_that("as_task_clust and as_tasks_clust return a deep clone", {
  check = function(converter) {
    task = tsk("usarrests")
    task$internal_valid_task = 1:20
    cloned = converter(task)
    cloned$internal_valid_task$filter(1:5)
    expect_identical(task$internal_valid_task$nrow, 20L)
  }
  check(function(x) as_task_clust(x, clone = TRUE))
  check(function(x) as_tasks_clust(x, clone = TRUE)[[1L]])
  check(function(x) as_tasks_clust(list(x), clone = TRUE)[[1L]])
})

test_that("as_task_clust.data.frame works and warns on Inf", {
  task = as_task_clust(data.frame(x = c(1, 2), y = c(3, 4)))
  expect_task_clust(task)
  expect_set_equal(task$feature_names, c("x", "y"))
  expect_warning(as_task_clust(data.frame(x = c(1, Inf))), "Inf")
})

test_that("as_task_clust rejects unknown arguments", {
  data = data.frame(x = c(1, 2), y = c(3, 4))
  expect_error(as_task_clust(tsk("usarrests"), foo = 1), "foo")
  expect_error(as_task_clust(data, foo = 1), "foo")
  expect_error(as_task_clust(as.matrix(data), foo = 1), "foo")
  expect_error(as_task_clust(as_data_backend(data), foo = 1), "foo")
  expect_error(as_task_clust(~ x + y, data = data, foo = 1), "foo")
})

test_that("as_tasks_clust converts lists", {
  task = tsk("usarrests")
  tasks = as_tasks_clust(list(task, data.frame(x = c(1, 2))))
  expect_list(tasks, types = "TaskClust", len = 2L)
  expect_identical(tasks[[1L]], task)
  expect_false(identical(as_tasks_clust(list(task), clone = TRUE)[[1L]], task))
  expect_identical(as_tasks_clust(task), list(task))
  expect_false(identical(as_tasks_clust(task, clone = TRUE)[[1L]], task))
})

test_that("as_task_clust.DataBackend works", {
  task = as_task_clust(as_data_backend(data.frame(x = c(1, 2))))
  expect_task_clust(task)
})

test_that("as_task_clust.formula selects features and rejects a response", {
  data = data.frame(x = c(1, 2), y = c(3, 4), z = c(5, 6))
  task = as_task_clust(~ x + y, data = data)
  expect_task_clust(task)
  expect_set_equal(task$feature_names, c("x", "y"))
  expect_error(as_task_clust(z ~ x, data = data), "has a response")
})

test_that("as_task_clust.matrix works", {
  x = matrix(c(1, 2, 10, 11, 1, 2, 10, 11), nrow = 4L, dimnames = list(NULL, c("a", "b")))
  task = as_task_clust(x)
  expect_task_clust(task)
  expect_identical(task$id, "x")
  expect_identical(task$nrow, 4L)
  expect_set_equal(task$feature_names, c("a", "b"))
})

test_that("as_task_clust.matrix requires column names", {
  expect_error(as_task_clust(matrix(1:4, ncol = 2L)), "colnames")
})

test_that("as_task_clust.Task drops the target and keeps the roles", {
  task = tsk("iris")
  task$row_roles$use = 1:100
  task$col_roles$feature = c("Sepal.Length", "Sepal.Width")
  clust = as_task_clust(task)
  expect_task_clust(clust)
  expect_identical(clust$id, "iris")
  expect_identical(clust$label, task$label)
  expect_identical(clust$feature_names, c("Sepal.Length", "Sepal.Width"))
  expect_identical(clust$row_ids, 1:100)
  expect_identical(clust$backend, task$backend)
  expect_true("Species" %in% clust$backend$colnames)
  expect_false("Species" %in% clust$feature_names)

  regr = as_task_clust(tsk("mtcars"))
  expect_task_clust(regr)
  expect_identical(regr$id, "mtcars")
  expect_false("mpg" %in% regr$feature_names)

  task = tsk("penguins")
  task$filter(which(task$data(cols = "island")$island != "Biscoe"))
  expect_identical(as_task_clust(task)$levels("island")$island, c("Dream", "Torgersen"))
  expect_identical(as_task_clust(task, drop_levels = FALSE)$levels("island")$island, c("Biscoe", "Dream", "Torgersen"))

  task = tsk("iris")
  task$extra_args = list(foo = 1L)
  expect_identical(as_task_clust(task)$extra_args, list(foo = 1L))

  generated = as_task_clust(tgen("moons")$generate(20L))
  expect_task_clust(generated)
  expect_identical(generated$feature_names, c("x1", "x2"))
})

test_that("as_task_clust.Task converts an unsupervised task", {
  task = as_task_unsupervised(datasets::USArrests, id = "arrests")
  task$row_roles$use = 1:20
  task$col_roles$feature = c("Murder", "Assault")
  clust = as_task_clust(task)
  expect_task_clust(clust)
  expect_identical(clust$id, "arrests")
  expect_identical(clust$feature_names, c("Murder", "Assault"))
  expect_identical(clust$row_ids, 1:20)
  expect_error(as_task_clust(task, foo = 1L), "foo")
})

test_that("as_task_clust.Task keeps man, characteristics, and column labels", {
  task = tsk("iris")
  task$labels = c(Sepal.Length = "sepal length (cm)")
  task$characteristics = list(source = "test")
  clust = as_task_clust(task)
  expect_identical(clust$man, "mlr3::mlr_tasks_iris")
  expect_identical(clust$characteristics, list(source = "test"))
  expect_identical(clust$labels[["Sepal.Length"]], "sepal length (cm)")
})

test_that("as_task_clust.Task converts the internal validation task", {
  task = tsk("iris")
  task$internal_valid_task = 1:10
  clust = as_task_clust(task)
  expect_identical(clust$nrow, 140L)
  expect_task_clust(clust$internal_valid_task)
  expect_identical(clust$internal_valid_task$row_ids, 1:10)
  expect_false("Species" %in% clust$internal_valid_task$feature_names)
})
