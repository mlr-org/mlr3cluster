#' @title DBSCAN Clustering Learner (fpc)
#'
#' @name mlr_learners_clust.dbscan_fpc
#' @include LearnerClust.R
#'
#' @description
#' DBSCAN (density-based spatial clustering of applications with noise) clustering.
#' Calls [fpc::dbscan()] from package \CRANpkg{fpc}.
#'
#' @templateVar id clust.dbscan_fpc
#' @template learner
#'
#' @references
#' `r format_bib("ester1996density")`
#'
#' @export
#' @template seealso_learner
#' @template simple_example
LearnerClustDBSCANfpc = R6Class(
  "LearnerClustDBSCANfpc",
  inherit = LearnerClust,
  public = list(
    #' @description
    #' Creates a new instance of this [R6][R6::R6Class] class.
    initialize = function() {
      param_set = ps(
        eps = p_dbl(0, tags = c("train", "required")),
        MinPts = p_int(0L, default = 5L, tags = "train"),
        scale = p_lgl(default = FALSE, tags = "train"),
        method = p_fct(c("hybrid", "raw"), default = "hybrid", tags = "train"),
        seeds = p_lgl(default = TRUE, tags = "train"),
        showplot = p_uty(
          default = FALSE,
          tags = "train",
          custom_check = crate(function(x) check_flag(x) %check||% check_int(x, lower = 0L, upper = 2L))
        ),
        countmode = p_uty(
          default = NULL,
          tags = "train",
          custom_check = crate(function(x) check_integerish(x, lower = 1L, any.missing = FALSE, null.ok = TRUE))
        )
      )

      super$initialize(
        id = "clust.dbscan_fpc",
        packages = "fpc",
        feature_types = c("logical", "integer", "numeric"),
        predict_types = "partition",
        param_set = param_set,
        properties = c("density", "exclusive", "partial"),
        man = "mlr3cluster::mlr_learners_clust.dbscan_fpc",
        label = "DBSCAN (fpc)"
      )
    }
  ),

  active = list(
    #' @field native_model (`dbscan`)\cr
    #' The fitted model returned by [fpc::dbscan()].
    native_model = function(rhs) {
      assert_ro_binding(rhs)
      self$model$model
    }
  ),

  private = list(
    .train = function(task) {
      pv = self$param_set$get_values(tags = "train")
      data = task$data()
      m = invoke(fpc::dbscan, data = data, .args = pv, .opts = allow_partial_matching)
      if (self$save_assignments) {
        self$assignments = as.integer(m$cluster)
      }
      # predict needs the training data, and `scale` to reject scaled models since fpc does not store it
      list(model = m, data = data, scale = isTRUE(pv$scale))
    },

    .predict = function(task) {
      if (all(self$model$model$cluster == 0L)) {
        return(list(partition = integer(task$nrow)))
      }
      if (is.null(self$model$model$isseed)) {
        error_config("Predicting requires seed points, train with `seeds = TRUE`.")
      }
      if (isTRUE(self$model$scale)) {
        error_config(
          "Predicting is not supported for `scale = TRUE` since `fpc:::predict.dbscan()` ignores the scaling."
        )
      }
      partition = as.integer(invoke(
        predict,
        self$model$model,
        data = self$model$data,
        newdata = ordered_features(task, self),
        .opts = allow_partial_matching
      ))
      list(partition = partition)
    }
  )
)

#' @include zzz.R
register_learner("clust.dbscan_fpc", LearnerClustDBSCANfpc)
