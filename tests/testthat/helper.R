walk(
  list.files(system.file("testthat", package = "mlr3"), pattern = "^helper.*\\.[rR]", full.names = TRUE),
  source,
  local = environment()
)
generate_tasks.LearnerClust = function(learner, N = 20L) {
  withr::local_seed(1L)
  task = tgen("blobs", k = 2L, d = 2L, sd = 0.1, center_box = 10)$generate(N)
  task$id = "sanity"
  list(task)
}

registerS3method("generate_tasks", "LearnerClust", generate_tasks.LearnerClust)

sanity_check.PredictionClust = function(prediction, task, ...) {
  prediction$score(measures = msr("clust.silhouette"), task = task) > -1L
}

registerS3method("sanity_check", "PredictionClust", sanity_check.PredictionClust)

# returns the inner `.local()` function of an S4 method, which holds the arguments of the method
s4_local = function(method) {
  f = method@.Data
  body(f) = body(f)[1:2]
  formals(f) = pairlist()
  f()
}

# option names of a Weka clusterer in the form used by the learners
weka_args = function(clusterer) {
  chartr("-", "_", sub("^-", "", RWeka::WOW(clusterer)$Name))
}

# a task with weights, and the task obtained by repeating each row according to its weight
weighted_tasks = function(data) {
  w = rep_len(1:3, nrow(data))
  rows = rep(seq_row(data), w)
  weighted = as_task_clust(cbind(data, w = w))
  weighted$set_col_roles("w", roles = "weights_learner")
  list(weighted = weighted, repeated = as_task_clust(data[rows]), first = which(!duplicated(rows)))
}

compare_proxy.jobjRef = function(x, path = "x") {
  list(object = list(class = x@jclass, content = x$toString()), path = path)
}

registerS3method("compare_proxy", "jobjRef", compare_proxy.jobjRef, envir = asNamespace("waldo"))
