# Changelog

## mlr3cluster (development version)

### Breaking changes

- `clust.cmeans`, `clust.dbscan`, `clust.skmeans`, and `clust.stdbscan`
  no longer have a `weights` parameter. Assign the column role
  `weights_learner` in the task instead,
  e.g. `task$set_col_roles("w", roles = "weights_learner")`.

### New features

- `clust.cmeans`, `clust.dbscan`, `clust.skmeans`, and `clust.stdbscan`
  now support observation weights via the `weights_learner` column role
  of the task.
- New measure `clust.dbcv` computes the density-based clustering
  validation index with
  [`dbscan::dbcv()`](https://michael.hahsler.net/dbscan/reference/dbcv.html),
  which suits density-based learners because it does not favor convex
  clusters and treats cluster 0 as noise.

### Bug fixes

- `clust.dbscan`, `clust.dbscan_fpc`, `clust.hdbscan`, `clust.optics`,
  and `clust.stdbscan` now predict noise when all training observations
  are noise, instead of raising an error.
- `clust.xmeans` now supports marshaling, so its models can be used
  after parallel resampling, encapsulated training, or saving to disk.

## mlr3cluster 0.8.0

CRAN release: 2026-12-19

### Breaking changes

- [`as_task_clust()`](https://mlr3cluster.mlr-org.com/dev/reference/as_task_clust.md)
  now raises an error for unknown arguments instead of silently ignoring
  them.
- `clust.gmeans` now requires gmeans 0.3.0, which changed several
  defaults, and `k_max` accepts `Inf`.
- `PredictionClust` now requires the columns of the probability matrix
  to have unique names. Duplicated names previously broke
  [`as.data.table()`](https://rdrr.io/pkg/data.table/man/as.data.table.html),
  and unnamed columns were labeled by position.

### New features

- [`as_task_clust()`](https://mlr3cluster.mlr-org.com/dev/reference/as_task_clust.md)
  now converts any task, including a plain `TaskUnsupervised`, to a
  `TaskClust`.
- `clust.dbscan`, `clust.optics`, and `clust.stdbscan` now support
  `search = "bdtree"` (box-decomposition tree) from dbscan 1.3.0, and
  `clust.dbscan` and `clust.optics` gain the `shrinkRule` parameter to
  control how the tree is built.
- `clust.hdbscan` gains the `min_cluster_size` parameter from dbscan
  1.3.1, and `minPts` is no longer set on construction since
  [`dbscan::hdbscan()`](https://michael.hahsler.net/dbscan/reference/hdbscan.html)
  now defaults to 5 itself.

### Other improvements

- [`as_task_clust()`](https://mlr3cluster.mlr-org.com/dev/reference/as_task_clust.md)
  now keeps `$man`, `$characteristics`, and the column labels when
  converting a supervised task.
- `tgen("blobs")$plot()` now checks that `n` is a positive count.

### Bug fixes

- [`as_task_clust()`](https://mlr3cluster.mlr-org.com/dev/reference/as_task_clust.md)
  and
  [`as_tasks_clust()`](https://mlr3cluster.mlr-org.com/dev/reference/as_task_clust.md)
  with `clone = TRUE` now return a deep clone, so the internal
  validation task is no longer shared with the original task.
- `PredictionClust` objects combined with
  [`c()`](https://rdrr.io/r/base/c.html) now have the columns of their
  probability matrices aligned by cluster label instead of by position,
  and combining predictions with different cluster labels raises an
  error.
- `PredictionClust` now rejects extra data whose names collide with
  reserved prediction columns, which previously broke
  [`as.data.table()`](https://rdrr.io/pkg/data.table/man/as.data.table.html).

## mlr3cluster 0.7.0

CRAN release: 2026-10-17

### Breaking changes

- `clust.ap`, `clust.dbscan`, `clust.dbscan_fpc`, `clust.hdbscan`,
  `clust.meanshift`, `clust.optics`, and `clust.stdbscan` now store
  `$model` as a list. Use `$native_model` for the fitted upstream object
  ([\#129](https://github.com/mlr-org/mlr3cluster/issues/129)).
- `clust.dbscan_fpc` no longer offers `method = "dist"`, which treated
  the features as a distance matrix and either failed or returned wrong
  clusters.
- `clust.diana` no longer exposes `stop.at.k`, which
  [`cluster::diana()`](https://rdrr.io/pkg/cluster/man/diana.html)
  ignores since only the default `FALSE` is implemented.
- `clust.flexmix` now uses the upstream default `nrep = 3`, which runs
  the EM algorithm three times and keeps the best fit. Set `nrep = 1` to
  restore the previous behavior.
- `clust.kkmeans` now only accepts `p` with `alg = "kerninghan"`, and
  `clust.kmeans_rcpp` and `clust.MBatchKMeans` now only accept
  `tol_optimal_init` with `initializer = "optimal_init"`, since the
  upstream functions ignore them otherwise.
- `clust.kproto` now treats logical features as categorical, so a
  vector-valued `lambda` must include an entry for each logical feature.
- `tgen("moons")` returns the classification task generator from mlr3
  again. mlr3cluster 0.6.0 had replaced it with a clustering version,
  which has been removed. Use `as_task_clust(tgen("moons")$generate(n))`
  to create a clustering task
  ([\#128](https://github.com/mlr-org/mlr3cluster/issues/128)).

### New features

- [`as_task_clust()`](https://mlr3cluster.mlr-org.com/dev/reference/as_task_clust.md)
  now converts a `TaskClassif` or `TaskRegr` to a `TaskClust` by
  dropping the target from the features. This creates cluster tasks from
  any task generator in mlr3,
  e.g. `as_task_clust(tgen("spirals")$generate(n))`.

### Other improvements

- `clust.cobweb`, `clust.em`, `clust.ff`, and `clust.SimpleKMeans` now
  support factor and ordered features, which Weka handles as nominal
  attributes.
- `clust.flexmix` no longer requires `k`, so unsetting it infers the
  number of components from `cluster`.
- `clust.kmeans_rcpp` and `clust.MBatchKMeans` now check that
  `CENTROIDS` is a matrix when it is set, instead of failing in
  `ClusterR` during training.
- `clust.tclust` now supports the Gaussian parsimonious clustering
  models via `restr = "GPCM"` and the new `pars` parameter.
- `LearnerClust$save_assignments` now checks that it is set to a single
  `TRUE` or `FALSE`.

### Bug fixes

- `clust.ap` now predicts with the similarity function `s` used for
  training, which it stores in the model.
- `clust.ap` can now predict with a similarity function `s` that has no
  `sel` argument, e.g. `function(x) -as.matrix(dist(x))^2`. Previously,
  training worked but predicting failed.
- `clust.clara` (`metric`, `medoids.x`, and `stand`), `clust.dbscan_fpc`
  (`scale` and `seeds`), and `clust.pam` (`stand`) now use the training
  values for prediction checks. Changing these parameters after training
  no longer bypasses the checks or incorrectly prevents prediction.
- `clust.cmeans` now accepts zero `weights`, as long as at least one
  weight is positive, matching
  [`e1071::cmeans()`](https://rdrr.io/pkg/e1071/man/cmeans.html).
- `clust.cmeans`, `clust.kkmeans`, `clust.kmeans`, `clust.kmeans_rcpp`,
  `clust.kproto`, and `clust.MBatchKMeans` now match initial cluster
  centers to the task features by column name instead of by position.
- `clust.cobweb`, `clust.em`, `clust.ff`, `clust.kmodes`,
  `clust.kproto`, and `clust.SimpleKMeans` now treat logical features as
  categorical. Previously, they could be ignored or encoded differently
  in training and prediction.
- `clust.dbscan_fpc` now accepts whole-number doubles such as
  `c(10, 20)` for `countmode`. Previously, only integer vectors were
  accepted.
- `clust.featureless` now predicts with the `num_clusters` used for
  training.
- `clust.meanshift` now predicts with the convergence parameters `thr`
  and `iter` used for training, which it stores in the model.
- `clust.optics`, `clust.skmeans`, `clust.stdbscan`, and `clust.tclust`
  now reject hyperparameter values that always fail upstream:
  `minPts = 0` for `clust.optics`, negative `approx` for `clust.optics`
  and `clust.stdbscan`, `method = "kmndirs"` for `clust.skmeans`, and
  `trace` values above 1 for `clust.tclust`.
- `clust.protoclust` now predicts with the distance parameters `method`,
  `diag`, `upper`, and `p` used for training, which it stores in the
  model.
- `clust.silhouette` now returns `NaN` instead of an error when every
  observation is in its own cluster, e.g. for small test sets in
  resampling.
- `clust.specc` now uses the selected `kernel` when no kernel parameters
  are set. Previously, it always used an RBF kernel with an estimated
  `sigma` in this case.
- `clust.xmeans` now initializes `C` to 0.5 so that it is always passed
  to Weka. Previously, Weka reset `C` to 0 whenever any other parameter
  was set.

## mlr3cluster 0.6.0

CRAN release: 2026-09-17

### New task generators

- `tgen("blobs")` is a new task generator for isotropic Gaussian blobs
  with configurable number of clusters `k`, dimensions `d`, and
  within-cluster standard deviation `sd`.
- `tgen("moons")` is a new task generator for two interleaving half
  circles with configurable noise `sd`, a standard non-convex test case
  for density-based clustering.

### Other improvements

- Cluster learners can now declare the standard mlr3 learner properties
  such as `"featureless"`, `"weights"`, `"importance"`, and
  `"selected_features"`. Previously
  `mlr_reflections$learner_properties$clust` only allowed `"missings"`
  and `"marshal"` besides the clustering-specific properties.
- [`as_prediction_clust()`](https://mlr3cluster.mlr-org.com/dev/reference/as_prediction_clust.md)
  now stores columns other than `row_ids`, `partition`, `weights`, and
  `prob.*` as extra data instead of rejecting them, so
  [`as.data.table()`](https://rdrr.io/pkg/data.table/man/as.data.table.html)
  and
  [`as_prediction_clust()`](https://mlr3cluster.mlr-org.com/dev/reference/as_prediction_clust.md)
  round-trip predictions with extra data.
- [`as_task_clust()`](https://mlr3cluster.mlr-org.com/dev/reference/as_task_clust.md)
  gained a `label` argument for all methods, matching the `as_task_*()`
  converters in mlr3.
- [`as_task_clust()`](https://mlr3cluster.mlr-org.com/dev/reference/as_task_clust.md)
  now supports matrices.
- [`as_tasks_clust()`](https://mlr3cluster.mlr-org.com/dev/reference/as_task_clust.md)
  converts a `TaskClust` or a list of objects to a list of `TaskClust`.
- `clust.cobweb`, `clust.em`, `clust.ff`, `clust.SimpleKMeans`, and
  `clust.xmeans` now expose Weka’s `do_not_check_capabilities`
  parameter. `clust.cobweb` also exposes `save_data`, and `clust.em`
  exposes `O`.
- `clust.em` and `clust.SimpleKMeans` now support
  [`mlr3::set_threads()`](https://mlr3.mlr-org.com/reference/set_threads.html)
  through their `num_slots` parameter.
- `clust.featureless` now accepts all feature types supported by mlr3
  tasks and declares the `"featureless"` property, since it never uses
  the feature values. Previously it rejected tasks with character,
  factor, ordered, date, or time features.
- `clust.kmeans_rcpp`, `clust.som`, and `clust.tclust` now support
  [`mlr3::set_threads()`](https://mlr3.mlr-org.com/reference/set_threads.html).
  The thread counts of `clust.som` and `clust.tclust` are initialized to
  1 instead of using all available cores, and `clust.tclust` enables
  `parallel` at train time when `n.cores` is greater than one and
  `parallel` is not set explicitly.
- `clust.MBatchKMeans` gained the `threads` parameter, which is passed
  to
  [`ClusterR::predict_KMeans()`](https://mlampros.github.io/ClusterR/reference/predict_KMeans.html)
  and supports
  [`mlr3::set_threads()`](https://mlr3.mlr-org.com/reference/set_threads.html).
- `MeasureClust` gained the `param_set`, `average`, and `predict_sets`
  constructor arguments, matching
  [`mlr3::MeasureRegr`](https://mlr3.mlr-org.com/reference/MeasureRegr.html),
  and cluster measures are now cloneable.
- `PredictionClust` gained the `extra` and `raw` fields introduced in
  mlr3 1.3.0 and 1.6.0. This allows cluster learners to return extra
  data and the raw upstream prediction from `$.predict()`, and both are
  carried through filtering and combining predictions.
- `TaskClust` gained the `extra_args` constructor argument, matching the
  task classes in mlr3.

### Bug fixes

- [`as_task_clust()`](https://mlr3cluster.mlr-org.com/dev/reference/as_task_clust.md)
  now rejects empty `data.frame`s and duplicated column names with an
  informative error, matching the `as_task_*()` converters in mlr3.
- `clust.agnes`, `clust.diana`, `clust.genie`, `clust.hclust`, and
  `clust.protoclust` now tag `k` as required, so unsetting it fails with
  an informative error.
- `clust.ap`, `clust.dbscan`, `clust.hdbscan`, and `clust.xmeans` now
  use logical features. Previously, logical columns were dropped or
  caused an error.
- `clust.ap` no longer fails to predict when `s` is a function name such
  as `"negDistMat"` or the name of a user-defined function.
- `clust.dbscan_fpc` and `clust.hdbscan` now store integer
  `assignments`, and `clust.kproto` no longer stores names on its
  `assignments`, matching the other learners.
- `clust.flexmix` now declares `mvtnorm` as a required package, since
  the default model `FLXMCmvnorm` needs it.
- [`default_fallback()`](https://mlr3.mlr-org.com/reference/default_fallback.html)
  now returns a `clust.featureless` learner with the matching predict
  type for cluster learners, so
  [`resample()`](https://mlr3.mlr-org.com/reference/resample.html) and
  [`benchmark()`](https://mlr3.mlr-org.com/reference/benchmark.html)
  work with the `encapsulate` argument. Previously they failed with
  “Could not find default fallback learner”.
- `PredictionClust` now signals an error of class
  `Mlr3ErrorLearnerPredict` with the number of missing or surplus
  observations when the length of `partition`, `prob`, or `weights` does
  not match `row_ids`, matching mlr3.
- Combining `PredictionClust` objects with a different number of
  clusters with [`c()`](https://rdrr.io/r/base/c.html) now fails with an
  informative `Mlr3ErrorInput`. Previously, this either failed with a
  base R error from [`rbind()`](https://rdrr.io/r/base/cbind.html) or,
  when one of them was empty, silently succeeded.

## mlr3cluster 0.5.0

CRAN release: 2026-08-21

### New learners

- `clust.gmeans`: G-means clustering from the gmeans package, which
  extends k-means by automatically determining the number of clusters.
- `clust.kmeans_rcpp`: K-means clustering via
  [`ClusterR::KMeans_rcpp()`](https://mlampros.github.io/ClusterR/reference/KMeans_rcpp.html)
  from the ClusterR package.
- `clust.kmodes`: K-modes clustering for categorical data from the klaR
  package.

### New measures

- `clust.sse_ratio`: Within-cluster sum of squares divided by total sum
  of squares, a normalized measure of cluster compactness.

### Other improvements

- `clust.cobweb` now exposes the `output_debug_info` parameter, matching
  the other RWeka-based learners.
- `clust.cobweb`, `clust.em`, `clust.ff`, and `clust.SimpleKMeans` now
  support marshaling.
- `clust.kcca` now exposes simulated annealing through
  `classify = "simann"` and the `simann` parameter.
- `clust.meanshift` now predicts on new data. It runs mean shift from
  each observation with the bandwidth and convergence threshold used for
  training, then assigns the observation to the mode it reaches.
  Previously, prediction warned and returned the training partition.
- `clust.movMF` now exposes the `ids` parameter, which initializes the
  EM algorithm from fixed component memberships.
- `clust.protoclust` now predicts on new data by assigning each
  observation to the cluster with the nearest prototype. Previously,
  prediction warned and returned the training partition. Its model now
  stores the fitted object and training data in a list.
- `clust.skmeans` now exposes `start` for selecting the initialization
  and `maxchains` for the `"pclust"` and `"LIHC"` methods.
- `clust.stdbscan` now supports observation weights through `weights`,
  matching `clust.dbscan`.

### Bug fixes

- Clustering measures now handle character features consistently with
  factor and ordered features. Distance-based measures use Gower
  distances instead of treating character values as missing, while
  measures that require numeric features report an informative error.
- [`as_prediction_clust()`](https://mlr3cluster.mlr-org.com/dev/reference/as_prediction_clust.md)
  now converts whole-numbered `partition` values to integers instead of
  rejecting them.
- `clust.agnes`, `clust.diana`, `clust.genie`, and `clust.hclust` now
  validate `k` against the number of training observations when
  predicting. They previously used the number of rows in the new data
  even though [`cutree()`](https://rdrr.io/r/stats/cutree.html) cuts the
  training tree.
- `clust.ap` now breaks similarity ties deterministically when
  predicting, matching the assignment rule of the apcluster package.
- `clust.ap` no longer fails to train on tasks with a feature named `m`.
- `clust.bico` and `clust.kcca` now require `k >= 2`, matching their
  existing training requirements. Invalid values now fail when set
  rather than during training.
- `clust.clara` and `clust.pam` now reject prediction when trained with
  `stand = TRUE`, because
  [`clue::cl_predict()`](https://rdrr.io/pkg/clue/man/cl_predict.html)
  would otherwise assign clusters using unstandardized new data.
- `clust.cmeans` now returns a plain probability matrix without `clue`’s
  internal attributes.
- `clust.cobweb`, `clust.ff`, and `clust.xmeans` now allow the seed
  `S = 0`, which Weka accepts, matching the seed bound of `clust.em` and
  `clust.SimpleKMeans`.
- `clust.dbscan_fpc` now rejects prediction when trained with
  `scale = TRUE`. This prevents comparisons between unscaled new data
  and `eps`, which applies to the scaled training data.
- `clust.hclust` and `clust.protoclust` now require the Minkowski power
  `p` to be greater than 0, matching
  [`stats::dist()`](https://rdrr.io/r/stats/dist.html).
- `clust.hdbscan` now requires `minPts >= 2`, matching
  [`dbscan::hdbscan()`](https://michael.hahsler.net/dbscan/reference/hdbscan.html).
  Smaller values now fail when set rather than during training.
- `clust.kcca` now validates `initcent` as a single string and documents
  its default as `"randomcent"`. Invalid values now fail when set rather
  than producing an obscure S4 validity error during training.
- `clust.kcca` no longer exposes the `ntry` and `min.size` parameters,
  which are
  [`flexclust::qtclust()`](https://rdrr.io/pkg/flexclust/man/qtclust.html)
  control options that
  [`flexclust::kcca()`](https://rdrr.io/pkg/flexclust/man/kcca.html)
  ignores.
- `clust.kkmeans` now resolves prediction distance ties with `"first"`
  instead of `"random"`, so predictions are reproducible without setting
  a seed.
- `clust.mclust` now stores `$assignments` as an integer vector,
  consistent with the other learners, instead of the double vector
  returned by mclust.
- `clust.optics`, `clust.som`, and `clust.tclust` now coerce logical
  features to numeric, so tasks with only logical features train and
  predict instead of erroring in the upstream packages.
- `clust.SimpleKMeans` now declares `min_density` as a nonnegative
  double instead of a positive integer, since Weka accepts fractional
  canopy densities.
- `PredictionClust` now preserves measure weights from tasks with a
  `weights_measure` column in `$weights` and
  [`as.data.table()`](https://rdrr.io/pkg/data.table/man/as.data.table.html)
  instead of dropping them.
- `PredictionClust` now errors during construction when a partition
  label has no matching `prob` column, instead of silently accepting
  inconsistent predictions.

## mlr3cluster 0.4.1

CRAN release: 2026-07-10

### Bug fixes

- `clust.agnes`, `clust.diana`, `clust.genie`, `clust.hclust`, and
  `clust.protoclust` now cut the tree at the current `k` when
  predicting, so changing `k` between training and prediction takes
  effect.
- `clust.ap` no longer errors when affinity propagation finds a single
  cluster.
- `clust.bico` now reclusters the BICO coreset with k-means via
  [`stream::DSC_TwoStage()`](https://michael.hahsler.net/stream/reference/DSC_TwoStage.html),
  so `k` determines the number of predicted clusters instead of
  returning the raw micro-clusters. Training warns when the coreset is
  too small to produce `k` clusters.
- `clust.clara` now errors informatively when predicting with
  `metric = "jaccard"` or `medoids.x = FALSE` instead of failing with an
  obscure upstream error.
- `clust.dbscan_fpc` now errors informatively when predicting after
  training with `seeds = FALSE` instead of failing with an obscure
  upstream error.
- `clust.flexmix` now trains via
  [`flexmix::stepFlexmix()`](https://rdrr.io/pkg/flexmix/man/stepFlexmix.html),
  so `nrep` actually runs repeated EM initializations and keeps the best
  fit instead of being silently ignored. Setting `nrep` together with
  `cluster` now errors.
- `clust.genie`, `clust.kkmeans`, and `clust.kproto` now error
  informatively during training when the task has fewer than 2 features,
  which the upstream implementations cannot handle.
- `clust.kkmeans` now predicts by assigning observations to the nearest
  cluster centroid in the kernel-induced feature space, since
  input-space distances produced wrong assignments for nonlinear
  kernels. The model is now a list with the fitted object, training
  data, and per-cluster kernel statistics.
- `clust.movMF` now derives the stored `$assignments` from the predict
  method, so predicting on the training data yields the training
  assignments.
- `clust.som` now predicts and derives the stored `$assignments` via
  [`kohonen::map()`](https://rdrr.io/pkg/kohonen/man/map.kohonen.html),
  so models trained with `keep.data = FALSE` no longer fail at predict
  or store empty assignments.
- `clust.stdbscan` now errors during training when the task does not
  have exactly 3 features (two spatial coordinates and one temporal
  coordinate) instead of silently using the wrong columns.
- `clust.tclust` no longer exposes the `iter.max` parameter, which is
  deprecated in tclust 2.0 in favor of `niter1`, `niter2`, and `nkeep`.
- `clust.wss` and `clust.entropy` now return `NaN` instead of 0 for
  empty predictions, which for `clust.wss` silently skewed aggregated
  resampling scores.
- `PredictionClust`: combined and empty prediction data now retain the
  `PredictionData` class, so
  [`resample()`](https://mlr3.mlr-org.com/reference/resample.html) no
  longer errors on resampling iterations with an empty test set.
- `PredictionClust`: when the partition is derived from a probability
  matrix, it now uses the cluster labels from the column names instead
  of the column positions.
- `PredictionClust`: empty prob predictions now combine with non-empty
  ones without error and no longer serialize a spurious `prob.V1` column
  via
  [`as.data.table()`](https://rdrr.io/pkg/data.table/man/as.data.table.html).
- `PredictionClust`:
  [`as.data.table()`](https://rdrr.io/pkg/data.table/man/as.data.table.html)
  no longer drops the partition column for prob-only predictions
  constructed with `check = FALSE`, returning `NA` partitions instead.

## mlr3cluster 0.4.0

CRAN release: 2026-06-11

### New learners

- `clust.flexmix`: Finite mixture model clustering from the flexmix
  package.
- `clust.genie`: Genie hierarchical clustering from the genieclust
  package.
- `clust.kcca`: K-centroids cluster analysis from the flexclust package,
  supporting k-means, k-medians, spherical, Jaccard, and extended
  Jaccard families.
- `clust.movMF`: Von Mises-Fisher mixture clustering from the movMF
  package.
- `clust.skmeans`: Spherical k-means clustering from the skmeans
  package.
- `clust.som`: Self-organizing maps from the kohonen package.
- `clust.stdbscan`: ST-DBSCAN spatio-temporal clustering from the
  stdbscan package
  ([\#83](https://github.com/mlr-org/mlr3cluster/issues/83)).
- `clust.tclust`: Robust trimmed clustering from the tclust package.

### New measures

- `clust.avg_between`: Average between-cluster distance.
- `clust.avg_within`: Average within-cluster distance.
- `clust.davies_bouldin`: Davies-Bouldin index.
- `clust.dunn2`: Alternative Dunn index using average distances.
- `clust.entropy`: Cluster size distribution entropy.
- `clust.pearsongamma`: Pearson Gamma correlation between distances and
  cluster membership.
- `clust.wb_ratio`: Within/between distance ratio.

### Other improvements

- Learners no longer store the training data or dissimilarity matrix in
  the model by default: `clust.agnes`, `clust.diana`, `clust.fanny`, and
  `clust.pam` now expose `keep.diss` and `keep.data`, `clust.clara` and
  `clust.kproto` expose `keep.data`, and `clust.ap` exposes
  `includeSim`, all initialized to `FALSE`. Set the respective parameter
  to `TRUE` to restore the previous behavior.
- Clustering quality measures `clust.ch`, `clust.dunn`, and `clust.wss`
  are now computed natively instead of relying on
  [`fpc::cluster.stats()`](https://rdrr.io/pkg/fpc/man/cluster.stats.html).
  The fpc package is no longer a hard dependency.
- `clust.cobweb`, `clust.em`, `clust.ff`, `clust.SimpleKMeans`, and
  `clust.xmeans` now declare the `missings` property, since Weka handles
  missing attribute values natively.
- `clust.diana` gains the `stop.at.k` parameter from
  [`cluster::diana()`](https://rdrr.io/pkg/cluster/man/diana.html).
- `clust.em` drops the `exclusive` property and `clust.MBatchKMeans`
  drops `fuzzy`. Use the `prob` predict type to select learners with
  soft memberships.

### Bug fixes

- `mlr3cluster` is now added to `mlr_reflections$loaded_packages` to fix
  errors when using the package in parallel.
- [`as_prediction_clust.data.frame()`](https://mlr3cluster.mlr-org.com/dev/reference/as_prediction_clust.md)
  no longer errors with `unused argument (with = FALSE)` when given a
  plain `data.frame`.
- `clust.cmeans` now reports a proper error message when an invalid
  `weights` value is given instead of failing with a type error.
- `clust.cmeans`, `clust.kkmeans`, and `clust.kmeans` now accept a
  matrix of initial cluster centers for the `centers` parameter,
  matching the upstream functions.
- `clust.cobweb` now declares the `hierarchical` property instead of
  `partitional`, and `clust.meanshift` declares `density` instead of
  `partitional`.
- `clust.dbscan`, `clust.dbscan_fpc`, `clust.hdbscan`, and
  `clust.optics` now declare the `partial` property instead of
  `complete`, since these algorithms can leave observations unassigned
  (noise points labeled 0).
- `clust.featureless` now returns `prob` predictions whose most probable
  cluster matches the predicted `partition`, with cluster column names
  consistent with the other learners supporting the `prob` predict type.
- `clust.silhouette` now returns `NaN` instead of `0` when all
  observations belong to a single cluster, since the silhouette width is
  undefined for k \< 2.

## mlr3cluster 0.3.0

CRAN release: 2026-03-01

- feat: Add CLARA clustering learner `clust.clara` from the cluster
  package.
- feat: Add k-prototypes clustering learner `clust.kproto` from the
  clustMixType package.
- feat: Add spectral clustering learner `clust.specc` from the kernlab
  package.
- fix: `LearnerClustDBSCANfpc` now correctly passes the `newdata`
  argument in the predict method.
- fix: `LearnerClustKKMeans` now correctly passes kernel parameters via
  the `kpar` list to
  [`kernlab::kkmeans()`](https://rdrr.io/pkg/kernlab/man/kkmeans.html).
- fix: `clust.silhouette` measure now has the correct range of
  `[-1, 1]`.
- docs: Fix typos in measure documentation.

## mlr3cluster 0.2.0

CRAN release: 2026-02-04

- feat: `Mlr3Error` and `Mlr3Warning` classes for errors and warnings.
- feat: Add protoclust learner from the protoclust package.
- feat: EM learner now supports probabilistic assignments.
- fix: Update learner parameter sets to match upstream package changes.
- docs: Documentation improvements.
- chore: mlr3cluster now requires R 3.4.0. Following data.table’s
  minimum R version.
- chore: mlr3cluster now requires mlr3 (\>= 1.3.0) and mlr3misc (\>=
  0.19.0).

## mlr3cluster 0.1.12

CRAN release: 2025-11-19

- feat: Add `cluster_selection_epsilon` parameter to HDBSCAN learner and
  initialize `minPts` to 5.
- docs: Better learner example section.

## mlr3cluster 0.1.11

CRAN release: 2025-02-18

- fix: Mclust learner no longer sets the control default with a function
  not in import to stay compliant with paradox package conventions.

## mlr3cluster 0.1.10

CRAN release: 2024-10-03

- feat: Add BIRCH learner from the stream package.
- feat: Add BICO learner from the stream package.

## mlr3cluster 0.1.9

CRAN release: 2024-03-18

- feat: Add DBSCAN learner from the fpc package.
- feat: Add HDBSCAN learner from the dbscan package.
- feat: Add OPTICS learner from the dbscan package.
- chore: Compatibility with upcoming paradox release.
- chore: Move to testthat3.
- refactor: General code refactoring.

## mlr3cluster 0.1.8

CRAN release: 2023-03-12

- feat: Add new task based on `ruspini` dataset.

## mlr3cluster 0.1.7

CRAN release: 2023-03-10

- chore: Replace ‘clusterCrit’ measures with alternatives from cluster
  and fpc packages.
- fix: Remove broken unloading test.

## mlr3cluster 0.1.6

CRAN release: 2022-12-22

- feat: Add states as row names to `usarrests` task.
- fix: Remove dictionary items after unloading package.

## mlr3cluster 0.1.5

CRAN release: 2022-11-01

- feat: Add Mclust learner.
- fix: Fix error associated with new dbscan release.

## mlr3cluster 0.1.4

CRAN release: 2022-08-14

- refactor: General code refactoring.

## mlr3cluster 0.1.3

CRAN release: 2022-04-06

- feat: Add filter to `PredictionClust`.
- fix: Small bug fixes.
- refactor: General code refactoring.

## mlr3cluster 0.1.2

CRAN release: 2021-09-02

- feat: Add Hclust learner.
- feat: Add within sum of squares measure.
- docs: Add tests and documentation for Hclust.
- docs: Add documentation for WSS measure.
- refactor: Code factor adaptations.

## mlr3cluster 0.1.1

CRAN release: 2020-11-15

- feat: Add eight new learners.
- feat: Add `assignments` and `save_assignments` fields to
  `LearnerClust` class.

## mlr3cluster 0.1.0

CRAN release: 2020-10-01

- Initial upload to CRAN.
