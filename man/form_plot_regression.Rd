\name{form_plot_regression}
\alias{form_plot_regression}
\title{Plot regression calibration or scenario contrasts}
\usage{
form_plot_regression(x,language=c("en","pt-BR"))
}
\arguments{
\item{x}{Assessment, scenario contrast, or prediction result.}
\item{language}{English or Brazilian Portuguese.}
}
\description{Plot regression calibration or scenario contrasts.}
\value{Editable ggplot2 object.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
n <- 160
d <- data.frame(
  extension = factor(sample(c("none", "public", "private"), n, TRUE)),
  area = rnorm(n, 10, 3))
eta <- -0.5 + 0.8 * (d$extension == "public") +
  1.2 * (d$extension == "private") + 0.08 * d$area
d$adoption <- factor(ifelse(runif(n) < plogis(eta), "yes", "no"),
                     levels = c("no", "yes"))
d$practice <- ordered(sample(c("low", "mid", "high"), n, TRUE,
                             prob = c(0.3, 0.4, 0.3)),
                      levels = c("low", "mid", "high"))
d$plan <- factor(sample(c("fixed", "soil_based", "mixed"), n, TRUE))

if (requireNamespace("ggplot2", quietly = TRUE)) {
  fit <- form_regression(d, adoption ~ extension + area,
                         family = "binary")
  val <- form_regression_validate(fit, d, assessment = "apparent")
  # Example 1: calibration plot
  form_plot_regression(val)
  # Example 2: Portuguese labels
  form_plot_regression(val, language = "pt-BR")
}
}
