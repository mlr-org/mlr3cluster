#' @title Convert to a Cluster Task
#'
#' @description
#' Convert object to a [TaskClust] or a list of [TaskClust].
#' This is a S3 generic, specialized for at least the following objects:
#'
#' 1. [TaskClust]: returns the object as-is, possibly cloned.
#' 2. [`formula`], [data.frame()], [matrix()], and [mlr3::DataBackend]: provides an alternative to the
#'    constructor of [TaskClust].
#' 3. Any other [mlr3::Task] (e.g., [mlr3::TaskClassif], [mlr3::TaskRegr], or [mlr3::TaskUnsupervised]):
#'    converts the task to a [TaskClust], dropping the target if there is one.
#'
#' @inheritParams mlr3::as_task
#'
#' @return [TaskClust].
#' @export
#' @examples
#' as_task_clust(datasets::USArrests)
#'
#' # convert a classification task to a cluster task
#' as_task_clust(tsk("iris"))
#'
#' # convert a generated classification task to a cluster task
#' as_task_clust(tgen("moons")$generate(100))
as_task_clust = function(x, ...) {
  UseMethod("as_task_clust")
}

#' @rdname as_task_clust
#' @param clone (`logical(1)`)\cr
#'   If `TRUE`, ensures that the returned object is not the same as the input `x`.
#' @export
as_task_clust.TaskClust = function(x, clone = FALSE, ...) {
  assert_flag(clone)
  assert_empty_ellipsis(...)
  if (clone) x$clone(deep = TRUE) else x
}

#' @rdname as_task_clust
#' @param drop_levels (`logical(1)`)\cr
#'   If `TRUE`, drops unused levels of all factor columns.
#'   Note that [mlr3::convert_task()] only drops unused levels of the target.
#' @export
as_task_clust.Task = function(x, drop_levels = TRUE, ...) {
  assert_flag(drop_levels)
  assert_empty_ellipsis(...)
  task = TaskClust$new(id = x$id, backend = x$backend, label = x$label, extra_args = x$extra_args)
  task$man = x$man
  task$characteristics = x$characteristics
  task$col_info = copy(x$col_info)
  task$row_roles = x$row_roles
  roles = setdiff(intersect(names(x$col_roles), names(task$col_roles)), "target")
  task$col_roles[roles] = x$col_roles[roles]
  if (drop_levels) {
    task$droplevels()
  }
  if (!is.null(x$internal_valid_task)) {
    task$internal_valid_task = as_task_clust(x$internal_valid_task, drop_levels = drop_levels)
  }
  task
}

#' @rdname as_task_clust
#' @param id (`character(1)`)\cr
#'   Id for the new task.
#'   Defaults to the (deparsed and substituted) name of the data argument.
#' @template param_label
#' @export
as_task_clust.data.frame = function(x, id = deparse1(substitute(x)), label = NA_character_, ...) {
  force(id)
  assert_empty_ellipsis(...)

  assert_data_frame(x, min.rows = 1L, min.cols = 1L, col.names = "unique")
  ii = which(map_lgl(keep(x, is.double), anyInfinite))
  if (length(ii) > 0L) {
    warning_input("Detected columns with unsupported Inf values in data: %s", str_collapse(names(ii)))
  }

  TaskClust$new(id = id, backend = x, label = label)
}

#' @rdname as_task_clust
#' @export
as_task_clust.matrix = function(x, id = deparse1(substitute(x)), label = NA_character_, ...) {
  force(id)

  assert_matrix(x, col.names = "unique", min.rows = 1L, min.cols = 1L)

  as_task_clust(as.data.table(x), id = id, label = label, ...)
}

#' @rdname as_task_clust
#' @export
as_task_clust.DataBackend = function(x, id = deparse1(substitute(x)), label = NA_character_, ...) {
  force(id)
  assert_empty_ellipsis(...)

  TaskClust$new(id = id, backend = x, label = label)
}

#' @rdname as_task_clust
#' @param data (`data.frame()`)\cr
#'   Data frame containing all columns specified in formula `x`.
#' @export
as_task_clust.formula = function(x, data, id = deparse1(substitute(data)), label = NA_character_, ...) {
  force(id)

  assert_data_frame(data)
  assert_subset(all.vars(x), c(names(data), "."), .var.name = "formula")

  if (attr(terms(x, data = data), "response")) {
    error_input("Formula %s has a response.", format(x))
  }
  tab = model.frame(x, data, na.action = "na.pass")
  setattr(tab, "terms", NULL)
  setattr(tab, "na.action", NULL)

  as_task_clust(tab, id = id, label = label, ...)
}

#' @rdname as_task_clust
#' @export
as_tasks_clust = function(x, ...) {
  UseMethod("as_tasks_clust")
}

#' @rdname as_task_clust
#' @export
as_tasks_clust.list = function(x, ...) {
  map(x, as_task_clust, ...)
}

#' @rdname as_task_clust
#' @export
as_tasks_clust.TaskClust = function(x, ...) {
  list(as_task_clust(x, ...))
}
