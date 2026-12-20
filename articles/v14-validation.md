# Statistical Validation, Backend Cross-Checks, Reproducible Resampling, and Package-Level Assurance

## 1. Why statistical software needs several kinds of validation

`agriFormFlow` is an orchestration package. Some calculations are
implemented directly because they are small, transparent, and useful for
teaching; other procedures delegate estimation to established R packages
such as `ca`, `survey`, `GDAtools`, `DescTools`, `MRCV`, `MCAvariants`,
`FactoMineR`, and `missMDA`.

Validation therefore cannot be reduced to “the code ran without an
error.” Four distinct questions must be addressed:

1.  **Mathematical identity:** does a directly implemented
    transformation satisfy known algebraic identities?
2.  **Backend equivalence:** does an adapter reproduce the numerical
    quantity supplied by the backend it claims to wrap?
3.  **Behavioral safeguard:** does the function fail clearly when the
    requested method is unsupported or scientifically ambiguous?
4.  **Package integration:** do examples, tests, vignettes, reports, and
    the application continue to work together after changes?

This vignette demonstrates all four levels. It is designed as both a
teaching document and a reproducible checklist for local validation.

The existence of a successful software cross-check does not prove that a
future dataset is scientifically suitable for a method. Software
validity and scientific validity are complementary. Questionnaire
design, sampling, coding, measurement quality, and the substantive
question remain the researcher’s responsibility.

## 2. Learning objectives

After this vignette, the reader should be able to:

1.  distinguish unit tests, numerical identities, backend cross-checks,
    and full package checks;
2.  reproduce the CA inertia identity;
3.  compare native CA with the `ca` package while allowing arbitrary
    axis sign reversal;
4.  cross-check indicator and adjusted MCA quantities against the
    reference implementation;
5.  validate specific MCA coordinates against `GDAtools`;
6.  verify exact McNemar logic against a binomial calculation;
7.  verify ordinal, stratified, and multiple-response wrappers against
    independent backends;
8.  validate survey calibration totals, domains, raking, and replicate
    designs;
9.  test ordered-MCA safeguards and between-class geometry;
10. verify deterministic bootstrap results using frozen seeds;
11. distinguish a plotting/reporting test from a statistical estimator
    test;
12. run the full `testthat`, vignette-rendering, build, and
    `R CMD check` sequence locally;
13. understand how bibliographic metadata used in the vignettes is
    audited separately from numerical code.

## 3. Validation architecture

The package validation strategy can be summarized as:

| Layer | Example | What failure would indicate |
|----|----|----|
| Mathematical identity | CA inertia = chi-square / n | direct implementation error |
| Independent backend | native CA vs `ca` | adapter/decomposition mismatch |
| Reference function | gamma vs `DescTools` | measure definition mismatch |
| Exact distribution | exact McNemar vs `binom.test` | conditional inference error |
| Design invariant | calibrated weights reproduce totals | survey-wrapper error |
| Reproducibility | same seed -\> same bootstrap CI | uncontrolled randomness |
| Guardrail | ordered MCA rejects unordered factors | unsafe silent fallback |
| Interface | Shiny object constructs | integration regression |
| Documentation | all vignettes render | stale examples/API mismatch |
| Package release | `R CMD check` | packaging, dependency, examples, tests, docs |

## 4. Start with a deterministic contingency table

``` r

tab <- matrix(
  c(
    20,10,5,
    12,25,8,
    9,7,18
  ),
  3,
  byrow = TRUE,
  dimnames = list(
    c("A","B","C"),
    c("x","y","z")
  )
)
tab
#>    x  y  z
#> A 20 10  5
#> B 12 25  8
#> C  9  7 18
```

A frozen table is preferable to random simulation for fundamental
algebraic tests because failures remain easy to reproduce.

## 5. CA total inertia identity

For ordinary correspondence analysis,

``` math
I = \frac{\chi^2}{n}.
```

