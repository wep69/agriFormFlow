\name{form_sample_adequacy}
\alias{form_sample_adequacy}
\title{Screen sample information for a declared analysis block}
\usage{
form_sample_adequacy(data, variables,
  method = c("CA", "MCA", "EFA", "CFA", "IRT", "LCA", "regression", "reliability"),
  parameters = NULL, weights = NULL, group = NULL, sparse_n = 5L)
}
\arguments{
\item{data}{Form or data frame.}
\item{variables}{Explicit analysis columns.}
\item{method}{Intended method, for tailored diagnostic guidance only.}
\item{parameters}{Optional analyst-specified number of free parameters.}
\item{weights}{Optional numeric vector aligned to rows, or column name. No design
  inference.}
\item{group}{Optional grouping column for complete-case group counts.}
\item{sparse_n}{Descriptive minimum observed count; not an adequacy rule.}
}
\description{Screen sample information for a declared analysis block.}
\value{Aggregate sample, category, group and pairwise complete-count tables and method
  guidance.}
\details{Protected values are masked in a copy. Declared but unobserved factor levels
  are retained in counts. Nonfinite numeric values count as unavailable. No observations
  or categories are removed from the input. A supplied design is flagged, not used for
  inferential calculations.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")} ,
  \code{vignette("v14-validation")}. Follow the prerequisites and inspect the
  diagnostics; some chunks require optional packages or prior chunks.}
\examples{
data(farmer_adoption)
# Example 1: screen an MCA block
form_sample_adequacy(farmer_adoption,
                     c("region", "extension", "adoption", "soil_test"),
                     method = "MCA")
# Example 2: screen a regression block with declared parameters
form_sample_adequacy(farmer_adoption, c("adoption", "region"),
                     method = "regression", parameters = 4)
# Example 3: sparse-category screen
form_sample_adequacy(farmer_adoption, c("adoption", "irrigation"),
                     method = "CA", sparse_n = 10)
}
