#' @title OPTICS Clustering Learner
#'
#' @name mlr_learners_clust.optics
#' @include LearnerClust.R
#'
#' @description
#' OPTICS (ordering points to identify the clustering structure) clustering.
#' Calls [dbscan::optics()] from package \CRANpkg{dbscan}.
#'
#' @templateVar id clust.optics
#' @template learner
#'
#' @references
#' `r format_bib("hahsler2019dbscan", "ankerst1999optics")`
#'
#' @export
#' @template seealso_learner
#' @template simple_example
LearnerClustOPTICS = R6Class(
  "LearnerClustOPTICS",
  inherit = LearnerClust,
  public = list(
    #' @description
    #' Creates a new instance of this [R6][R6::R6Class] class.
    initialize = function() {
      param_set = ps(
        eps = p_dbl(0, default = Inf, special_vals = list(NULL), tags = "train"),
        minPts = p_int(1L, default = 5L, tags = "train"),
        search = p_fct(c("kdtree", "linear", "dist", "bdtree"), default = "kdtree", tags = "train"),
        bucketSize = p_int(1L, default = 10L, tags = "train", depends = quote(search %in% c("kdtree", "bdtree"))),
        splitRule = p_fct(
          c("STD", "MIDPT", "FAIR", "SL_MIDPT", "SL_FAIR", "SUGGEST"),
          default = "SUGGEST",
          tags = "train",
          depends = quote(search %in% c("kdtree", "bdtree"))
        ),
        shrinkRule = p_fct(
          c("none", "simple", "centroid", "suggest"),
          default = "suggest",
          tags = "train",
          depends = quote(search == "bdtree")
        ),
        approx = p_dbl(0, default = 0, tags = "train"),
        eps_cl = p_dbl(0, tags = c("train", "required"))
      )

      super$initialize(
        id = "clust.optics",
        feature_types = c("logical", "integer", "numeric"),
        predict_types = "partition",
        param_set = param_set,
        properties = c("density", "exclusive", "partial"),
        packages = "dbscan",
        man = "mlr3cluster::mlr_learners_clust.optics",
        label = "OPTICS"
      )
    }
  ),

  active = list(
    #' @field native_model (`optics`)\cr
    #' The fitted model returned by [dbscan::optics()], with the clustering extracted by [dbscan::extractDBSCAN()].
    native_model = function(rhs) {
      assert_ro_binding(rhs)
      self$model$model
    }
  ),

  private = list(
    .train = function(task) {
      pv = self$param_set$get_values(tags = "train")
      data = as_numeric_matrix(task$data())
      m = invoke(dbscan::optics, x = data, .args = remove_named(pv, "eps_cl"))
      m = invoke(dbscan::extractDBSCAN, object = m, eps_cl = pv$eps_cl)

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
        newdata = as_numeric_matrix(ordered_features(task, self)),
        data = self$model$data
      )
      list(partition = partition)
    }
  )
)

#' @include zzz.R
register_learner("clust.optics", LearnerClustOPTICS)
