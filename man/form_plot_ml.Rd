\name{form_plot_ml}
\alias{form_plot_ml}
\title{Visualize predictive assessment}
\usage{
form_plot_ml(x, type = c("roc", "pr", "calibration", "scores",
  "importance", "shap"), language = c("en", "pt-BR"))
}
\arguments{
\item{x}{Assessment or explanation object.}
\item{type}{Plot type.}
\item{language}{English or Brazilian Portuguese.}
}
\description{Create assessment and explanation plots.}
\value{A ggplot2 object.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
n <- 160
d <- data.frame(x = rnorm(n), z = rnorm(n),
                f = factor(sample(c("a", "b"), n, TRUE)))
d$y <- factor(ifelse(runif(n) < plogis(0.9 * d$x - 0.6 * d$z),
                     "yes", "no"), levels = c("no", "yes"))
train <- d[1:120, ]; test <- d[121:160, ]

if (requireNamespace("ggplot2", quietly = TRUE)) {
  fit <- form_ml_fit(train, "y", c("x", "z"), "yes", engine = "glm")
  val <- form_ml_validate(fit, test)
  # Example 1: ROC curve
  form_plot_ml(val, "roc")
  # Example 2: calibration
  form_plot_ml(val, "calibration")
  # Example 3: precision-recall in Portuguese
  form_plot_ml(val, "pr", language = "pt-BR")
}
}
