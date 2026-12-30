#' @title X-Means Clustering Learner
#'
#' @name mlr_learners_clust.xmeans
#' @include LearnerClust.R
#'
#' @description
#' X-means clustering.
#' Calls [RWeka::XMeans()] from package \CRANpkg{RWeka}.
#'
#' The predict method uses [RWeka::predict.Weka_clusterer()] to compute the cluster memberships for new data.
#'
#' @section Installation:
#' XMeans is not part of the Weka core and must be installed once through the Weka package manager:
#' ```r
#' RWeka::WPM("refresh-cache")
#' RWeka::WPM("install-package", "XMeans")
#' ```
#'
#' @section Initial parameter values:
#' - `C`:
#'   - Actual default: `0.5` if no option is set, `0` otherwise.
#'   - Adjusted default: `0.5`.
#'   - Reason for change: Always pass `C` so the cutoff factor does not depend on other parameters.
#'
#' @templateVar id clust.xmeans
#' @template learner
#'
#' @references
#' `r format_bib("witten2005data", "pelleg2000x")`
#'
#' @export
#' @template seealso_learner
#' @template simple_example
LearnerClustXMeans = R6Class(
  "LearnerClustXMeans",
  inherit = LearnerClust,
  public = list(
    #' @description
    #' Creates a new instance of this [R6][R6::R6Class] class.
    initialize = function() {
      param_set = ps(
        B = p_dbl(0, default = 1, tags = "train"),
        C = p_dbl(0, init = 0.5, tags = "train"),
        D = p_uty(default = "weka.core.EuclideanDistance", tags = "train"),
        H = p_int(1L, default = 4L, tags = "train"),
        I = p_int(1L, default = 1L, tags = "train"),
        J = p_int(1L, default = 1000L, tags = "train"),
        K = p_uty(default = "", tags = "train"),
        L = p_int(1L, default = 2L, tags = "train"),
        M = p_int(1L, default = 1000L, tags = "train"),
        S = p_int(0L, default = 10L, tags = "train"),
        U = p_int(0L, default = 0L, tags = "train"),
        use_kdtree = p_lgl(default = FALSE, tags = "train"),
        N = p_uty(tags = "train"),
        O = p_uty(tags = "train"),
        Y = p_uty(tags = "train"),
        output_debug_info = p_lgl(default = FALSE, tags = "train"),
        do_not_check_capabilities = p_lgl(default = FALSE, tags = "train")
      )

      super$initialize(
        id = "clust.xmeans",
        feature_types = c("logical", "integer", "numeric"),
        predict_types = "partition",
        param_set = param_set,
        properties = c("partitional", "exclusive", "complete", "missings", "marshal"),
        packages = "RWeka",
        man = "mlr3cluster::mlr_learners_clust.xmeans",
        label = "X-Means"
      )
    },

    #' @description
    #' Marshal the learner's model.
    #' @param ... (any)\cr
    #'   Additional arguments passed to [mlr3::marshal_model()].
    marshal = function(...) {
      learner_marshal(.learner = self, ...)
    },

    #' @description
    #' Unmarshal the learner's model.
    #' @param ... (any)\cr
    #'   Additional arguments passed to [mlr3::unmarshal_model()].
    unmarshal = function(...) {
      learner_unmarshal(.learner = self, ...)
    }
  ),

  active = list(
    #' @field marshaled (`logical(1)`)\cr
    #' Whether the learner's model is marshaled.
    marshaled = function() {
      learner_marshaled(self)
    }
  ),

  private = list(
    .train = function(task) {
      pv = self$param_set$get_values(tags = "train")
      ctrl = weka_control(pv)
      m = invoke(RWeka::XMeans, x = as_numeric_matrix(task$data()), control = ctrl)
      if (self$save_assignments) {
        self$assignments = unname(m$class_ids + 1L)
      }
      m
    },

    .predict = function(task) {
      newdata = as_numeric_matrix(ordered_features(task, self))
      partition = invoke(predict, self$model, newdata = newdata, type = "class_ids") + 1L
      list(partition = partition)
    }
  )
)

#' @include zzz.R
register_learner("clust.xmeans", LearnerClustXMeans)