This connects CA geometry directly to the classical Pearson test
([Greenacre 2017](#ref-greenacre2017)).

``` r

z <- ca_fit(
  tab,
  backend = "native",
  nd = 2
)

z$inertia_total
#> [1] 0.2242494
z$chisq / z$n
#> [1] 0.2242494

stopifnot(
  isTRUE(
    all.equal(
      z$inertia_total,
      z$chisq / z$n,
      tolerance = 1e-10
    )
  )
)
```

### 5.1 What this test detects

The identity can reveal errors in:

- normalization by the grand total;
- expected frequencies;
- standardized residual matrix construction;
- singular-value aggregation;
- accidental use of percentages instead of proportions.

It does not validate every coordinate convention; that requires a
backend comparison.

## 6. Native CA versus the `ca` package

The `ca` package is a published reference implementation ([Nenadić and
Greenacre 2007](#ref-nenadic2007)).

``` r

a <- ca_fit(tab, backend = "native", nd = 2)
b <- ca_fit(tab, backend = "ca", nd = 2)

all.equal(
  a$eigen,
  b$eigen,
  tolerance = 1e-10
)
#> [1] TRUE
```

Compare principal coordinates up to sign:

``` r

all.equal(
  abs(a$row$principal),
  abs(b$row$principal),
  tolerance = 1e-8
)
#> [1] TRUE

all.equal(
  abs(a$col$principal),
  abs(b$col$principal),
  tolerance = 1e-8
)
#> [1] TRUE
```

## 7. Why absolute-coordinate comparison is legitimate here

A singular vector and its negative represent the same axis. One correct
implementation can orient Dimension 1 opposite to another without
changing the geometry.

Therefore, a validation test that requires identical signs would create
false failures. Suitable invariant checks include:

- eigenvalues;
- absolute coordinates after consistent scaling;
- pairwise distances;
- contributions;
- cos2;
- reconstructed standardized residual structure.

## 8. Indicator MCA cross-check

Generate a reproducible categorical dataset:

``` r

set.seed(401)
d <- data.frame(
  a = factor(sample(letters[1:3], 100, TRUE)),
  b = factor(sample(c("m","n"), 100, TRUE)),
  c = factor(sample(c("u","v","w"), 100, TRUE))
)
```

Fit through `agriFormFlow`:

``` r

m <- mca_fit(
  d,
  method = "indicator",
  nd = 2
)
```

Fit the direct reference implementation:

``` r

direct <- ca::mjca(
  d,
  lambda = "indicator",
  nd = 2,
  ps = ":",
  reti = TRUE
)
```

Check eigenvalues and percentages:

``` r

all.equal(
  m$eigen,
  direct$sv^2,
  tolerance = 1e-12
)
#> [1] TRUE

all.equal(
  m$percent,
  100 * m$eigen / direct$inertia.t,
  tolerance = 1e-12
)
#> [1] TRUE
```

## 9. Why the MCA denominator matters

A common implementation/reporting error is to compute an adjusted MCA
eigenvalue correctly but divide it by an inertia total corresponding to
a different MCA convention.

The result can look plausible while producing incorrect dimension
percentages.

Validation must therefore check both numerator and denominator
definitions, not merely whether the object contains eigenvalues.

## 10. Adjusted MCA denominator

``` r

set.seed(402)
d2 <- data.frame(
  a = factor(sample(letters[1:3], 120, TRUE)),
  b = factor(sample(c("m","n"), 120, TRUE)),
  c = factor(sample(c("u","v","w"), 120, TRUE)),
  d = factor(sample(c("p","q"), 120, TRUE))
)

ma <- mca_fit(
  d2,
  method = "adjusted",
  nd = 2
)

all.equal(
  ma$percent,
  100 * ma$eigen / ma$total_inertia,
  tolerance = 1e-12
)
#> [1] TRUE
```

This guard explicitly prevents mixing raw-indicator and adjusted inertia
conventions.

## 11. Specific MCA adapter cross-check

Specific MCA excludes declared categories from the active geometry while
retaining the respondent structure. `GDAtools` is the reference backend
used by the package for this variant ([Robette 2026](#ref-gdatools2025);
[Le Roux and Rouanet 2005](#ref-lerouxRouanet2005)).

``` r

set.seed(403)
d3 <- data.frame(
  a = factor(sample(c("x","y","DK"), 100, TRUE)),
  b = factor(sample(c("m","n"), 100, TRUE)),
  c = factor(sample(c("u","v"), 100, TRUE))
)
```

Wrapper and direct backend:

``` r

sp <- mca_fit(
  d3,
  method = "specific",
  passive = "a:DK",
  nd = 2
)

sp_direct <- GDAtools::speMCA(
  d3,
  excl = "a.DK",
  ncp = 2
)

all.equal(
  abs(sp$categories$coord),
  abs(sp_direct$var$coord),
  tolerance = 1e-10
)
#> [1] TRUE
```

Again, axis sign reversal is allowed.

## 12. Bootstrap reproducibility

A resampling function must be stochastic when the seed changes and
reproducible when the seed is fixed.

``` r

t2 <- matrix(
  c(30,10,12,28),
  2
)

e1 <- assoc_effect(t2, B = 99, seed = 404)
e2 <- assoc_effect(t2, B = 99, seed = 404)

all.equal(
  e1$cramers_v_confint,
  e2$cramers_v_confint
)
#> [1] TRUE
```

## 13. What this reproducibility check detects

It can detect:

- random-number generation outside the controlled seed context;
- parallel/random backend behavior not synchronized with the package
  seed;
- accidental mutation of the data between replicates;
- nondeterministic ordering that affects the returned summary.

It does not prove that the chosen bootstrap is scientifically
appropriate. The resampling unit and design still need to match the data
structure.

## 14. Exact McNemar logic against the conditional binomial distribution

For paired binary data, the exact McNemar test depends on discordant
pairs. The package implementation can be cross-checked against
[`stats::binom.test()`](https://rdrr.io/r/stats/binom.test.html).

``` r

pm <- matrix(
  c(
    15, 2,
    7, 16
  ),
  2,
  byrow = TRUE,
  dimnames = list(
    before = c("yes","no"),
    after = c("yes","no")
  )
)

pm_fit <- assoc_paired(
  pm,
  method = "mcnemar_exact"
)

pm_ref <- stats::binom.test(
  x = pm[1,2],
  n = pm[1,2] + pm[2,1],
  p = 0.5
)

pm_fit$p_value
#> [1] 0.1796875
pm_ref$p.value
#> [1] 0.1796875

stopifnot(
  isTRUE(
    all.equal(
      pm_fit$p_value,
      pm_ref$p.value,
      tolerance = 1e-12
    )
  )
)
```

This cross-check was particularly valuable during development because it
eliminates reliance on a fragile wrapper path and validates the
conditional calculation directly.

## 15. Stratified association cross-check

For a 2 x 2 x K table, compare the Mantel-Haenszel common odds ratio
with base R.

``` r

set.seed(406)
ds <- data.frame(
  training = factor(sample(c("yes","no"), 160, TRUE)),
  adoption = factor(sample(c("yes","no"), 160, TRUE)),
  region = factor(sample(c("N","S","C"), 160, TRUE))
)

zst <- assoc_stratified(
  ds,
  "training",
  "adoption",
  "region"
)

ref_mh <- stats::mantelhaen.test(
  stats::xtabs(~ training + adoption + region, ds),
  correct = FALSE
)

stopifnot(
  isTRUE(
    all.equal(
      unname(zst$mantel_haenszel$estimate),
      unname(ref_mh$estimate),
      tolerance = 1e-12
    )
  )
)
```

## 16. What the stratified check does not validate

Matching the common odds ratio validates the adapter for that quantity.
Separate tests are still needed for:

- CMH statistics;
- stratum-specific odds ratios;
- Breslow-Day homogeneity;
- multiple-stratum construction;
- missing-level behavior.

A good test suite decomposes features rather than assuming one
successful number validates the entire object.

## 17. Ordinal association cross-check

Use a fixed 3 x 3 table and compare Goodman-Kruskal gamma with
`DescTools`.

``` r

otab <- matrix(
  c(
    20,5,2,
    4,18,6,
    1,5,19
  ),
  3,
  byrow = TRUE
)

o <- assoc_ordinal(otab)
ref_gamma <- DescTools::GoodmanKruskalGamma(
  otab,
  conf.level = .95
)

stopifnot(
  isTRUE(
    all.equal(
      o$measures$estimate[1],
      unname(ref_gamma[1]),
      tolerance = 1e-12
    )
  )
)
```

The package also tests Somers’ D and tau-type outputs in the formal
regression suite.

## 18. Multiple-response inference cross-check

[`form_multiselect_assoc()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect_assoc.md)
wraps `MRCV`, whose methods were developed specifically for categorical
variables with multiple response options ([Bilder and Loughin
2004](#ref-bilderLoughin2004); [Koziol and Bilder
2014](#ref-koziolBilder2014)).

``` r

set.seed(407)
md <- data.frame(
  group = factor(sample(c("A","B","C"), 90, TRUE)),
  r1 = rbinom(90,1,.5),
  r2 = rbinom(90,1,.4),
  r3 = rbinom(90,1,.3)
)

mw <- form_multiselect_assoc(
  md,
  c("r1","r2","r3"),
  group = "group",
  B = 19
)

raw_mrcv <- data.frame(
  group = as.integer(md$group),
  md[c("r1","r2","r3")]
)

mr <- MRCV::MI.test(
  raw_mrcv,
  I = 1,
  J = 3,
  type = "rs2",
  B = 19,
  B.max = 19,
  print.status = FALSE
)

stopifnot(
  isTRUE(
    all.equal(
      mw$statistic,
      unname(mr$rs2$X.sq.S.rs2),
      tolerance = 1e-12
    )
  )
)
```

This confirms that the wrapper does not transform the core test
statistic unexpectedly.

## 19. Survey design must trigger design-aware inference

``` r

data(weighted_extension)

des <- form_design(
  weighted_extension,
  weights = "weight",
  strata = "stratum",
  cluster = "psu"
)

at <- assoc_test(
  des,
  "extension_contact",
  "adoption"
)

ae <- assoc_effect(
  assoc_table(des, "extension_contact", "adoption"),
  B = 19,
  seed = 405
)

at$method
#> [1] "rao_scott"
ae$ci_method
#> [1] "survey bootstrap replicate weights"

stopifnot(at$method == "rao_scott")
stopifnot(ae$ci_method == "survey bootstrap replicate weights")
```

The check is partly numerical and partly behavioral: a survey design
must not silently fall back to an ordinary IID chi-squared/bootstrap
path ([Lumley 2010](#ref-lumley2010)).

## 20. Post-stratification calibration invariant

Create a minimal weighted design:

``` r

sd <- data.frame(
  region = factor(c("N","N","S","S","S","N")),
  y = 1:6,
  w = c(1,2,1,2,1,1)
)

sdes <- form_design(
  sd,
  weights = "w"
)

pop <- data.frame(
  region = factor(
    c("N","S"),
    levels = levels(sd$region)
  ),
  Freq = c(60,40)
)
```

Calibrate:

``` r

scal <- form_survey_calibrate(
  sdes,
  pop,
  method = "poststratify"
)

sum(stats::weights(
  scal$survey_design,
  type = "sampling"
))
#> [1] 100

stopifnot(
  abs(
    sum(stats::weights(scal$survey_design, type = "sampling")) - 100
  ) < 1e-8
)
```

The total calibrated weight reproduces the supplied population total.

## 21. Domain wrapper invariant

``` r

sdom <- form_domain(
  scal,
  ~ region == "N"
)

nrow(sdom$data)
#> [1] 3
stopifnot(nrow(sdom$data) == 3)
```

The user-facing data should contain the domain records while the
internal survey object retains parent-design semantics.

## 22. Replicate-design class check

``` r

srep <- form_replicate_design(
  sdes,
  type = "bootstrap",
  replicates = 12
)

class(srep$survey_design)
#> [1] "svyrep.design"
stopifnot(
  inherits(srep$survey_design, "svyrep.design")
)
```

The formal tests also validate that the requested replicate type is
recorded in metadata.

## 23. Raking path validation

The raking adapter should match declared sample and population margins
rather than inventing formula structure.

A small example can be tested in the formal suite with valid named
margins. This validation was added specifically after a release-check
example exposed an incorrectly named demonstration margin during
development.

The important lesson is methodological as well as software-oriented:
**raking margins must identify the variable they constrain.**

## 24. Ordered MCA safeguard

Generate three explicit ordered factors:

``` r

set.seed(408)
lev <- c("low","medium","high")
od <- data.frame(
  a = ordered(sample(lev,90,TRUE), levels = lev),
  b = ordered(sample(lev,90,TRUE), levels = lev),
  c = ordered(sample(lev,90,TRUE), levels = lev)
)
```

Fit and verify category ordering:

``` r

om <- mca_ordered(od, nd = 2)

rownames(om$categories$coord)[1:3]
#> [1] "a:low"    "a:medium" "a:high"

stopifnot(
  identical(
    rownames(om$categories$coord)[1:3],
    paste("a", lev, sep = ":")
  )
)
```

This catches an adapter that might reorder categories alphabetically or
lose the declared order.

## 25. Ordered MCA failure path is also a test

A safe wrapper should reject nominal factors when the user explicitly
requests ordered MCA.

``` r

bad <- data.frame(
  a = factor(c("low","medium","high")),
  b = factor(c("low","medium","high")),
  c = factor(c("low","medium","high"))
)

# This should fail rather than silently run nominal MCA.
mca_ordered(bad, nd = 2)
#> Error:
#> ! Ordered MCA requires at least two active ordered factors.
```

Formal unit tests assert the expected error message. Testing error paths
protects scientific intent just as much as testing successful
calculations.

## 26. Between-class MCA cross-check

``` r

set.seed(409)
bd <- data.frame(
  group = factor(sample(c("N","S","C"), 100, TRUE)),
  a = factor(sample(letters[1:3], 100, TRUE)),
  b = factor(sample(c("x","y"), 100, TRUE)),
  c = factor(sample(c("u","v","w"), 100, TRUE))
)
```

Wrapper versus
[`GDAtools::bcMCA()`](https://nicolas-robette.frama.io/GDAtools/reference/bcMCA.html):

``` r

bw <- mca_between(
  bd,
  c("a","b","c"),
  "group"
)

bref <- GDAtools::bcMCA(
  bd[c("a","b","c")],
  class = bd$group
)

stopifnot(
  isTRUE(
    all.equal(
      bw$between_ratio,
      as.numeric(bref$ratio),
      tolerance = 1e-12
    )
  )
)
```

The between-inertia ratio should match the reference backend exactly
within floating-point tolerance.

## 27. Bootstrap-region parameters

``` r

cr <- ca_stability(
  tab,
  B = 29,
  seed = 410,
  backend = "native"
)

cr$row_regions
#>   point  n    center1     center2     axis1     axis2     angle
#> 1     A 29 -0.2493415  0.22070405 0.8022908 0.3164173 -163.8939
#> 2     B 29 -0.1798063 -0.20372050 0.6723557 0.2804378  155.0296
#> 3     C 29  0.5230346  0.03455624 0.5947623 0.5262234  114.5890

stopifnot(
  nrow(cr$row_regions) == nrow(tab)
)

stopifnot(
  all(cr$row_regions$axis1 >= 0, na.rm = TRUE)
)
```

Region semi-axis lengths cannot be negative. Structural checks like this
catch output-assembly errors even when the underlying bootstrap
coordinates are correct.

## 28. Matrix-style Likert output validation

A matrix-Likert extension should preserve item and block membership.

``` r

set.seed(411)
lev_l <- c("low","moderate","high")
ld <- data.frame(
  s1 = ordered(sample(lev_l, 50, TRUE), levels = lev_l),
  s2 = ordered(sample(lev_l, 50, TRUE), levels = lev_l),
  w1 = ordered(sample(lev_l, 50, TRUE), levels = lev_l),
  w2 = ordered(sample(lev_l, 50, TRUE), levels = lev_l)
)

lk <- form_likert(
  ld,
  list(
    Soil = c("s1","s2"),
    Water = c("w1","w2")
  )
)

lk$block_summary
#>   block n_items respondents_with_any mean_item_score median_item_score IQR
#> 1  Soil       2                   50            2.27               2.5 0.5
#> 2 Water       2                   50            1.97               2.0 1.0
stopifnot(all(c("Soil","Water") %in% lk$block_summary$block))
```

This is an integration test for the new matrix interface, not a
validation of psychometric scale theory.

## 29. Schema-difference validation

``` r

old <- data.frame(
  irrigation = factor(c("drip","rainfed")),
  area = c(2,5)
)

new <- data.frame(
  irrigation = factor(c("drip","sprinkler")),
  area = as.character(c(3,6)),
  digital_record = factor(c("yes","no"))
)

sdiff <- form_schema_diff(old, new)
sdiff
#> Questionnaire schema difference
#> Added variables: digital_record 
#> Removed variables: none 
#> Type changes: 1 | Level changes: 6 | Metadata changes: 0
```

The object should identify:

- an added variable;
- a type change for `area`;
- category-level differences for `irrigation`.

This protects repeated-wave analyses from silent schema drift.

## 30. Report-generation test

A reporting test asks whether the validated analysis objects can travel
through the publication interface.

``` r

data(farmer_adoption)

f <- tempfile(fileext = ".md")

form_report(
  farmer_adoption,
  f,
  format = "md",
  outcome = "adoption",
  mca_method = "indicator",
  effect_B = 0,
  plots = FALSE
)

stopifnot(file.exists(f))
```

This does not validate the statistical estimator from scratch. It
detects stale object names, formatting assumptions, missing print
methods, and report integration regressions.

## 31. Shiny-object construction test

``` r

app <- run_form_app(
  farmer_adoption,
  launch = FALSE
)

stopifnot(
  inherits(app, "shiny.appobj")
)
```

The application can be validated for construction without opening a
browser or requiring interactive user input.

## 32. Online connectors are validated differently

Live connectors to KoboToolbox, LimeSurvey, REDCap, ODK, Qualtrics, and
Google Sheets depend on:

- third-party services;
- credentials;
- network availability;
- user permissions;
- potentially sensitive data.

Package checks therefore validate:

- backend availability detection;
- function argument routing;
- object conversion logic;
- failure messages when dependencies are absent.

They should not make live authenticated network calls in a deterministic
CRAN-style check.

## 33. Reference metadata validation is a separate audit

Statistical reproducibility also depends on correct scientific
references. The expanded vignette set uses a shared file:

``` text
vignettes/references.bib
```

Each bibliographic record used in these tutorials was checked against
two metadata sources whenever possible. Priority was given to:

1.  DOI landing page / journal / publisher;
2.  independent citation export, CRAN metadata, Google Books, PubMed, or
    another bibliographic registry.

The audit is recorded in:

``` text
REFERENCE_METADATA_AUDIT.md
```

This process detected, for example, an incorrect preliminary page range
for the PCAmixdata paper before release. The verified record is volume
15, issue 3, pages 606–645, DOI `10.1285/i20705948v15n3p606` ([Chavent
et al. 2022](#ref-chavent2022)).

## 34. Why software package citations and methodological references are both needed

If an analysis uses Rao-Scott inference through `survey`, the methods
section can cite Rao and Scott for the test and Lumley/`survey` for the
implementation ([Rao and Scott 1981](#ref-raoScott1981); [Lumley
2004](#ref-lumley2004), [2026](#ref-survey2026)).

Similarly, using `MCAvariants` should not replace the broader
methodological reference for correspondence-analysis variants when the
manuscript discusses method theory ([Beh and Lombardo
2014](#ref-behLombardo2014); [Lombardo and Beh
2023](#ref-mcavariants2023)).

This distinction prevents a software manual from being used as the only
authority for a mature statistical method.

## 35. Automated regression tests

The package uses `testthat` to execute function-level and integration
expectations. A local developer can run:

``` r

testthat::test_local()
```

The local release runner also records skipped test blocks.

A successful test suite is necessary but insufficient: examples and
vignettes can still contain stale code that the tests never execute.

## 36. Render every vignette against an installed package

A stronger documentation validation installs the package into an
isolated library, then renders each vignette against that installed copy
rather than relying on a development loader.

Conceptually:

``` r

# Install package to a temporary library first.
# Then render every vignettes/v*.Rmd using that library.

files <- list.files(
  "vignettes",
  pattern = "^v.*\\.Rmd$",
  full.names = TRUE
)

for (f in files) {
  rmarkdown::render(
    f,
    output_format = "rmarkdown::html_vignette",
    quiet = TRUE
  )
}
```

This detects undeclared reliance on development objects that were not
actually installed.

## 37. Why 15/15 render success is stronger than syntax inspection

A vignette can look correct but fail because:

- an object component was renamed;
- an optional package guard is missing;
- a function signature changed;
- a dataset level differs from the hard-coded example;
- a bibliography key is missing;
- an external backend returns a changed class;
- a plot method is not registered.

Rendering executes the pedagogical code paths exactly as readers will
encounter them.

## 38. Audit export coverage and manual examples

Version 0.2.0 exposes 55 functions. A release audit should verify both:

1.  each export has at least three realistic manual example calls;
2.  each export appears in at least one pedagogical vignette.

This can be checked programmatically by reading `NAMESPACE`, `.Rd`
examples, and vignette source.

Coverage alone does not guarantee educational quality; that is why the
present vignette rewrite additionally audits length, learning
objectives, interpretation, examples, limitations, and integrated
workflows.

## 39. Build the source tarball

From the parent directory:

``` r

system2(
  file.path(R.home("bin"), "R"),
  c("CMD", "build", "agriFormFlow")
)
```

The built tarball is the artifact that should be checked. Checking only
the development folder can miss packaging omissions.

## 40. Check the immutable tarball

``` r

system2(
  file.path(R.home("bin"), "R"),
  c(
    "CMD", "check", "--as-cran",
    "agriFormFlow_0.2.0.tar.gz"
  )
)
```

The same tarball can be hashed so that the checked artifact is
identifiable:

``` r

tools::md5sum("agriFormFlow_0.2.0.tar.gz")
```

For stronger integrity records, a SHA-256 checksum can be created with
an external system tool.

## 41. What `R CMD check` adds beyond unit tests

`R CMD check` evaluates, among other things:

- DESCRIPTION and dependencies;
- namespace consistency;
- installation;
- documentation;
- examples;
- tests;
- vignette sources and rebuilding;
- code/documentation mismatches;
- portability and package structure;
- manual generation when the toolchain is available.

This makes it a release gate rather than merely another test function.

## 42. Optional backends require guarded examples

A vignette should not fail simply because an optional package is
unavailable. Executed chunks use guards such as:

``` r

if (requireNamespace("survey", quietly = TRUE)) {
  # design-aware example
}
```

or chunk-level `eval=` expressions.

Online connectors are normally `eval=FALSE` because package checks
should not require credentials or network service availability.

## 43. Failure paths are part of the public API

A scientific wrapper should produce informative errors when:

- required variable types are wrong;
- ordered MCA receives unordered factors;
- a survey calibration margin is malformed;
- an optional backend is unavailable;
- passive categories are not found;
- an unsupported report format is requested.

Tests should assert these errors deliberately. Silent coercion is often
more dangerous than a hard failure in scientific software.

## 44. Numerical tolerances should reflect floating-point computation

Backend comparisons use tolerances such as `1e-10` or `1e-12` when the
underlying algorithms are expected to match very closely. Coordinates
produced by numerically different but mathematically equivalent
decompositions may require slightly looser tolerances.

A tolerance should be chosen from numerical expectations, not widened
until a failing test passes.

## 45. Seeds freeze stochastic validation scenarios

Random simulated data are useful when a test needs a richer structure
than a tiny fixed table. Every such test should set a seed.

A frozen seed provides:

- reproducibility across repeated local runs;
- a stable failure case for debugging;
- controlled regression comparisons after code changes.

Seeds do not make simulated examples empirical evidence.

## 46. Validation of the bibliography itself

The bibliography audit should be repeated if:

- a package citation version changes;
- a new reference is added;
- a DOI is introduced where none was previously verified;
- a journal submission requires exact page/e-location metadata;
- citation-manager export modifies author accents or titles.

The release record should preserve both `references.bib` and
`validation/BIBLIOGRAPHY_AUDIT_11A.csv`.

## 47. A complete local validation sequence

``` r

# From the package source root in a fresh session.
# Install optional validation dependencies explicitly, if desired.
# system2("Rscript", c("tools/install_dependencies_11C.R", "--all"))
# Run the integrated candidate check; exit 2 requires human review.
system2("Rscript", "tools/validate_release_11C.R")
```

The package also contains a detailed local-validation document for
command-line workflows and offline environments.

## 48. What counts as release evidence

A release record should preserve:

- test log;
- vignette-render log;
- `R CMD build` log;
- final `00check.log`;
- manual-example/export audit;
- reference-metadata audit;
- SHA-256 of final tarball/ZIP;
- package version and R version;
- date of validation.

This converts “it worked on my machine” into a traceable release
statement.

## 49. Interpretation of ERROR, WARNING, and NOTE

`R CMD check` messages should be read individually.

- **ERROR:** release-blocking failure.
- **WARNING:** usually requires correction or a strong documented
  reason.
- **NOTE:** may be benign, environment-specific, or submission-related,
  but should still be understood.

Do not report “check passed” while hiding unexplained warnings or notes.

## 50. Scientific validity remains outside software validation

Even a perfect package check cannot determine whether:

- survey weights represent a real target population;
- questionnaire items validly measure a construct;
- passive categories are scientifically appropriate;
- a causal interpretation is justified;
- a cluster typology is useful outside the sample;
- missingness assumptions are defensible.

Those are research-design decisions.

## 51. Validation checklist for contributors

Before modifying a statistical function:

identify whether calculation is direct or delegated;

identify an algebraic identity or independent backend if available;

add at least one successful-path test;

add a failure-path test when scientific misuse is possible;

freeze stochastic examples with a seed;

update manual examples;

update the relevant vignette;

verify
[`interpret()`](https://wep69.github.io/agriFormFlow/reference/interpret.md)
and report integration if the class changes;

render all vignettes against an installed package;

run full package tests;

build a new tarball;

run `R CMD check` on that tarball;

update validation records and checksums.

## 52. Function-to-reference cross-check guide

| agriFormFlow component | Independent reference/backend |
|----|----|
| native CA | `ca` / CA identities ([Greenacre 2017](#ref-greenacre2017); [Nenadić and Greenacre 2007](#ref-nenadic2007)) |
| indicator/adjusted MCA | [`ca::mjca()`](https://rdrr.io/pkg/ca/man/mjca.html) ([Nenadić and Greenacre 2007](#ref-nenadic2007)) |
| specific MCA | [`GDAtools::speMCA()`](https://nicolas-robette.frama.io/GDAtools/reference/speMCA.html) ([Robette 2026](#ref-gdatools2025)) |
| between-class MCA | [`GDAtools::bcMCA()`](https://nicolas-robette.frama.io/GDAtools/reference/bcMCA.html) ([Robette 2026](#ref-gdatools2025)) |
| ordered MCA | `MCAvariants` ([Lombardo and Beh 2023](#ref-mcavariants2023)) |
| ordinal effects | `DescTools` + categorical-data theory ([Agresti 2018](#ref-agresti2018)) |
| multiple-response inference | `MRCV` ([Koziol and Bilder 2014](#ref-koziolBilder2014)) |
| survey design/calibration | `survey` ([Lumley 2004](#ref-lumley2004), [2026](#ref-survey2026)) |
| Rao-Scott categorical inference | Rao & Scott ([Rao and Scott 1981](#ref-raoScott1981), [1984](#ref-raoScott1984)) |
| MCA imputation | `missMDA` ([Josse and Husson 2016](#ref-josse2016)) |
| mixed-data FAMD | `FactoMineR` ([Lê et al. 2008](#ref-le2008)) |
| PCAmix | `PCAmixdata` ([Chavent et al. 2022](#ref-chavent2022)) |

## 53. Validation should target invariants, not screenshots

Graphical outputs are important for users, but numerical validation
should focus on quantities that remain meaningful across rendering
environments. A CA axis can reverse sign without changing the solution.
A ggplot theme can alter label placement without changing coordinates. A
Word renderer can change line wrapping without changing the statistical
table.

For that reason, the regression suite prioritizes invariants such as
eigenvalues, inertia identities, p-values, effect estimates, dimensions,
class inheritance, reproducibility under fixed seeds, and explicit
failure paths. Visual inspection is complementary: it checks that the
correct object is communicated clearly, not that every pixel is
identical across systems.

## 54. Validation layers for an orchestration package

`agriFormFlow` delegates many calculations to established packages. That
creates several distinct validation responsibilities:

**Native mathematics.** Calculations implemented directly in
`agriFormFlow` should satisfy mathematical identities and independent
reference calculations.

**Backend adapters.** Wrappers should reproduce the documented result of
the backend they expose, within numerical tolerance and allowing
harmless representation differences such as axis sign.

**Safety rules.** Unsupported configurations should fail explicitly
rather than silently changing method.

**Integration.** Objects produced by one function should remain
compatible with downstream interpretation, plotting, reporting, and
Shiny interfaces.

**Documentation.** Examples and vignettes must execute against the
installed package, not only against objects available in a development
session.

**Release artifact.** The built tarball, not just the source directory,
must pass `R CMD check`.

A strong release requires evidence from all six layers.

## 55. Independent-reference philosophy

A validation is strongest when the reference result is obtained through
a meaningfully independent path. Checking
[`assoc_effect()`](https://wep69.github.io/agriFormFlow/reference/assoc_effect.md)
against itself with a different print method is not independent.
Checking a native CA decomposition against the established `ca` backend
is stronger. Checking exact McNemar against a direct conditional
binomial calculation is stronger than calling the same helper twice.

Independence does not require a different programming language for every
test. It requires avoiding circular verification where implementation
and reference share the same untested transformation.

## 56. Metadata validation belongs to reproducibility

References are part of scientific software documentation. A wrong DOI or
page range does not change a p-value, but it weakens traceability and
can propagate bibliographic errors into manuscripts. The package
therefore treats reference metadata as a separate validation target.

The current documentation workflow uses two-source verification whenever
feasible: publisher/DOI metadata plus an independent bibliographic or
official software-citation source. Discrepancies are resolved before a
reference is frozen in `references.bib`.

One practical example occurred during this revision: the `PCAmixdata`
article was initially recorded with an incorrect ending page.
Cross-checking the journal record and an independent bibliographic
source established the correct range as 606–645, after which the shared
bibliography was corrected. This is exactly the type of error that a
second metadata source is designed to catch.

## 57. Testing stochastic procedures

Bootstrap and permutation functions require a different validation
mindset from deterministic algebra. A fixed seed should reproduce the
same result under the same software stack, but the purpose of the seed
is not to imply that one random realization is uniquely correct.

Regression tests should verify properties such as:

- identical results when the same seed is reused;
- expected object dimensions and labels;
- intervals with ordered endpoints;
- nonnegative variance or axis-length quantities where required;
- sensible behavior as `B` increases;
- explicit recording of the seed and resampling method.

For publication examples, a larger replication count may be required
than for fast package checks. The documentation should distinguish
teaching-scale `B` from analysis-scale `B`.

## 58. Testing failure paths deliberately

A public API is defined partly by what it refuses to do. The ordered-MCA
wrapper is a good example: unsupported active-variable structures are
rejected instead of being silently treated as nominal MCA. Similar
safeguards apply when calibration margins are malformed or when method
requirements are not met.

Failure-path tests should verify both that an error occurs and that the
message directs the analyst toward the real problem. A vague backend
stack trace may be technically accurate but pedagogically poor. A
package aimed at applied researchers should fail informatively.

## 59. Cross-platform validation priorities

Local Windows validation is essential for the user’s primary
environment, but CRAN-style robustness also requires avoiding
assumptions about path separators, writable working directories,
interactive devices, locale-specific decimal conventions, or
preinstalled optional packages.

The vignette strategy therefore uses temporary files,
[`requireNamespace()`](https://rdrr.io/r/base/ns-load.html) guards, and
non-evaluated chunks for authenticated online services. These practices
reduce platform-specific failures without pretending that live
third-party APIs can be completely validated in an offline package
check.

## 60. Why an installed-package vignette render is necessary

Rendering directly from the development directory can accidentally
succeed because unexported objects, recently edited files, or a loaded
development namespace are available. Installing the package to an
isolated library and rendering every vignette against that installation
is stronger evidence.

A 15/15 render therefore checks several things at once:

- the vignette can load the installed package;
- exported functions are actually available;
- suggested-package guards work;
- example data are installed correctly;
- bibliography paths resolve;
- generated figures/tables do not depend on development-only state.

This is why the final validation sequence repeats rendering after the
documentation rewrite rather than relying on the earlier 15/15 result.

## 61. Build-versus-check distinction

`R CMD build` creates the source artifact and may execute
vignette-building steps. `R CMD check` then tests the artifact as a
package consumer would receive it. A clean development folder can still
produce a problematic tarball if `.Rbuildignore`, generated
documentation, vignette resources, or package metadata are wrong.

The release claim should therefore identify the exact immutable tarball
that was checked. If any source file changes after that check, the
tarball must be rebuilt and rechecked before the same validation status
can be claimed.

## 62. Release evidence table

A useful release summary records:

| Evidence | Required status |
|----|----|
| exported-function example audit | every export has required examples |
| vignette API coverage | every export appears in pedagogical documentation |
| reference-key audit | no unresolved citation keys |
| metadata audit | primary references double-checked |
| unit/integration tests | all expectations pass |
| isolated vignette render | 15/15 |
| `R CMD build` | succeeds |
| `R CMD check --as-cran` | no ERROR/WARNING; NOTES explained |
| source checksum | recorded after final build |
| final ZIP checksum | recorded after packaging |

This table makes release status auditable without asking readers to
infer it from a collection of console logs.

## 63. Validation exercise: detect a silent scientific regression

Imagine a future refactor changes
[`assoc_table()`](https://wep69.github.io/agriFormFlow/reference/assoc_table.md)
so ordered factors are converted to plain factors before metadata are
stored. Ordinary counts remain correct and many tests still pass.
However, `assoc_effect(include_ordinal="auto")` may stop appending
ordinal measures.

A good regression suite catches this because it tests not only the
contingency counts but also the stored semantic metadata and downstream
behavior. This illustrates a general principle: **scientific software
must test meaning-preserving metadata, not only numeric arrays**.

## 64. Validation exercise: report regeneration

Suppose
[`form_report()`](https://wep69.github.io/agriFormFlow/reference/form_report.md)
succeeds but silently omits an advanced
[`mca_dimdesc()`](https://wep69.github.io/agriFormFlow/reference/mca_dimdesc.md)
object supplied through `extras`. A unit test of
[`mca_dimdesc()`](https://wep69.github.io/agriFormFlow/reference/mca_dimdesc.md)
alone will not detect the integration regression. The validation suite
should therefore generate a report containing advanced extras and
inspect the resulting file for the expected section or object summary.

Integration tests are especially important in an orchestration package
because its main value lies in connecting several correct methods into
one reproducible workflow.

## 65. What the final check still cannot prove

Even a perfect package check cannot establish that a researcher’s
questionnaire measures the intended construct, that the sampling frame
represents the target population, that a causal interpretation is
justified, or that collapsing two categories is scientifically
defensible.

Software validation answers: “Does the implementation behave as
specified?” Scientific validation asks: “Is the specified analysis
appropriate for this research design and question?” The package
documentation is intentionally written to keep those two layers visible.

## 66. Documentation regression testing

The documentation itself can regress even when the R code does not. A
renamed argument may leave an old vignette call behind; a new export may
be absent from all tutorials; a reference key may be deleted from the
bibliography while still cited in prose. Automated documentation audits
should therefore accompany numerical tests.

The current release audit checks export coverage, example counts,
citation-key resolution, vignette rendering, and basic pedagogical
structure. These tests do not measure prose quality perfectly, but they
catch objective failures that are easy to overlook during a large
documentation revision.

## 67. Reproducible checksum discipline

Once the final tarball is built and checked, calculate its SHA-256
checksum and do not modify the artifact. If a source correction is
needed, rebuild the tarball, rerun the check, and record a new checksum.
The same principle applies to the delivery ZIP.

Checksums do not prove scientific correctness. They prove artifact
identity: collaborators can verify that the file they received is
exactly the file that passed the recorded validation sequence.

## 68. Validation log design

A useful validation directory separates machine-readable and
human-readable evidence. Machine-readable files include CSV summaries of
vignette renders and export/example audits. Human-readable files explain
the environment, commands, outcomes, and any remaining NOTE. Console
logs preserve the underlying evidence.

This separation makes it possible to inspect release status quickly
while retaining full technical detail for troubleshooting.

## 69. Handling a NOTE responsibly

A NOTE should be explained, not ignored. Some NOTES indicate a real
release problem; others describe repository availability, submission
metadata, or platform conditions. The validation report should quote or
summarize the NOTE, identify its cause, and state why it does or does
not affect package correctness.

The standard for this project remains strict: no ERROR and no WARNING
for the final checked tarball. Any remaining NOTE must have a documented
explanation rather than being silently omitted from the release summary.

## 70. Validation as an educational example

The validation vignette is intentionally longer than a typical package
vignette because it serves two purposes. It documents the package’s
evidence and teaches researchers how to think about software validation:
independent references, invariants, failure paths, stochastic
reproducibility, installation-isolated rendering, immutable artifacts,
and transparent release notes.

The same mindset applies to scientific analysis more generally. A result
is more credible when an independent path could reveal that it is wrong.

## 71. Final release rehearsal

Before declaring a release complete, rehearse the workflow from the
perspective of a new user: install the built tarball into a clean
library, load the package, run representative examples, render every
vignette, generate a report, and inspect the validation summary. This
end-to-end rehearsal often reveals packaging or documentation
assumptions that unit tests cannot see.

If the rehearsal finds a defect, fix the source and restart the release
sequence from the build step. Do not patch the already checked archive.
The checksum, check log, and validation report should always describe
the exact artifact distributed to users.

This discipline turns release validation into a reproducible scientific
procedure rather than a final administrative step.

## 72. Validation handoff

A release should be understandable by someone who did not perform the
check. The validation folder therefore needs enough evidence to
reconstruct what was tested, with which R version, against which
artifact, and with what outcome. Commands, logs, machine-readable
summaries, checksums, and explanations of any NOTE should agree with one
another. If two records disagree, the release state is ambiguous and
must be resolved before distribution. Validation is complete only when
both the software behavior and the identity of the checked artifact are
unambiguous.

Release evidence should remain transparent, reproducible, independently
inspectable, and tied to one immutable artifact.

## 73. Final perspective

Validation should make the software easier to trust and easier to
challenge. A good package does not merely return plausible numbers; it
exposes enough structure that those numbers can be independently
checked.

For `agriFormFlow`, the validation grammar is:

**mathematical identity -\> independent backend -\> behavioral
safeguards -\> reproducible stochastic checks -\> interface integration
-\> vignette execution -\> full regression tests -\> source build -\>
immutable-tarball check -\> reference-metadata audit.**

Each layer catches a different class of error. Together they provide
evidence that the software behaves as specified while leaving the
scientific decisions, questionnaire validity, sampling, interpretation,
and causal claims, where they belong: with the researcher and study
design.

## Small-sample design and prospective simulation

No sample-size threshold is sufficient for all CA, MCA, factor, IRT,
latent class or regression analyses. Inspect the complete analysis
block, category frequencies, group sizes, rank and precision. An
unequal-weighting ESS is not an estimate of the full survey design
effect. Use
[`form_sample_adequacy()`](https://wep69.github.io/agriFormFlow/reference/form_sample_adequacy.md)
before fitting; it never deletes cases or certifies suitability.

``` r

d <- data.frame(adoption = factor(c("yes", "no", "yes", "no")),
                region = factor(c("A", "A", "B", "B")),
                w = c(1, 1, 2, 3))
form_sample_adequacy(d, c("adoption", "region"), method = "regression",
                     weights = "w", group = "region")
#> $summary
#>   n n_complete n_incomplete p free_parameters complete_per_parameter kish_ess
#> 1 4          4            0 2              NA                     NA 3.266667
#>   n_sparse_categories n_absent_categories n_group_unavailable design_present
#> 1                   4                   0                   0          FALSE
#> 
#> $variables
#>   variable n_observed n_protected n_other_unavailable
#> 1 adoption          4           0                   0
#> 2   region          4           0                   0
#> 
#> $categories
#>   variable category n n_complete rare
#> 1 adoption       no 2          2 TRUE
#> 2 adoption      yes 2          2 TRUE
#> 3   region        A 2          2 TRUE
#> 4   region        B 2          2 TRUE
#> 
#> $pairs
#>   variable1 variable2 n_complete
#> 1  adoption  adoption          4
#> 2  adoption    region          4
#> 3    region    region          4
#> 
#> $groups
#>   group n n_complete
#> 1     A 2          2
#> 2     B 2          2
#> 
#> $weights
#>   n n_positive n_zero kish_ess  fraction unequal_weighting_effect
#> 1 4          4      0 3.266667 0.8166667                  1.22449
#>   max_weight_share
#> 1        0.4285714
#> 
#> $metadata
#> $metadata$method
#> [1] "regression"
#> 
#> $metadata$sparse_n
#> [1] 5
#> 
#> $metadata$group
#> [1] "region"
#> 
#> $metadata$design_present
#> [1] FALSE
#> 
#> $metadata$scope
#> [1] "descriptive; complete block, no adequacy cutoff"
#> 
#> 
#> attr(,"class")
#> [1] "agri_sample_adequacy"
form_small_exact(matrix(c(1, 9, 11, 3), 2))
#> $summary
#>    n     p_value expected_min expected_lt5  B exceedances mcse mc_lower
#> 1 24 0.002759456            5            0 NA          NA   NA       NA
#>   mc_upper odds_ratio        lower    upper
#> 1       NA 0.03723312 0.0006438284 0.425884
#> 
#> $observed
#>      [,1] [,2]
#> [1,]    1   11
#> [2,]    9    3
#> 
#> $expected
#>      [,1] [,2]
#> [1,]    5    7
#> [2,]    5    7
#> 
#> $test
#> 
#>  Fisher's Exact Test for Count Data
#> 
#> data:  a
#> p-value = 0.002759
#> alternative hypothesis: true odds ratio is not equal to 1
#> 95 percent confidence interval:
#>  0.0006438284 0.4258840381
#> sample estimates:
#> odds ratio 
#> 0.03723312 
#> 
#> 
#> $metadata
#> $metadata$method
#> [1] "exact"
#> 
#> $metadata$seed
#> [1] 123
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$workspace
#> [1] 200000
#> 
#> $metadata$scope
#> [1] "fixed-margin independent integer counts"
#> 
#> 
#> attr(,"class")
#> [1] "agri_small_exact"
```

Prospective simulations require a declared data-generating mechanism and
known estimand, not observed post-hoc power. Under a null, the rejection
rate estimates type I error; under an alternative it estimates power
conditional on successful tests. Vary sample size, imbalance,
missingness and model assumptions in separate scenarios. The simulation
log retains errors and warnings. A result with few successful fits is
not evidence of good performance. Monte Carlo standard errors are
distinct from confidence intervals for the target parameter.

``` r

generate <- function(n) rnorm(n, mean = 0.4, sd = 1)
analyse <- list(t = function(y) {
  f <- t.test(y)
  list(estimate = mean(y), lower = f$conf.int[1],
       upper = f$conf.int[2], p_value = f$p.value)
})
sim <- form_power_simulation(c(20, 40, 80), generate, analyse,
                             truth = 0.4, B = 2000, seed = 123)
form_table(sim, language = "pt-BR")
#> $raw
#> $raw$simulation_performance
#>    n method    B n_success success_rate success_mcse success_lower
#> 1 20      t 2000      2000            1            0     0.9981573
#> 2 40      t 2000      2000            1            0     0.9981573
#> 3 80      t 2000      2000            1            0     0.9981573
#>   success_upper low_success          bias   bias_mcse empirical_sd      rmse
#> 1             1       FALSE  8.827855e-04 0.005018826    0.2244487 0.2243944
#> 2             1       FALSE -8.028582e-05 0.003494241    0.1562672 0.1562281
#> 3             1       FALSE -2.617654e-03 0.002527800    0.1130467 0.1130487
#>   n_test rejection_rate rejection_mcse rejection_lower rejection_upper
#> 1   2000         0.3965    0.010938184       0.3749765       0.4183274
#> 2   2000         0.6975    0.010271167       0.6768399       0.7175795
#> 3   2000         0.9310    0.005667407       0.9189971       0.9417196
#>   success_and_reject n_interval coverage coverage_mcse coverage_lower
#> 1             0.3965       2000   0.9415   0.005247750      0.9303006
#> 2             0.6975       2000   0.9515   0.004803527      0.9411523
#> 3             0.9310       2000   0.9495   0.004896415      0.9389741
#>   coverage_upper mean_width n_recovery mean_recovery recovery_mcse
#> 1      0.9513819  0.9247949          0            NA            NA
#> 2      0.9604966  0.6351390          0            NA            NA
#> 3      0.9586816  0.4424365          0            NA            NA
#> 
#> 
#> $display
#> $display$simulation_performance
#>    n method    B n_success success_rate success_mcse success_lower
#> 1 20      t 2000      2000        1,000        0,000         0,998
#> 2 40      t 2000      2000        1,000        0,000         0,998
#> 3 80      t 2000      2000        1,000        0,000         0,998
#>   success_upper low_success       bias bias_mcse empirical_sd  rmse   n_test
#> 1         1,000       FALSE  8,828e-04     0,005        0,224 0,224 2000,000
#> 2         1,000       FALSE -8,029e-05     0,003        0,156 0,156 2000,000
#> 3         1,000       FALSE     -0,003     0,003        0,113 0,113 2000,000
#>   rejection_rate rejection_mcse rejection_lower rejection_upper
#> 1          0,397          0,011           0,375           0,418
#> 2          0,698          0,010           0,677           0,718
#> 3          0,931          0,006           0,919           0,942
#>   success_and_reject n_interval coverage coverage_mcse coverage_lower
#> 1              0,397   2000,000    0,942         0,005          0,930
#> 2              0,698   2000,000    0,952         0,005          0,941
#> 3              0,931   2000,000    0,950         0,005          0,939
#>   coverage_upper mean_width n_recovery mean_recovery recovery_mcse
#> 1          0,951      0,925          0            NA            NA
#> 2          0,960      0,635          0            NA            NA
#> 3          0,959      0,442          0            NA            NA
#> 
#> 
#> $captions
#>                simulation_performance 
#> "Desempenho por cenário de simulação" 
#> 
#> $notes
#>  [1] "Desempenho condicional usa ajustes bem-sucedidos; examine falhas e denominadores. Taxa de rejeição é poder apenas sob alternativa."
#>  [2] "Identificadores técnicos preservados; NA indica indisponibilidade. O arredondamento de exibição não altera o resultado bruto."     
#>  [3] "source_class = agri_power_simulation"                                                                                              
#>  [4] "sample.truth = 0.4"                                                                                                                
#>  [5] "sample.B = 2000"                                                                                                                   
#>  [6] "sample.alpha = 0.05"                                                                                                               
#>  [7] "sample.seed = 123"                                                                                                                 
#>  [8] "sample.accept_warnings = FALSE"                                                                                                    
#>  [9] "sample.min_success = 0.8"                                                                                                          
#> [10] "sample.scope = prospective scenario; conditional performance"                                                                      
#> [11] "presentation.language = pt-BR"                                                                                                     
#> [12] "presentation.digits = 3"                                                                                                           
#> [13] "presentation.decimal_mark = ,"                                                                                                     
#> [14] "presentation.include_individuals = FALSE"                                                                                          
#> 
#> $metadata
#> $metadata$source_class
#> [1] "agri_power_simulation"
#> 
#> $metadata$sample
#> $metadata$sample$truth
#> [1] 0.4
#> 
#> $metadata$sample$B
#> [1] 2000
#> 
#> $metadata$sample$alpha
#> [1] 0.05
#> 
#> $metadata$sample$seed
#> [1] 123
#> 
#> $metadata$sample$accept_warnings
#> [1] FALSE
#> 
#> $metadata$sample$min_success
#> [1] 0.8
#> 
#> $metadata$sample$scope
#> [1] "prospective scenario; conditional performance"
#> 
#> 
#> $metadata$presentation
#> $metadata$presentation$language
#> [1] "pt-BR"
#> 
#> $metadata$presentation$digits
#> [1] 3
#> 
#> $metadata$presentation$decimal_mark
#> [1] ","
#> 
#> $metadata$presentation$include_individuals
#> [1] FALSE
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_tables"
form_plot_sample(sim, "rejection_rate")
```

![](v14-validation_files/figure-html/small-sample-simulation-1.png)

For factor or class recovery, a callback may return a bounded,
prespecified recovery score in \[0,1\] (e.g., proportion of correctly
recovered dimensions or a suitably defined agreement metric). It must
account for label or axis ambiguity and use a common estimand across
competing methods. The API does not itself calibrate a psychometric
model or select a sample size. See Morris et al.
([2019](#ref-morris2019)).

### Aplicação em português

Declare o cenário, o estimando e a precisão pretendida antes de simular.
Compare cobertura, viés, taxa de sucesso e recuperação, não somente
rejeição. O tamanho efetivo de Kish descreve a desigualdade dos pesos;
efeitos de conglomerados, estratos e seleção exigem avaliação
específica. A função de adequação não aprova ou rejeita a amostra
automaticamente. Não descarte categorias raras sem justificativa
substantiva.

Agresti, Alan. 2018. *An Introduction to Categorical Data Analysis*. 3rd
ed. Wiley Series in Probability and Statistics. John Wiley & Sons.

Beh, Eric J., and Rosaria Lombardo, eds. 2014. *Correspondence Analysis:
Theory, Practice and New Strategies*. John Wiley & Sons.
<https://doi.org/10.1002/9781118762875>.

Bilder, Christopher R., and Thomas M. Loughin. 2004. “Testing for
Marginal Independence Between Two Categorical Variables with Multiple
Responses.” *Biometrics* 60 (1): 241–48.
<https://doi.org/10.1111/j.0006-341X.2004.00147.x>.

Chavent, Marie, Vanessa Kuentz-Simonet, Amaury Labenne, and Jérôme
Saracco. 2022. “Multivariate Analysis of Mixed Data. The r Package
PCAmixdata.” *Electronic Journal of Applied Statistical Analysis* 15
(3): 606–45. <https://doi.org/10.1285/i20705948v15n3p606>.

Greenacre, Michael. 2017. *Correspondence Analysis in Practice*. 3rd ed.
Chapman & Hall/CRC Interdisciplinary Statistics. CRC Press.

Josse, Julie, and François Husson. 2016. “missMDA: A Package for
Handling Missing Values in Multivariate Data Analysis.” *Journal of
Statistical Software* 70 (1): 1–31.
<https://doi.org/10.18637/jss.v070.i01>.

Koziol, Natalie A., and Christopher R. Bilder. 2014. “MRCV: A Package
for Analyzing Categorical Variables with Multiple Response Options.”
*The R Journal* 6 (1): 144–50. <https://doi.org/10.32614/RJ-2014-014>.

Le Roux, Brigitte, and Henry Rouanet. 2005. *Geometric Data Analysis:
From Correspondence Analysis to Structured Data Analysis*. Springer.
<https://doi.org/10.1007/1-4020-2236-0>.

Lê, Sébastien, Julie Josse, and François Husson. 2008. “FactoMineR: An r
Package for Multivariate Analysis.” *Journal of Statistical Software* 25
(1): 1–18. <https://doi.org/10.18637/jss.v025.i01>.

Lombardo, Rosaria, and Eric J. Beh. 2023. *MCAvariants: Multiple
Correspondence Analysis Variants*.
<https://doi.org/10.32614/CRAN.package.MCAvariants>.

Lumley, Thomas. 2004. “Analysis of Complex Survey Samples.” *Journal of
Statistical Software* 9 (8): 1–19.
<https://doi.org/10.18637/jss.v009.i08>.

Lumley, Thomas. 2010. *Complex Surveys: A Guide to Analysis Using r*.
John Wiley & Sons. <https://doi.org/10.1002/9780470580066>.

Lumley, Thomas. 2026. *Survey: Analysis of Complex Survey Samples*.
<https://doi.org/10.32614/CRAN.package.survey>.

Morris, Tim P., Ian R. White, and Michael J. Crowther. 2019. “Using
Simulation Studies to Evaluate Statistical Methods.” *Statistics in
Medicine*, ahead of print. <https://doi.org/10.1002/sim.8086>.

Nenadić, Oleg, and Michael Greenacre. 2007. “Correspondence Analysis in
r, with Two- and Three-Dimensional Graphics: The Ca Package.” *Journal
of Statistical Software* 20 (3): 1–13.
<https://doi.org/10.18637/jss.v020.i03>.

Rao, J. N. K., and A. J. Scott. 1981. “The Analysis of Categorical Data
from Complex Sample Surveys: Chi-Squared Tests for Goodness of Fit and
Independence in Two-Way Tables.” *Journal of the American Statistical
Association* 76 (374): 221–30.
<https://doi.org/10.1080/01621459.1981.10477633>.

Rao, J. N. K., and A. J. Scott. 1984. “On Chi-Squared Tests for Multiway
Contingency Tables with Cell Proportions Estimated from Survey Data.”
*The Annals of Statistics* 12 (1): 46–60.
<https://doi.org/10.1214/aos/1176346391>.

Robette, Nicolas. 2026. *GDAtools: Geometric Data Analysis*.
<https://doi.org/10.32614/CRAN.package.GDAtools>.
