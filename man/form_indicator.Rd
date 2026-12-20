\name{form_indicator}
\alias{form_indicator}
\title{Sparse or dense indicator matrix for complete categorical blocks}
\usage{form_indicator(data, active = NULL, storage = c("auto", "sparse", "dense"),
  max_mb = 512)}
\arguments{
\item{data}{Data frame or agri_form_data object without survey design.}
\item{active}{Explicit categorical variables or all categorical columns.}
\item{storage}{Sparse (Matrix), dense, or auto (sparse if available).}
\item{max_mb}{Estimated allocation budget in MiB, not a peak-memory guarantee.}
}
\description{Construct the complete disjunctive indicator matrix and category map
  without fitting MCA.}
\details{Rejects missing values, unused levels, passive categories and protected cells.
  No automatic collapsing or imputation. Checkbox variables should be explicitly
  selected only when their separate binary representation is scientifically justified.}
\value{List with matrix, category_map, counts, Q, J, n, nnz, density, storage,
  dense_bytes, sparse_bytes and object_bytes.}
\examples{
d <- data.frame(a=factor(c("a","b","a")), b=factor(c("x","x","y")))
form_indicator(d, storage="dense")
}
