\name{form_choice_design}
\alias{form_choice_design}
\title{Audit a discrete choice design}
\usage{
form_choice_design(data, id, task, alternative, attributes, choice = NULL)
}
\arguments{
\item{data}{Long data frame or metadata-aware form with available alternatives only.}
\item{id, task, alternative}{Distinct respondent, task and alternative column names.}
\item{attributes}{Explicit numeric attribute columns.}
\item{choice}{Optional logical or 0/1 choice column.}
}
\description{Audit a discrete choice design.}
\value{Within-task rank, condition number and variation. Does not certify design
  efficiency.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
d <- expand.grid(alternative = c("A", "B", "C"), task = 1:4, id = 1:30)
d$cost <- rep(c(100, 200, 300), 120) + rnorm(nrow(d), sd = 5)
d$benefit <- rep(c(1, 2, 4), 120)
d$choice <- as.integer(d$alternative == "B")
# Example 1: audit the design before fitting
form_choice_design(d, "id", "task", "alternative",
                   c("cost", "benefit"), "choice")
# Example 2: audit without observed choices
form_choice_design(d, "id", "task", "alternative", c("cost", "benefit"))
# Example 3: single-attribute design
form_choice_design(d, "id", "task", "alternative", "cost", "choice")
}
