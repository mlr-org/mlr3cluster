#' @title ST-DBSCAN Clustering Learner
#'
#' @name mlr_learners_clust.stdbscan
#' @include LearnerClust.R
#'
#' @description
#' ST-DBSCAN (spatio-temporal density-based spatial clustering of applications with noise) clustering.
#' Calls [stdbscan::st_dbscan()] from package \CRANpkg{stdbscan}.
#'
#' The task must have exactly 3 features: the first two features (in the task's feature order, which is alphabetical
#' for newly created tasks) are used as the spatial coordinates and the third feature as the temporal coordinate.
#'
#' @templateVar id clust.stdbscan
#' @template learner
#'
#' @references
#' `r format_bib("birant2007stdbscan")`
#'
#' @export
#' @template seealso_learner
#' @template simple_example
LearnerClustSTDBSCAN = R6Class(
  "LearnerClustSTDBSCAN",
  inherit = LearnerClust,
  public = list(
    #' @description
    #' Creates a new instance of this [R6][R6::R6Class] class.
    initialize = function() {
      param_set = ps(
        eps_spatial = p_dbl(0, tags = c("train", "required")),
        eps_temporal = p_dbl(0, tags = c("train", "required")),
        min_pts = p_int(1L, tags = c("train", "required")),
        weights = p_uty(
          default = NULL,
          tags = "train",
          custom_check = crate(function(x) check_numeric(x, null.ok = TRUE))
        ),
        borderPoints = p_lgl(default = TRUE, tags = "train"),
        search = p_fct(c("kdtree", "linear", "dist", "bdtree"), default = "kdtree", tags = "train"),
        bucketSize = p_int(1L, default = 10L, tags = "train", depends = quote(search %in% c("kdtree", "bdtree"))),
        splitRule = p_fct(
          c("STD", "MIDPT", "FAIR", "SL_MIDPT", "SL_FAIR", "SUGGEST"),
          default = "SUGGEST",
          tags = "train",
          depends = quote(search %in% c("kdtree", "bdtree"))
        ),
        approx = p_dbl(0, default = 0, tags = "train")
      )

      super$initialize(
        id = "clust.stdbscan",
        feature_types = c("integer", "numeric"),
        predict_types = "partition",
        param_set = param_set,
        properties = c("density", "exclusive", "partial"),
        packages = "stdbscan",
        man = "mlr3cluster::mlr_learners_clust.stdbscan",
        label = "ST-DBSCAN"
      )
    }
  ),

  active = list(
    #' @field native_model (`stdbscan`)\cr
    #' The fitted model returned by [stdbscan::st_dbscan()].
    native_model = function(rhs) {
      assert_ro_binding(rhs)
      self$model$model
    }
  ),

  private = list(
    .train = function(task) {
      if (task$n_features != 3L) {
        error_input(
          "Task must have exactly 3 features (2 spatial coordinates and 1 temporal coordinate), but has %i.",
          task$n_features
        )
      }
      pv = self$param_set$get_values(tags = "train")
      data = task$data()
      m = invoke(stdbscan::st_dbscan, data = as.matrix(data), .args = pv)
      if (self$save_assignments) {
        self$assignments = m$cluster
      }
      list(model = m, data = data)
    },

    .predict = function(task) {
      if (all(self$model$model$cluster == 0L)) {
        return(list(partition = integer(task$nrow)))
      }
      partition = invoke(
        predict,
        self$model$model,
        data = as.matrix(self$model$data),
        newdata = as.matrix(ordered_features(task, self))
      )
      list(partition = partition)
    }
  )
)

#' @include zzz.R
register_learner("clust.stdbscan", LearnerClustSTDBSCAN)
