#' @title HDBSCAN Clustering Learner
#'
#' @name mlr_learners_clust.hdbscan
#' @include LearnerClust.R
#'
#' @description
#' HDBSCAN (hierarchical DBSCAN) clustering.
#' Calls [dbscan::hdbscan()] from package \CRANpkg{dbscan}.
#'
#' @templateVar id clust.hdbscan
#' @template learner
#'
#' @references
#' `r format_bib("hahsler2019dbscan", "campello2013density")`
#'
#' @export
#' @template seealso_learner
#' @template example
LearnerClustHDBSCAN = R6Class(
  "LearnerClustHDBSCAN",
  inherit = LearnerClust,
  public = list(
    #' @description
    #' Creates a new instance of this [R6][R6::R6Class] class.
    initialize = function() {
      param_set = ps(
        minPts = p_int(2L, default = 5L, tags = "train"),
        min_cluster_size = p_int(1L, tags = "train"),
        cluster_selection_epsilon = p_dbl(default = 0, tags = "train"),
        gen_hdbscan_tree = p_lgl(default = FALSE, tags = "train"),
        gen_simplified_tree = p_lgl(default = FALSE, tags = "train"),
        verbose = p_lgl(default = FALSE, tags = "train")
      )

      super$initialize(
        id = "clust.hdbscan",
        feature_types = c("logical", "integer", "numeric"),
        predict_types = "partition",
        param_set = param_set,
        properties = c("density", "exclusive", "partial"),
        packages = "dbscan",
        man = "mlr3cluster::mlr_learners_clust.hdbscan",
        label = "HDBSCAN"
      )
    }
  ),

  active = list(
    #' @field native_model (`hdbscan`)\cr
    #' The fitted model returned by [dbscan::hdbscan()].
    native_model = function(rhs) {
      assert_ro_binding(rhs)
      self$model$model
    }
  ),

  private = list(
    .train = function(task) {
      pv = self$param_set$get_values(tags = "train")
      data = as_numeric_matrix(task$data())
      m = invoke(dbscan::hdbscan, x = data, .args = pv)
      if (self$save_assignments) {
        self$assignments = as.integer(m$cluster)
      }
      list(model = m, data = data)
    },

    .predict = function(task) {
      if (all(self$model$model$cluster == 0L)) {
        return(list(partition = integer(task$nrow)))
      }
      partition = as.integer(invoke(
        predict,
        self$model$model,
        newdata = as_numeric_matrix(ordered_features(task, self)),
        data = self$model$data
      ))
      list(partition = partition)
    }
  )
)

#' @include zzz.R
register_learner("clust.hdbscan", LearnerClustHDBSCAN)
