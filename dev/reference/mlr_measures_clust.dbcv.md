# Density-Based Clustering Validation Index

Calls
[`dbscan::dbcv()`](https://michael.hahsler.net/dbscan/reference/dbcv.html)
from package [dbscan](https://CRAN.R-project.org/package=dbscan).

The density-based clustering validation (DBCV) index compares the
density within clusters to the density between them. The validity of a
cluster \\C_i\\ is defined as \\V(C_i) = \frac{\min\_{j \neq i}
\mathrm{DSPC}(C_i, C_j) - \mathrm{DSC}(C_i)}{\max(\min\_{j \neq i}
\mathrm{DSPC}(C_i, C_j), \mathrm{DSC}(C_i))}\\ where \\\mathrm{DSC}\\ is
the density sparseness of a cluster and \\\mathrm{DSPC}\\ is the density
separation of a pair of clusters. The score returned is the average
validity of the clusters, weighted by their share of all observations.
Higher values indicate dense clusters that are separated by regions of
low density. Unlike measures based on centroids or average distances,
DBCV does not favor convex clusters, which makes it suitable for
density-based learners such as
[`clust.dbscan`](https://mlr3cluster.mlr-org.com/dev/reference/mlr_learners_clust.dbscan.md)
and
[`clust.hdbscan`](https://mlr3cluster.mlr-org.com/dev/reference/mlr_learners_clust.hdbscan.md).

## Details

Observations assigned to cluster 0 are treated as noise, as are clusters
with fewer than 3 observations. Noise only counts toward the total
number of observations, so more noise lowers the score. The score is
`NaN` if fewer than 2 clusters remain.

The full distance matrix is computed, so memory usage grows
quadratically with the number of observations.

## Dictionary

This [mlr3::Measure](https://mlr3.mlr-org.com/reference/Measure.html)
can be instantiated via the
[dictionary](https://mlr3misc.mlr-org.com/reference/Dictionary.html)
[mlr3::mlr_measures](https://mlr3.mlr-org.com/reference/mlr_measures.html)
or with the associated sugar function
[`mlr3::msr()`](https://mlr3.mlr-org.com/reference/mlr_sugar.html):

    mlr_measures$get("clust.dbcv")
    msr("clust.dbcv")

## Meta Information

- Task type: “clust”

- Range: \\\[-1, 1\]\\

- Minimize: FALSE

- Average: macro

- Required Prediction: “partition”

- Required Packages: [mlr3](https://CRAN.R-project.org/package=mlr3),
  [mlr3cluster](https://CRAN.R-project.org/package=mlr3cluster),
  [dbscan](https://CRAN.R-project.org/package=dbscan)

## References

Moulavi D, Jaskowiak PA, Campello RJGB, Zimek A, Sander J (2014).
“Density-Based Clustering Validation.” In *Proceedings of the 2014 SIAM
International Conference on Data Mining*, 839–847.
[doi:10.1137/1.9781611973440.96](https://doi.org/10.1137/1.9781611973440.96)
.

## See also

[Dictionary](https://mlr3misc.mlr-org.com/reference/Dictionary.html) of
[Measures](https://mlr3.mlr-org.com/reference/Measure.html):
[mlr3::mlr_measures](https://mlr3.mlr-org.com/reference/mlr_measures.html)

`as.data.table(mlr_measures)` for a complete table of all (also
dynamically created)
[mlr3::Measure](https://mlr3.mlr-org.com/reference/Measure.html)
implementations.

Other cluster measures:
[`mlr_measures_clust.avg_between`](https://mlr3cluster.mlr-org.com/dev/reference/mlr_measures_clust.avg_between.md),
[`mlr_measures_clust.avg_within`](https://mlr3cluster.mlr-org.com/dev/reference/mlr_measures_clust.avg_within.md),
[`mlr_measures_clust.ch`](https://mlr3cluster.mlr-org.com/dev/reference/mlr_measures_clust.ch.md),
[`mlr_measures_clust.davies_bouldin`](https://mlr3cluster.mlr-org.com/dev/reference/mlr_measures_clust.davies_bouldin.md),
[`mlr_measures_clust.dunn`](https://mlr3cluster.mlr-org.com/dev/reference/mlr_measures_clust.dunn.md),
[`mlr_measures_clust.dunn2`](https://mlr3cluster.mlr-org.com/dev/reference/mlr_measures_clust.dunn2.md),
[`mlr_measures_clust.entropy`](https://mlr3cluster.mlr-org.com/dev/reference/mlr_measures_clust.entropy.md),
[`mlr_measures_clust.pearsongamma`](https://mlr3cluster.mlr-org.com/dev/reference/mlr_measures_clust.pearsongamma.md),
[`mlr_measures_clust.silhouette`](https://mlr3cluster.mlr-org.com/dev/reference/mlr_measures_clust.silhouette.md),
[`mlr_measures_clust.sse_ratio`](https://mlr3cluster.mlr-org.com/dev/reference/mlr_measures_clust.sse_ratio.md),
[`mlr_measures_clust.wb_ratio`](https://mlr3cluster.mlr-org.com/dev/reference/mlr_measures_clust.wb_ratio.md),
[`mlr_measures_clust.wss`](https://mlr3cluster.mlr-org.com/dev/reference/mlr_measures_clust.wss.md)
