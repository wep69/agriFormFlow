\name{form_latent_transition}
\alias{form_latent_transition}
\title{Basic categorical latent Markov model}
\usage{
form_latent_transition(data, id, time, waves, items, k = 2L,
  homogeneous = TRUE, ntry = 10L, maxit = 1000L, seed = 123L)
}
\arguments{
\item{data}{Long data frame or metadata-aware form.}
\item{id, time}{Names of respondent and wave columns.}
\item{waves}{All scheduled wave labels in chronological order, including unobserved
  waves.}
\item{items}{Categorical factor indicators.}
\item{k}{Single number of latent states.}
\item{homogeneous}{Time-homogeneous transition probabilities if TRUE.}
\item{ntry}{Additional random initializations.}
\item{maxit}{Maximum EM iterations.}
\item{seed}{Local random seed.}
}
\description{Basic categorical latent Markov model.}
\value{Original LMest fit, initial and transition probabilities, criteria and warnings.
  Balanced complete panels and invariant measurement model only. No automatic
  convergence certification.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
if (requireNamespace("LMest", quietly = TRUE)) {
  set.seed(2026)
  n <- 250L; T <- 4L
  state <- matrix(0L,n,T); state[,1] <- rbinom(n,1,.5)
  for(t in 2:T) state[,t] <- rbinom(n,1,ifelse(state[,t-1]==1,.8,.2))
  d <- expand.grid(wave=seq_len(T),id=seq_len(n)); s <- as.vector(t(state))
  for(j in 1:4) d[[paste0("q",j)]] <- factor(
    rbinom(n*T,1,ifelse(s==1,.85,.15)),levels=0:1)
  form_latent_transition(d,"id","wave",1:T,paste0("q",1:4),k=2,ntry=5)$criteria
}
}
