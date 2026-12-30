#' @title Spherical K-Means Clustering Learner
#'
#' @name mlr_learners_clust.skmeans
#' @include LearnerClust.R
#'
#' @description
#' Spherical k-means clustering for data on the unit hypersphere.
#' Calls [skmeans::skmeans()] from package \CRANpkg{skmeans}.
#'
#' The `k` parameter is set to 2 by default since [skmeans::skmeans()] doesn't have a default value for the number of
#' clusters.
#' Observations are partitioned by maximizing cosine similarity to cluster prototypes. Predictions on new data assign
#' each observation to the prototype with the highest cosine similarity. Rows with zero norm are not allowed by
#' [skmeans::skmeans()].
#' Observation weights are only supported by the methods `"genetic"` and `"pclust"`.
#'
#' @templateVar id clust.skmeans
#' @template learner
#'
#' @references
#' `r format_bib("dhillon2001concept", "hornik2012spherical")`
#'
#' @export
#' @template seealso_learner
#' @template example
LearnerClustSKMeans = R6Class(
  "LearnerClustSKMeans",
  inherit = LearnerClust,
  public = list(
    #' @description
    #' Creates a new instance of this [R6][R6::R6Class] class.
    initialize = function() {
      param_set = ps(
        k = p_int(2L, init = 2L, tags = c("train", "required")),
        method = p_fct(c("genetic", "pclust", "CLUTO", "gmeans", "LIH", "LIHC"), tags = "train"),
        m = p_dbl(1, default = 1, tags = "train"),
        start = p_uty(default = "p", tags = c("train", "control")),
        maxiter = p_int(1L, tags = c("train", "control")),
        nruns = p_int(1L, tags = c("train", "control")),
        maxchains = p_int(0L, tags = c("train", "control"), depends = quote(method %in% c("pclust", "LIHC"))),
        popsize = p_int(1L, tags = c("train", "control")),
        mutations = p_dbl(0, 1, tags = c("train", "control")),
        reltol = p_dbl(0, tags = c("train", "control")),
        verbose = p_lgl(tags = c("train", "control"))
      )

      super$initialize(
        id = "clust.skmeans",
        feature_types = c("logical", "integer", "numeric"),
        predict_types = "partition",
        param_set = param_set,
        properties = c("partitional", "exclusive", "complete", "weights"),
        packages = "skmeans",
        man = "mlr3cluster::mlr_learners_clust.skmeans",
        label = "Spherical K-Means"
      )
    }
  ),

  private = list(
    .train = function(task) {
      ps = self$param_set
      pv = ps$get_values(tags = "train")
      pv$control = ps$get_values(tags = "control")
      pv = remove_named(pv, names(pv$control))
      pv$weights = private$.get_weights(task)

      m = invoke(skmeans::skmeans, x = as.matrix(task$data()), .args = pv)
      if (self$save_assignments) {
        self$assignments = as.integer(m$cluster)
      }
      m
    },

    .predict = function(task) {
      d = skmeans::skmeans_xdist(as.matrix(ordered_features(task, self)), self$model$prototypes)
      partition = max.col(-d, ties.method = "first")
      list(partition = partition)
    }
  )
)

#' @include zzz.R
register_learner("clust.skmeans", LearnerClustSKMeans)
