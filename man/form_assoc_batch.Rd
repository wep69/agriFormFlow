\name{form_assoc_batch}
\alias{form_assoc_batch}
\title{Batch nominal association with a declared multiplicity family}
\usage{
form_assoc_batch(data, variables = NULL, groups = NULL,
  scope = c("all", "within", "between"),
  adjust = c("holm", "BY", "BH", "bonferroni", "none"),
  B = 9999, seed = 123, min_n = 5, max_pairs = 10000,
  max_cells = 100000, redundancy = 0.85)
}
\arguments{
\item{data}{Data frame or agri_form_data; independent respondents only.}
\item{variables}{Categorical columns.}
\item{groups}{Optional named disjoint blocks partitioning variables.}
\item{scope}{All, within-block or between-block pairs.}
\item{adjust}{Multiplicity correction.}
\item{B}{Monte Carlo replicates.}
\item{seed}{Local reproducible seed.}
\item{min_n}{Minimum eligible pairwise count.}
\item{max_pairs}{Maximum planned comparisons.}
\item{max_cells}{Maximum cells in any table.}
\item{redundancy}{Descriptive threshold for bias-corrected Cramer's V.}
}
\description{Produce compact pairwise nominal association results with planned-family
  adjusted p-values and failure status.}
\details{Protected cells are omitted pairwise. Ordinal items are treated as nominal. All
  planned comparisons count in multiplicity correction even if a test fails. Holm is the
  default; BH requires suitable dependence assumptions. High association is not proof of
  redundant content. Do not use for paired observations, repeated measures,
  multiple-response block inference or complex surveys.}
\value{List containing pairs, redundancy flags and metadata.}
\examples{
d <- data.frame(a=rep(c("x","y"),10), b=rep(c("u","v"),each=10))
form_assoc_batch(d, B=99)
}
