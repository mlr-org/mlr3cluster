
<!-- README.md is generated from README.Rmd. Please edit that file -->

# mlr3cluster <img src="man/figures/logo.png" align="right" width = "120" />

Package website: [release](https://mlr3cluster.mlr-org.com/) \|
[dev](https://mlr3cluster.mlr-org.com/dev/)

Cluster analysis for **[mlr3](https://github.com/mlr-org/mlr3/)**.

<!-- badges: start -->

[![r-cmd-check](https://github.com/mlr-org/mlr3cluster/actions/workflows/r-cmd-check.yml/badge.svg)](https://github.com/mlr-org/mlr3cluster/actions/workflows/r-cmd-check.yml)
[![CRAN
status](https://www.r-pkg.org/badges/version/mlr3cluster)](https://CRAN.R-project.org/package=mlr3cluster)
[![StackOverflow](https://img.shields.io/badge/stackoverflow-mlr3-orange.svg)](https://stackoverflow.com/questions/tagged/mlr3)
[![Mattermost](https://img.shields.io/badge/chat-mattermost-orange.svg)](https://lmmisld-lmu-stats-slds.srv.mwn.de/mlr_invite/)
<!-- badges: end -->

**mlr3cluster** is an extension package for cluster analysis within the
**[mlr3](https://github.com/mlr-org/mlr3)** ecosystem. It is a successor
of clustering capabilities of
**[mlr2](https://github.com/mlr-org/mlr)**.

## Installation

Install the last release from CRAN:

``` r
install.packages("mlr3cluster")
```

Install the development version from GitHub:

``` r
# install.packages("pak")
pak::pak("mlr-org/mlr3cluster")
```

## Feature Overview

The current version of **mlr3cluster** contains:

- A selection of 39 clustering learners that represent a wide variety of
  clusterers: partitional, hierarchical, fuzzy, etc.
- A selection of 13 performance measures
- Two built-in tasks to get started with clustering

Also, the package is integrated with
**[mlr3viz](https://github.com/mlr-org/mlr3viz)** which enables you to
create great visualizations with just one line of code!

## Cluster Analysis

### Cluster Learners

| Key | Label | Packages |
|:---|:---|:---|
| [clust.MBatchKMeans](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.MBatchKMeans) | Mini Batch K-Means | [ClusterR](https://cran.r-project.org/package=ClusterR) |
| [clust.SimpleKMeans](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.SimpleKMeans) | K-Means (Weka) | [RWeka](https://cran.r-project.org/package=RWeka) |
| [clust.agnes](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.agnes) | Agglomerative Nesting | [cluster](https://cran.r-project.org/package=cluster) |
| [clust.ap](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.ap) | Affinity Propagation | [apcluster](https://cran.r-project.org/package=apcluster) |
| [clust.bico](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.bico) | BICO | [stream](https://cran.r-project.org/package=stream) |
| [clust.birch](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.birch) | BIRCH | [stream](https://cran.r-project.org/package=stream) |
| [clust.clara](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.clara) | CLARA | [cluster](https://cran.r-project.org/package=cluster), [clue](https://cran.r-project.org/package=clue) |
| [clust.cmeans](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.cmeans) | Fuzzy C-Means | [e1071](https://cran.r-project.org/package=e1071), [clue](https://cran.r-project.org/package=clue) |
| [clust.cobweb](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.cobweb) | Cobweb | [RWeka](https://cran.r-project.org/package=RWeka) |
| [clust.dbscan](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.dbscan) | DBSCAN | [dbscan](https://cran.r-project.org/package=dbscan) |
| [clust.dbscan_fpc](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.dbscan_fpc) | DBSCAN (fpc) | [fpc](https://cran.r-project.org/package=fpc) |
| [clust.diana](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.diana) | Divisive Analysis | [cluster](https://cran.r-project.org/package=cluster) |
| [clust.em](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.em) | Expectation-Maximization | [RWeka](https://cran.r-project.org/package=RWeka) |
| [clust.fanny](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.fanny) | Fuzzy Analysis | [cluster](https://cran.r-project.org/package=cluster) |
| [clust.featureless](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.featureless) | Featureless Clustering Learner |  |
| [clust.ff](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.ff) | Farthest First | [RWeka](https://cran.r-project.org/package=RWeka) |
| [clust.flexmix](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.flexmix) | Finite Mixture Model | [flexmix](https://cran.r-project.org/package=flexmix), [mvtnorm](https://cran.r-project.org/package=mvtnorm) |
| [clust.genie](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.genie) | Genie Hierarchical Clustering | [genieclust](https://cran.r-project.org/package=genieclust) |
| [clust.gmeans](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.gmeans) | G-Means | [gmeans](https://cran.r-project.org/package=gmeans) |
| [clust.hclust](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.hclust) | Hierarchical Clustering | stats |
| [clust.hdbscan](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.hdbscan) | HDBSCAN | [dbscan](https://cran.r-project.org/package=dbscan) |
| [clust.kcca](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.kcca) | K-Centroids Cluster Analysis | [flexclust](https://cran.r-project.org/package=flexclust) |
| [clust.kkmeans](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.kkmeans) | Kernel K-Means | [kernlab](https://cran.r-project.org/package=kernlab) |
| [clust.kmeans](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.kmeans) | K-Means | stats, [clue](https://cran.r-project.org/package=clue) |
| [clust.kmeans_rcpp](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.kmeans_rcpp) | K-Means (ClusterR) | [ClusterR](https://cran.r-project.org/package=ClusterR) |
| [clust.kmodes](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.kmodes) | K-Modes | [klaR](https://cran.r-project.org/package=klaR) |
| [clust.kproto](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.kproto) | K-Prototypes | [clustMixType](https://cran.r-project.org/package=clustMixType) |
| [clust.mclust](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.mclust) | Gaussian Mixture Model | [mclust](https://cran.r-project.org/package=mclust) |
| [clust.meanshift](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.meanshift) | Mean Shift | [LPCM](https://cran.r-project.org/package=LPCM) |
| [clust.movMF](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.movMF) | von Mises-Fisher Mixture | [movMF](https://cran.r-project.org/package=movMF) |
| [clust.optics](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.optics) | OPTICS | [dbscan](https://cran.r-project.org/package=dbscan) |
| [clust.pam](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.pam) | Partitioning Around Medoids | [cluster](https://cran.r-project.org/package=cluster), [clue](https://cran.r-project.org/package=clue) |
| [clust.protoclust](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.protoclust) | Prototype Hierarchical Clustering | [protoclust](https://cran.r-project.org/package=protoclust) |
| [clust.skmeans](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.skmeans) | Spherical K-Means | [skmeans](https://cran.r-project.org/package=skmeans) |
| [clust.som](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.som) | Self-Organizing Maps | [kohonen](https://cran.r-project.org/package=kohonen) |
| [clust.specc](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.specc) | Spectral Clustering | [kernlab](https://cran.r-project.org/package=kernlab) |
| [clust.stdbscan](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.stdbscan) | ST-DBSCAN | [stdbscan](https://cran.r-project.org/package=stdbscan) |
| [clust.tclust](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.tclust) | Robust Trimmed Clustering | [tclust](https://cran.r-project.org/package=tclust) |
| [clust.xmeans](https://mlr3cluster.mlr-org.com/reference/mlr_learners_clust.xmeans) | X-Means | [RWeka](https://cran.r-project.org/package=RWeka) |

### Cluster Measures

| Key | Label | Packages |
|:---|:---|:---|
| [clust.avg_between](https://mlr3cluster.mlr-org.com/reference/mlr_measures_clust.avg_between) | Average Between | [cluster](https://cran.r-project.org/package=cluster) |
| [clust.avg_within](https://mlr3cluster.mlr-org.com/reference/mlr_measures_clust.avg_within) | Average Within | [cluster](https://cran.r-project.org/package=cluster) |
| [clust.ch](https://mlr3cluster.mlr-org.com/reference/mlr_measures_clust.ch) | Calinski Harabasz |  |
| [clust.davies_bouldin](https://mlr3cluster.mlr-org.com/reference/mlr_measures_clust.davies_bouldin) | Davies-Bouldin |  |
| [clust.dbcv](https://mlr3cluster.mlr-org.com/reference/mlr_measures_clust.dbcv) | Density-Based Clustering Validation | [dbscan](https://cran.r-project.org/package=dbscan) |
| [clust.dunn](https://mlr3cluster.mlr-org.com/reference/mlr_measures_clust.dunn) | Dunn | [cluster](https://cran.r-project.org/package=cluster) |
| [clust.dunn2](https://mlr3cluster.mlr-org.com/reference/mlr_measures_clust.dunn2) | Dunn2 | [cluster](https://cran.r-project.org/package=cluster) |
| [clust.entropy](https://mlr3cluster.mlr-org.com/reference/mlr_measures_clust.entropy) | Entropy |  |
| [clust.pearsongamma](https://mlr3cluster.mlr-org.com/reference/mlr_measures_clust.pearsongamma) | Pearson Gamma | [cluster](https://cran.r-project.org/package=cluster) |
| [clust.silhouette](https://mlr3cluster.mlr-org.com/reference/mlr_measures_clust.silhouette) | Silhouette | [cluster](https://cran.r-project.org/package=cluster) |
| [clust.sse_ratio](https://mlr3cluster.mlr-org.com/reference/mlr_measures_clust.sse_ratio) | Within/Total Ratio |  |
| [clust.wb_ratio](https://mlr3cluster.mlr-org.com/reference/mlr_measures_clust.wb_ratio) | Within/Between Ratio | [cluster](https://cran.r-project.org/package=cluster) |
| [clust.wss](https://mlr3cluster.mlr-org.com/reference/mlr_measures_clust.wss) | Within Sum of Squares |  |

## Example

``` r
library(mlr3)
library(mlr3cluster)

task = tsk("usarrests")
task
#> 
#> ── <TaskClust> (50x4): US Arrests ──────────────────────────────────────────────
#> • Target:
#> • Properties: -
#> • Features (4):
#>   • int (2): Assault, UrbanPop
#>   • dbl (2): Murder, Rape

learner = lrn("clust.kmeans")
prediction = learner$train(task)$predict(task)
measures = msrs(c("clust.wss", "clust.silhouette"))
prediction$score(measures, task)
#>        clust.wss clust.silhouette 
#>     9.639903e+04     5.926554e-01
```

## More Resources

Check out the
**[blogpost](https://www.r-bloggers.com/2020/10/introducing-mlr3cluster-cluster-analysis-package/)**
for a more detailed introduction to the package. Also,
**[mlr3book](https://mlr3book.mlr-org.com/chapters/chapter13/beyond_regression_and_classification.html#sec-cluster)**
has a section on clustering.

## Future Plans

- Add more learners and measures
- Integrate the package with
  **[mlr3pipelines](https://github.com/mlr-org/mlr3pipelines)** (work in
  progress)

If you have any questions, feedback or ideas, feel free to open an issue
[here](https://github.com/mlr-org/mlr3cluster/issues).
