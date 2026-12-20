# Multiple Correspondence Analysis for Agricultural Questionnaires, From Indicator Coding to Stable Axis Interpretation

## 1. Why MCA is useful for agricultural forms

Agricultural questionnaires frequently contain several categorical
variables that describe different parts of the same production system:
region, farm-size class, extension access, irrigation, soil testing,
credit, market channel, adoption, and management practices. Pairwise
contingency tables can study these relationships one at a time, but they
cannot easily summarize the joint categorical structure of all
respondents.

Multiple correspondence analysis (MCA) creates a low-dimensional
geometric representation of a set of categorical variables. It can be
understood as correspondence analysis applied to indicator-coded
categorical information, with important qualifications about inertia and
coding ([Le Roux and Rouanet 2010](#ref-lerouxRouanet2010); [Nenadić and
Greenacre 2007](#ref-nenadic2007)). `FactoMineR` and other
geometric-data-analysis systems provide complementary implementations
([Lê et al. 2008](#ref-le2008)).

The goal of MCA is not to find “the significant variables” or to
maximize a predictive score. It is exploratory: identify major contrasts
among response profiles, determine which categories define those
contrasts, evaluate how well points are represented, and assess whether
the geometry is stable enough to support a substantive interpretation.

## 2. Learning objectives

After this vignette, the reader should be able to:

1.  explain how complete disjunctive coding underlies indicator MCA;
2.  distinguish indicator MCA from adjusted MCA;
3.  interpret eigenvalues and inertia without copying PCA language
    mechanically;
4.  separate category contribution from cos2 representation quality;
5.  use
    [`mca_dimdesc()`](https://wep69.github.io/agriFormFlow/reference/mca_dimdesc.md)
    to make axis labels auditable;
6.  project supplementary variables without allowing them to define the
    active solution;
7.  interpret an MCA map cautiously using diagnostics rather than visual
    proximity alone;
8.  use permutation to assess global/dimensional structure;
9.  use bootstrap stability and regions to evaluate coordinate
    robustness;
10. report an MCA workflow transparently in an agronomic study.

## 3. Teaching problem: technology-adoption profiles

``` r

data(farmer_adoption)

vars <- c(
  "region",
  "farm_size",
  "extension",
  "adoption",
  "soil_test",
  "irrigation"
)

form_summary(farmer_adoption, vars)
#> Categorical summary
#>    variable     category   n proportion  conf_low conf_high
#>      region Coastal zone  71  0.2958333 0.2380897 0.3535769
#>      region     Highland  94  0.3916667 0.3299117 0.4534216
#>      region     Interior  75  0.3125000 0.2538587 0.3711413
#>   farm_size        small 129  0.5375000 0.4744206 0.6005794
#>   farm_size       medium  72  0.3000000 0.2420235 0.3579765
#>   farm_size        large  39  0.1625000 0.1158274 0.2091726
#>   extension  cooperative  54  0.2250000 0.1721695 0.2778305
#>   extension         none  49  0.2041667 0.1531695 0.2551638
#>   extension      private  50  0.2083333 0.1569535 0.2597132
#>   extension       public  87  0.3625000 0.3016814 0.4233186
#>    adoption           no 110  0.4583333 0.3952958 0.5213709
#>    adoption          yes 130  0.5416667 0.4786291 0.6047042
#>   soil_test           no  72  0.3000000 0.2420235 0.3579765
#>   soil_test          yes 168  0.7000000 0.6420235 0.7579765
#>  irrigation         drip  41  0.1708333 0.1232177 0.2184490
#>  irrigation      rainfed 131  0.5458333 0.4828421 0.6088246
#>  irrigation    sprinkler  68  0.2833333 0.2263235 0.3403432
```

The scientific question is broader than a single association:

> **Which combinations of farm context, extension access, management,
> and adoption categories define the main differences among
> respondents?**

The variables are categorical and can therefore define an MCA space.
`farm_size` is ordered in the dataset, but ordinary indicator MCA treats
its levels as categories rather than imposing an ordered metric.
`v08-advanced-mca.Rmd` discusses when ordered MCA is preferable.

## 4. Plan before fitting

``` r

form_plan(
  farmer_adoption,
  variables = vars,
  goal = "dimension"
)
#> agriFormFlow analysis plan
#> Goal: dimension 
#> 
#>        stage                                                  method
#>      quality                                              form_audit
#>  association Pearson/exact/permutation selected by table diagnostics
#>    dimension                               MCA (adjusted by default)
#>                                                                                                                                                   reason
#>                                 Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#>                               Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.
#>  Three or more categorical questionnaire variables are naturally represented by MCA; adjusted inertia is easier to interpret than raw indicator inertia.
```

Before accepting the recommendation, verify:

- all selected variables belong to the scientific question;
- category labels have been audited;
- semantic missing values are handled appropriately;
- rare categories are not accidental coding fragments;
- respondent identifiers and free-text fields are excluded.

## 5. Indicator MCA

``` r

m_ind <- mca_fit(
  farmer_adoption,
  active = vars,
  method = "indicator",
  nd = 3
)
m_ind
#> Multiple correspondence analysis
#> Method: indicator | Engine: ca::mjca 
#>    Dimension     Value   Percent
#> 1          1 0.2597119 14.166103
#> 2          2 0.2255931 12.305077
#> 3          3 0.1993328 10.872701
#> 4          4 0.1708074  9.316765
#> 5          5 0.1657238  9.039482
#> 6          6 0.1625630  8.867072
#> 7          7 0.1530939  8.350576
#> 8          8 0.1495761  8.158696
#> 9          9 0.1254116  6.840632
#> 10        10 0.1179575  6.434048
#> 11        11 0.1035622  5.648847
```

Indicator MCA is based on the complete disjunctive representation: each
category becomes an indicator column, and each respondent has one active
category per variable.

This coding makes the geometry interpretable in terms of category
profiles but also produces an inertia structure with well-known
properties. Raw MCA inertia percentages should not automatically be
interpreted like PCA variance percentages ([Le Roux and Rouanet
2010](#ref-lerouxRouanet2010)).

## 6. Inspect the indicator solution before plotting

``` r

diag_ind <- mca_diagnostics(
  m_ind,
  axes = 1:2
)
diag_ind$inertia
#>    dimension     value   percent
#> 1          1 0.2597119 14.166103
#> 2          2 0.2255931 12.305077
#> 3          3 0.1993328 10.872701
#> 4          4 0.1708074  9.316765
#> 5          5 0.1657238  9.039482
#> 6          6 0.1625630  8.867072
#> 7          7 0.1530939  8.350576
#> 8          8 0.1495761  8.158696
#> 9          9 0.1254116  6.840632
#> 10        10 0.1179575  6.434048
#> 11        11 0.1035622  5.648847
head(diag_ind$categories)
#>   dimension  variable     category               label   role   n proportion
#> 1         1    region Coastal zone region:Coastal zone active  71  0.2958333
#> 2         1    region     Highland     region:Highland active  94  0.3916667
#> 3         1    region     Interior     region:Interior active  75  0.3125000
#> 4         1 farm_size        small     farm_size:small active 129  0.5375000
#> 5         1 farm_size       medium    farm_size:medium active  72  0.3000000
#> 6         1 farm_size        large     farm_size:large active  39  0.1625000
#>         mass  coordinate contribution        cos2 cos2_selected distance2_full
#> 1 0.04930556 -0.05759371 0.0006297297 0.001393548     0.2131533      2.3802817
#> 2 0.06527778 -0.14297618 0.0051380806 0.013161409     0.0157327      1.5531915
#> 3 0.05208333  0.23371886 0.0109545481 0.024829322     0.1846123      2.2000000
#> 4 0.08958333  0.35524816 0.0435310405 0.146666321     0.3246698      0.8604651
#> 5 0.05000000  0.04941074 0.0004700250 0.001046324     0.1665045      2.3333333
#> 6 0.02708333 -1.26627143 0.1672106341 0.311115871     0.3153323      5.1538462
#>   mean_coordinate     v_test sparse above_average
#> 1     -0.02935087 -0.5771117  FALSE         FALSE
#> 2     -0.07286343 -1.7735774  FALSE         FALSE
#> 3      0.11910766  2.4360230  FALSE         FALSE
#> 4      0.18104134  5.9205786  FALSE         FALSE
#> 5      0.02518067  0.5000713  FALSE         FALSE
#> 6     -0.64531644 -8.6230327  FALSE          TRUE
diag_ind$rankings$variables
#>    dimension   variable   role active_categories contribution        eta2
#> 1          1  soil_test active                 2  0.298413248 0.465008818
#> 2          1  extension active                 4  0.274155143 0.427208108
#> 3          1  farm_size active                 3  0.211211700 0.329125142
#> 4          1   adoption active                 2  0.135968277 0.211875472
#> 5          1 irrigation active                 3  0.063529273 0.098995847
#> 6          1     region active                 3  0.016722358 0.026057972
#> 7          2  extension active                 4  0.387154464 0.524036208
#> 8          2 irrigation active                 3  0.236265598 0.319799304
#> 9          2     region active                 3  0.192477187 0.260529129
#> 10         2  farm_size active                 3  0.148998828 0.201678627
#> 11         2  soil_test active                 2  0.033960115 0.045967002
#> 12         2   adoption active                 2  0.001143809 0.001548212
#>    category_count_reference above_average
#> 1                 0.1176471          TRUE
#> 2                 0.2352941          TRUE
#> 3                 0.1764706          TRUE
#> 4                 0.1176471         FALSE
#> 5                 0.1764706         FALSE
#> 6                 0.1764706         FALSE
#> 7                 0.2352941          TRUE
#> 8                 0.1764706          TRUE
#> 9                 0.1764706          TRUE
#> 10                0.1764706         FALSE
#> 11                0.1176471         FALSE
#> 12                0.1176471         FALSE
head(diag_ind$rankings$individuals)
#>   dimension individual        mass coordinate contribution      cos2
#> 1         1         72 0.004166667   1.185846   0.02256075 0.7462989
#> 2         1         85 0.004166667   1.185846   0.02256075 0.7462989
#> 3         1        224 0.004166667   1.185846   0.02256075 0.7462989
#> 4         1        231 0.004166667   1.185846   0.02256075 0.7462989
#> 5         1         48 0.004166667   1.090575   0.01908129 0.6212929
#> 6         1        135 0.004166667   1.090575   0.01908129 0.6212929
#>   cos2_selected above_average distance2_full distance_selected atypical
#> 1     0.7474982          TRUE       1.884273          1.186798    FALSE
#> 2     0.7474982          TRUE       1.884273          1.186798    FALSE
#> 3     0.7474982          TRUE       1.884273          1.186798    FALSE
#> 4     0.7474982          TRUE       1.884273          1.186798    FALSE
#> 5     0.7089500          TRUE       1.914320          1.164971    FALSE
#> 6     0.7089500          TRUE       1.914320          1.164971    FALSE
```

The diagnostic object separates category, variable and respondent
contributions, quality of representation and descriptive association
with scores. Contributions are fractions; a variable contribution sums
its active category shares. The reference averages are 1 divided by the
number of active categories, active variables or individuals,
respectively, not significance thresholds.

The weighted correlation ratio $`\eta^2`$ is between-category score
variance divided by total score variance; it includes every observed
level of a variable even when some are passive. Supplementary categories
have no active contributions. Equal weights permit descriptive
standardized mean contrasts (v-tests); these are not calibrated
significance tests for dimensions selected on the same data. Unequal
weights suppress them. Sparse categories and unusually distant
respondents are flagged, never deleted. Rankings can omit sparse
categories without refitting. For adjusted MCA, the engine-specific
quality may differ from ordinary cos2; accumulated adjusted category
quality is not reported. Individual shares for Burt/adjusted describe
the projected score cloud, not corrected inertia.

## 7. Adjusted MCA

Adjusted MCA attempts to reduce the inflation in raw inertia caused by
disjunctive coding. `agriFormFlow` delegates this variant to the
established `ca` machinery.

``` r

m_adj <- mca_fit(
  farmer_adoption,
  active = vars,
  method = "adjusted",
  nd = 3
)
m_adj
#> Multiple correspondence analysis
#> Method: adjusted | Engine: ca::mjca 
#>   Dimension        Value     Percent
#> 1         1 1.246668e-02 47.73271365
#> 2         2 5.000144e-03 19.14467283
#> 3         3 1.536594e-03  5.88334850
#> 4         4 2.468926e-05  0.09453085
```

``` r

diag_adj <- mca_diagnostics(
  m_adj,
  axes = 1:2
)
diag_adj
#> $method
#> [1] "adjusted"
#> 
#> $inertia
#>   dimension        value     percent
#> 1         1 1.246668e-02 47.73271365
#> 2         2 5.000144e-03 19.14467283
#> 3         3 1.536594e-03  5.88334850
#> 4         4 2.468926e-05  0.09453085
#> 
#> $category_contrib
#>                               Dim1         Dim2
#> region:Coastal zone   0.0006297297 1.101646e-01
#> region:Highland       0.0051380806 1.155620e-03
#> region:Interior       0.0109545481 8.115701e-02
#> farm_size:small       0.0435310405 6.082235e-02
#> farm_size:medium      0.0004700250 8.556760e-02
#> farm_size:large       0.1672106341 2.608877e-03
#> extension:cooperative 0.0617235942 4.800550e-02
#> extension:none        0.1922471894 3.241127e-02
#> extension:private     0.0001205695 2.957999e-01
#> extension:public      0.0200637902 1.093783e-02
#> adoption:no           0.0736494836 6.195632e-04
#> adoption:yes          0.0623187938 5.242458e-04
#> soil_test:no          0.2088892739 2.377208e-02
#> soil_test:yes         0.0895239745 1.018803e-02
#> irrigation:drip       0.0068128551 1.522161e-01
#> irrigation:rainfed    0.0281829978 9.031917e-05
#> irrigation:sprinkler  0.0285334200 8.395913e-02
#> 
#> $category_cos2
#>                               Dim1         Dim2
#> region:Coastal zone   0.0086277784 0.6053666494
#> region:Highland       0.1477681632 0.0133298958
#> region:Interior       0.1785767138 0.5306256507
#> farm_size:small       0.4473620156 0.2507004471
#> farm_size:medium      0.0103982455 0.7592421133
#> farm_size:large       0.7598336731 0.0047548850
#> extension:cooperative 0.5157728886 0.1608904117
#> extension:none        0.6915725368 0.0467633553
#> extension:private     0.0006409505 0.6306910958
#> extension:public      0.1899171279 0.0415254423
#> adoption:no           0.8690091167 0.0029320546
#> adoption:yes          0.8690091167 0.0029320546
#> soil_test:no          0.6288357251 0.0287025238
#> soil_test:yes         0.6288357251 0.0287025238
#> irrigation:drip       0.0596830057 0.5348279326
#> irrigation:rainfed    0.7218294975 0.0009278104
#> irrigation:sprinkler  0.3253333684 0.3839498840
#> 
#> $passive
#> character(0)
#> 
#> $categories
#>    dimension   variable     category                 label   role   n
#> 1          1     region Coastal zone   region:Coastal zone active  71
#> 2          1     region     Highland       region:Highland active  94
#> 3          1     region     Interior       region:Interior active  75
#> 4          1  farm_size        small       farm_size:small active 129
#> 5          1  farm_size       medium      farm_size:medium active  72
#> 6          1  farm_size        large       farm_size:large active  39
#> 7          1  extension  cooperative extension:cooperative active  54
#> 8          1  extension         none        extension:none active  49
#> 9          1  extension      private     extension:private active  50
#> 10         1  extension       public      extension:public active  87
#> 11         1   adoption           no           adoption:no active 110
#> 12         1   adoption          yes          adoption:yes active 130
#> 13         1  soil_test           no          soil_test:no active  72
#> 14         1  soil_test          yes         soil_test:yes active 168
#> 15         1 irrigation         drip       irrigation:drip active  41
#> 16         1 irrigation      rainfed    irrigation:rainfed active 131
#> 17         1 irrigation    sprinkler  irrigation:sprinkler active  68
#> 18         2     region Coastal zone   region:Coastal zone active  71
#> 19         2     region     Highland       region:Highland active  94
#> 20         2     region     Interior       region:Interior active  75
#> 21         2  farm_size        small       farm_size:small active 129
#> 22         2  farm_size       medium      farm_size:medium active  72
#> 23         2  farm_size        large       farm_size:large active  39
#> 24         2  extension  cooperative extension:cooperative active  54
#> 25         2  extension         none        extension:none active  49
#> 26         2  extension      private     extension:private active  50
#> 27         2  extension       public      extension:public active  87
#> 28         2   adoption           no           adoption:no active 110
#> 29         2   adoption          yes          adoption:yes active 130
#> 30         2  soil_test           no          soil_test:no active  72
#> 31         2  soil_test          yes         soil_test:yes active 168
#> 32         2 irrigation         drip       irrigation:drip active  41
#> 33         2 irrigation      rainfed    irrigation:rainfed active 131
#> 34         2 irrigation    sprinkler  irrigation:sprinkler active  68
#>    proportion       mass   coordinate contribution         cos2 cos2_selected
#> 1   0.2958333 0.04930556  0.012618406 6.297297e-04 0.0086277784            NA
#> 2   0.3916667 0.06527778  0.031325147 5.138081e-03 0.1477681632            NA
#> 3   0.3125000 0.05208333 -0.051206276 1.095455e-02 0.1785767138            NA
#> 4   0.5375000 0.08958333 -0.077832550 4.353104e-02 0.4473620156            NA
#> 5   0.3000000 0.05000000 -0.010825571 4.700250e-04 0.0103982455            NA
#> 6   0.1625000 0.02708333  0.277431796 1.672106e-01 0.7598336731            NA
#> 7   0.2250000 0.03750000  0.143246927 6.172359e-02 0.5157728886            NA
#> 8   0.2041667 0.03402778 -0.265392441 1.922472e-01 0.6915725368            NA
#> 9   0.2083333 0.03472222 -0.006579462 1.205695e-04 0.0006409505            NA
#> 10  0.3625000 0.06041667  0.064343318 2.006379e-02 0.1899171279            NA
#> 11  0.4583333 0.07638889 -0.109633960 7.364948e-02 0.8690091167            NA
#> 12  0.5416667 0.09027778  0.092767197 6.231879e-02 0.8690091167            NA
#> 13  0.3000000 0.05000000 -0.228217221 2.088893e-01 0.6288357251            NA
#> 14  0.7000000 0.11666667  0.097807380 8.952397e-02 0.6288357251            NA
#> 15  0.1708333 0.02847222  0.054617176 6.812855e-03 0.0596830057            NA
#> 16  0.5458333 0.09097222 -0.062146194 2.818300e-02 0.7218294975            NA
#> 17  0.2833333 0.04722222  0.086791870 2.853342e-02 0.3253333684            NA
#> 18  0.2958333 0.04930556 -0.105697391 1.101646e-01 0.6053666494            NA
#> 19  0.3916667 0.06527778  0.009408406 1.155620e-03 0.0133298958            NA
#> 20  0.3125000 0.05208333  0.088268328 8.115701e-02 0.5306256507            NA
#> 21  0.5375000 0.08958333  0.058265202 6.082235e-02 0.2507004471            NA
#> 22  0.3000000 0.05000000 -0.092504087 8.556760e-02 0.7592421133            NA
#> 23  0.1625000 0.02708333 -0.021946586 2.608877e-03 0.0047548850            NA
#> 24  0.2250000 0.03750000 -0.080005739 4.800550e-02 0.1608904117            NA
#> 25  0.2041667 0.03402778 -0.069011666 3.241127e-02 0.0467633553            NA
#> 26  0.2083333 0.03472222  0.206388966 2.957999e-01 0.6306910958            NA
#> 27  0.3625000 0.06041667 -0.030086975 1.093783e-02 0.0415254423            NA
#> 28  0.4583333 0.07638889 -0.006368233 6.195632e-04 0.0029320546            NA
#> 29  0.5416667 0.09027778  0.005388505 5.242458e-04 0.0029320546            NA
#> 30  0.3000000 0.05000000 -0.048757323 2.377208e-02 0.0287025238            NA
#> 31  0.7000000 0.11666667  0.020895996 1.018803e-02 0.0287025238            NA
#> 32  0.1708333 0.02847222  0.163497432 1.522161e-01 0.5348279326            NA
#> 33  0.5458333 0.09097222 -0.002228060 9.031917e-05 0.0009278104            NA
#> 34  0.2833333 0.04722222 -0.094287043 8.395913e-02 0.3839498840            NA
#>    distance2_full mean_coordinate      v_test sparse above_average
#> 1              NA     0.029350872   0.5771117  FALSE         FALSE
#> 2              NA     0.072863430   1.7735774  FALSE         FALSE
#> 3              NA    -0.119107658  -2.4360230  FALSE         FALSE
#> 4              NA    -0.181041339  -5.9205786  FALSE         FALSE
#> 5              NA    -0.025180671  -0.5000713  FALSE         FALSE
#> 6              NA     0.645316437   8.6230327  FALSE          TRUE
#> 7              NA     0.333197556   5.4462208  FALSE          TRUE
#> 8              NA    -0.617312461  -9.4850458  FALSE          TRUE
#> 9              NA    -0.015304067  -0.2381596  FALSE         FALSE
#> 10             NA     0.149664895   3.4236305  FALSE         FALSE
#> 11             NA    -0.255012574  -7.1160549  FALSE          TRUE
#> 12             NA     0.215779870   7.1160549  FALSE          TRUE
#> 13             NA    -0.530841547 -10.5421586  FALSE          TRUE
#> 14             NA     0.227503520  10.5421586  FALSE          TRUE
#> 15             NA     0.127041535   1.7492994  FALSE         FALSE
#> 16             NA    -0.144554305  -4.8073579  FALSE         FALSE
#> 17             NA     0.201881044   3.8506922  FALSE         FALSE
#> 18             NA    -0.337208712  -7.1141116  FALSE          TRUE
#> 19             NA     0.030015845   0.7839243  FALSE         FALSE
#> 20             NA     0.281604387   6.1796537  FALSE          TRUE
#> 21             NA     0.185884757   6.5224868  FALSE          TRUE
#> 22             NA    -0.295117823  -6.2884427  FALSE          TRUE
#> 23             NA    -0.070016676  -1.0038569  FALSE         FALSE
#> 24             NA    -0.255244068  -4.4764334  FALSE         FALSE
#> 25             NA    -0.220169437  -3.6297311  FALSE         FALSE
#> 26             NA     0.658447260  10.9942412  FALSE          TRUE
#> 27             NA    -0.095987137  -2.3559334  FALSE         FALSE
#> 28             NA    -0.020316714  -0.6082949  FALSE         FALSE
#> 29             NA     0.017191066   0.6082949  FALSE         FALSE
#> 30             NA    -0.155551560  -3.3145307  FALSE         FALSE
#> 31             NA     0.066664954   3.3145307  FALSE         FALSE
#> 32             NA     0.521609454   7.7063177  FALSE          TRUE
#> 33             NA    -0.007108228  -0.2536412  FALSE         FALSE
#> 34             NA    -0.300806026  -6.1562015  FALSE          TRUE
#> 
#> $variables
#>    dimension   variable   role active_categories contribution        eta2
#> 1          1     region active                 3  0.016722358 0.026057972
#> 2          1  farm_size active                 3  0.211211700 0.329125142
#> 3          1  extension active                 4  0.274155143 0.427208108
#> 4          1   adoption active                 2  0.135968277 0.211875472
#> 5          1  soil_test active                 2  0.298413248 0.465008818
#> 6          1 irrigation active                 3  0.063529273 0.098995847
#> 7          2     region active                 3  0.192477187 0.260529129
#> 8          2  farm_size active                 3  0.148998828 0.201678627
#> 9          2  extension active                 4  0.387154464 0.524036208
#> 10         2   adoption active                 2  0.001143809 0.001548212
#> 11         2  soil_test active                 2  0.033960115 0.045967002
#> 12         2 irrigation active                 3  0.236265598 0.319799304
#>    category_count_reference above_average
#> 1                 0.1764706         FALSE
#> 2                 0.1764706          TRUE
#> 3                 0.2352941          TRUE
#> 4                 0.1176471         FALSE
#> 5                 0.1176471          TRUE
#> 6                 0.1764706         FALSE
#> 7                 0.1764706          TRUE
#> 8                 0.1764706         FALSE
#> 9                 0.2352941          TRUE
#> 10                0.1176471         FALSE
#> 11                0.1176471         FALSE
#> 12                0.1764706          TRUE
#> 
#> $individuals
#>     dimension individual        mass    coordinate contribution cos2
#> 1           1          1 0.004166667 -3.017920e-01 1.461209e-03   NA
#> 2           1          2 0.004166667 -1.085824e+00 1.891543e-02   NA
#> 3           1          3 0.004166667  6.584506e-01 6.955740e-03   NA
#> 4           1          4 0.004166667 -4.661081e-01 3.485541e-03   NA
#> 5           1          5 0.004166667 -3.741954e-01 2.246435e-03   NA
#> 6           1          6 0.004166667 -4.771733e-01 3.652996e-03   NA
#> 7           1          7 0.004166667  5.127474e-01 4.217973e-03   NA
#> 8           1          8 0.004166667  4.406495e-01 3.115182e-03   NA
#> 9           1          9 0.004166667  7.177121e-02 8.264135e-05   NA
#> 10          1         10 0.004166667 -4.017002e-01 2.588815e-03   NA
#> 11          1         11 0.004166667  8.928913e-02 1.279069e-04   NA
#> 12          1         12 0.004166667  2.694273e-01 1.164609e-03   NA
#> 13          1         13 0.004166667 -1.062651e+00 1.811667e-02   NA
#> 14          1         14 0.004166667 -6.039168e-01 5.851284e-03   NA
#> 15          1         15 0.004166667 -1.896623e-01 5.771105e-04   NA
#> 16          1         16 0.004166667 -9.053691e-02 1.315068e-04   NA
#> 17          1         17 0.004166667  1.060810e+00 1.805393e-02   NA
#> 18          1         18 0.004166667 -1.062651e+00 1.811667e-02   NA
#> 19          1         19 0.004166667 -3.296023e-01 1.742919e-03   NA
#> 20          1         20 0.004166667  9.709536e-01 1.512495e-02   NA
#> 21          1         21 0.004166667  5.406710e-01 4.689894e-03   NA
#> 22          1         22 0.004166667 -3.128572e-01 1.570324e-03   NA
#> 23          1         23 0.004166667 -8.379566e-02 1.126523e-04   NA
#> 24          1         24 0.004166667 -7.995151e-01 1.025534e-02   NA
#> 25          1         25 0.004166667 -1.683072e-01 4.544671e-04   NA
#> 26          1         26 0.004166667 -3.713066e-01 2.211884e-03   NA
#> 27          1         27 0.004166667  8.170597e-01 1.071037e-02   NA
#> 28          1         28 0.004166667 -9.626296e-01 1.486673e-02   NA
#> 29          1         29 0.004166667 -8.837212e-01 1.252932e-02   NA
#> 30          1         30 0.004166667  3.174545e-01 1.616814e-03   NA
#> 31          1         31 0.004166667  6.634135e-01 7.060990e-03   NA
#> 32          1         32 0.004166667  3.398400e-02 1.852874e-05   NA
#> 33          1         33 0.004166667  4.406495e-01 3.115182e-03   NA
#> 34          1         34 0.004166667 -8.837212e-01 1.252932e-02   NA
#> 35          1         35 0.004166667  2.867555e-01 1.319230e-03   NA
#> 36          1         36 0.004166667  4.406495e-01 3.115182e-03   NA
#> 37          1         37 0.004166667  6.409052e-01 6.589986e-03   NA
#> 38          1         38 0.004166667 -1.896623e-01 5.771105e-04   NA
#> 39          1         39 0.004166667  4.127258e-01 2.732878e-03   NA
#> 40          1         40 0.004166667  4.082067e-01 2.673359e-03   NA
#> 41          1         41 0.004166667  4.174761e-01 2.796148e-03   NA
#> 42          1         42 0.004166667  1.904055e-01 5.816425e-04   NA
#> 43          1         43 0.004166667 -4.768678e-01 3.648320e-03   NA
#> 44          1         44 0.004166667  9.484609e-03 1.443231e-06   NA
#> 45          1         45 0.004166667 -1.385642e-01 3.080341e-04   NA
#> 46          1         46 0.004166667 -1.536927e-02 3.789688e-06   NA
#> 47          1         47 0.004166667 -1.073239e-02 1.847949e-06   NA
#> 48          1         48 0.004166667 -1.090575e+00 1.908129e-02   NA
#> 49          1         49 0.004166667  2.904271e-01 1.353228e-03   NA
#> 50          1         50 0.004166667  3.646986e-01 2.133856e-03   NA
#> 51          1         51 0.004166667 -2.069906e-01 6.873817e-04   NA
#> 52          1         52 0.004166667  4.185849e-01 2.811021e-03   NA
#> 53          1         53 0.004166667 -1.896623e-01 5.771105e-04   NA
#> 54          1         54 0.004166667 -7.605263e-01 9.279517e-03   NA
#> 55          1         55 0.004166667 -7.042438e-01 7.956883e-03   NA
#> 56          1         56 0.004166667 -5.759932e-01 5.322696e-03   NA
#> 57          1         57 0.004166667 -1.169775e-02 2.195338e-06   NA
#> 58          1         58 0.004166667 -6.605048e-01 6.999207e-03   NA
#> 59          1         59 0.004166667 -5.154810e-02 4.263069e-05   NA
#> 60          1         60 0.004166667  3.347828e-01 1.798139e-03   NA
#> 61          1         61 0.004166667 -1.385642e-01 3.080341e-04   NA
#> 62          1         62 0.004166667 -5.193554e-01 4.327392e-03   NA
#> 63          1         63 0.004166667  8.170597e-01 1.071037e-02   NA
#> 64          1         64 0.004166667  9.513425e-02 1.452014e-04   NA
#> 65          1         65 0.004166667 -3.741954e-01 2.246435e-03   NA
#> 66          1         66 0.004166667  4.127258e-01 2.732878e-03   NA
#> 67          1         67 0.004166667 -8.964078e-02 1.289164e-04   NA
#> 68          1         68 0.004166667  1.088733e+00 1.901691e-02   NA
#> 69          1         69 0.004166667  3.081852e-01 1.523774e-03   NA
#> 70          1         70 0.004166667 -1.117193e-01 2.002410e-04   NA
#> 71          1         71 0.004166667  2.129139e-01 7.272856e-04   NA
#> 72          1         72 0.004166667 -1.185846e+00 2.256075e-02   NA
#> 73          1         73 0.004166667  7.763025e-02 9.668496e-05   NA
#> 74          1         74 0.004166667 -3.915236e-01 2.459308e-03   NA
#> 75          1         75 0.004166667 -2.069906e-01 6.873817e-04   NA
#> 76          1         76 0.004166667 -1.169775e-02 2.195338e-06   NA
#> 77          1         77 0.004166667 -4.805975e-01 3.705612e-03   NA
#> 78          1         78 0.004166667 -4.819235e-01 3.726088e-03   NA
#> 79          1         79 0.004166667  5.363645e-01 4.615482e-03   NA
#> 80          1         80 0.004166667  1.532974e-02 3.770216e-06   NA
#> 81          1         81 0.004166667  3.183507e-01 1.625955e-03   NA
#> 82          1         82 0.004166667  1.904055e-01 5.816425e-04   NA
#> 83          1         83 0.004166667 -3.269753e-02 1.715247e-05   NA
#> 84          1         84 0.004166667  1.331094e-01 2.842591e-04   NA
#> 85          1         85 0.004166667 -1.185846e+00 2.256075e-02   NA
#> 86          1         86 0.004166667  2.803749e-01 1.261175e-03   NA
#> 87          1         87 0.004166667  2.183292e-01 7.647516e-04   NA
#> 88          1         88 0.004166667  1.904055e-01 5.816425e-04   NA
#> 89          1         89 0.004166667  1.951558e-01 6.110260e-04   NA
#> 90          1         90 0.004166667 -4.862117e-01 3.792694e-03   NA
#> 91          1         91 0.004166667  4.406495e-01 3.115182e-03   NA
#> 92          1         92 0.004166667 -9.115315e-01 1.333031e-02   NA
#> 93          1         93 0.004166667 -3.535485e-01 2.005372e-03   NA
#> 94          1         94 0.004166667  1.081061e-02 1.874984e-06   NA
#> 95          1         95 0.004166667  1.060819e-01 1.805425e-04   NA
#> 96          1         96 0.004166667 -8.379566e-02 1.126523e-04   NA
#> 97          1         97 0.004166667  5.406710e-01 4.689894e-03   NA
#> 98          1         98 0.004166667  1.635606e-01 4.291949e-04   NA
#> 99          1         99 0.004166667  9.229263e-01 1.366567e-02   NA
#> 100         1        100 0.004166667  7.866084e-01 9.926911e-03   NA
#> 101         1        101 0.004166667 -8.837212e-01 1.252932e-02   NA
#> 102         1        102 0.004166667  1.904055e-01 5.816425e-04   NA
#> 103         1        103 0.004166667  9.513425e-02 1.452014e-04   NA
#> 104         1        104 0.004166667 -5.862333e-01 5.513633e-03   NA
#> 105         1        105 0.004166667  1.332409e-01 2.848208e-04   NA
#> 106         1        106 0.004166667  7.486333e-01 8.991564e-03   NA
#> 107         1        107 0.004166667 -2.741739e-01 1.206005e-03   NA
#> 108         1        108 0.004166667  6.305270e-01 6.378291e-03   NA
#> 109         1        109 0.004166667  2.331309e-01 8.719601e-04   NA
#> 110         1        110 0.004166667  2.082770e-01 6.959526e-04   NA
#> 111         1        111 0.004166667  6.148431e-01 6.064925e-03   NA
#> 112         1        112 0.004166667  3.694488e-01 2.189805e-03   NA
#> 113         1        113 0.004166667 -5.193554e-01 4.327392e-03   NA
#> 114         1        114 0.004166667 -1.303321e-01 2.725208e-04   NA
#> 115         1        115 0.004166667  1.851036e-01 5.497014e-04   NA
#> 116         1        116 0.004166667 -1.303321e-01 2.725208e-04   NA
#> 117         1        117 0.004166667 -1.999024e-01 6.411103e-04   NA
#> 118         1        118 0.004166667 -3.017920e-01 1.461209e-03   NA
#> 119         1        119 0.004166667  2.183292e-01 7.647516e-04   NA
#> 120         1        120 0.004166667 -6.991881e-01 7.843050e-03   NA
#> 121         1        121 0.004166667  1.951558e-01 6.110260e-04   NA
#> 122         1        122 0.004166667 -8.379566e-02 1.126523e-04   NA
#> 123         1        123 0.004166667  5.584291e-01 5.003029e-03   NA
#> 124         1        124 0.004166667 -4.983556e-01 3.984517e-03   NA
#> 125         1        125 0.004166667  5.584291e-01 5.003029e-03   NA
#> 126         1        126 0.004166667 -5.661296e-01 5.141960e-03   NA
#> 127         1        127 0.004166667 -2.062830e-01 6.826901e-04   NA
#> 128         1        128 0.004166667  1.622586e-02 4.223889e-06   NA
#> 129         1        129 0.004166667  2.129139e-01 7.272856e-04   NA
#> 130         1        130 0.004166667  9.513425e-02 1.452014e-04   NA
#> 131         1        131 0.004166667  1.904055e-01 5.816425e-04   NA
#> 132         1        132 0.004166667 -5.613794e-01 5.056032e-03   NA
#> 133         1        133 0.004166667 -2.069906e-01 6.873817e-04   NA
#> 134         1        134 0.004166667  1.237655e-01 2.457513e-04   NA
#> 135         1        135 0.004166667 -1.090575e+00 1.908129e-02   NA
#> 136         1        136 0.004166667  9.430300e-01 1.426750e-02   NA
#> 137         1        137 0.004166667 -8.379566e-02 1.126523e-04   NA
#> 138         1        138 0.004166667  3.872069e-01 2.405377e-03   NA
#> 139         1        139 0.004166667  2.635822e-01 1.114625e-03   NA
#> 140         1        140 0.004166667  2.106225e-01 7.117159e-04   NA
#> 141         1        141 0.004166667 -5.382060e-01 4.647228e-03   NA
#> 142         1        142 0.004166667  6.257377e-02 6.281763e-05   NA
#> 143         1        143 0.004166667  4.563721e-01 3.341451e-03   NA
#> 144         1        144 0.004166667  7.432181e-01 8.861953e-03   NA
#> 145         1        145 0.004166667  1.124625e-01 2.029142e-04   NA
#> 146         1        146 0.004166667 -5.762987e-01 5.328343e-03   NA
#> 147         1        147 0.004166667  3.081852e-01 1.523774e-03   NA
#> 148         1        148 0.004166667 -3.128572e-01 1.570324e-03   NA
#> 149         1        149 0.004166667  6.148431e-01 6.064925e-03   NA
#> 150         1        150 0.004166667 -1.073239e-02 1.847949e-06   NA
#> 151         1        151 0.004166667  1.532974e-02 3.770216e-06   NA
#> 152         1        152 0.004166667  7.486333e-01 8.991564e-03   NA
#> 153         1        153 0.004166667 -5.299508e-01 4.505759e-03   NA
#> 154         1        154 0.004166667  7.418921e-01 8.830359e-03   NA
#> 155         1        155 0.004166667  1.635606e-01 4.291949e-04   NA
#> 156         1        156 0.004166667  4.348043e-01 3.033085e-03   NA
#> 157         1        157 0.004166667 -7.393206e-02 8.769251e-05   NA
#> 158         1        158 0.004166667  9.229263e-01 1.366567e-02   NA
#> 159         1        159 0.004166667 -9.905532e-01 1.574173e-02   NA
#> 160         1        160 0.004166667  4.361303e-01 3.051613e-03   NA
#> 161         1        161 0.004166667  6.938648e-01 7.724078e-03   NA
#> 162         1        162 0.004166667 -2.747746e-02 1.211295e-05   NA
#> 163         1        163 0.004166667  3.183507e-01 1.625955e-03   NA
#> 164         1        164 0.004166667  8.384894e-01 1.127956e-02   NA
#> 165         1        165 0.004166667 -1.536927e-02 3.789688e-06   NA
#> 166         1        166 0.004166667  9.584185e-02 1.473694e-04   NA
#> 167         1        167 0.004166667  1.766312e-01 5.005321e-04   NA
#> 168         1        168 0.004166667  1.532974e-02 3.770216e-06   NA
#> 169         1        169 0.004166667  3.129354e-01 1.571109e-03   NA
#> 170         1        170 0.004166667 -5.704536e-01 5.220805e-03   NA
#> 171         1        171 0.004166667  1.635606e-01 4.291949e-04   NA
#> 172         1        172 0.004166667  1.951558e-01 6.110260e-04   NA
#> 173         1        173 0.004166667 -7.361267e-02 8.693647e-05   NA
#> 174         1        174 0.004166667  7.866084e-01 9.926911e-03   NA
#> 175         1        175 0.004166667  4.361303e-01 3.051613e-03   NA
#> 176         1        176 0.004166667  4.847341e-02 3.769677e-05   NA
#> 177         1        177 0.004166667  2.904271e-01 1.353228e-03   NA
#> 178         1        178 0.004166667  2.283807e-01 8.367884e-04   NA
#> 179         1        179 0.004166667  5.305055e-01 4.515197e-03   NA
#> 180         1        180 0.004166667 -7.682329e-01 9.468534e-03   NA
#> 181         1        181 0.004166667 -8.379566e-02 1.126523e-04   NA
#> 182         1        182 0.004166667  4.361303e-01 3.051613e-03   NA
#> 183         1        183 0.004166667  2.588319e-01 1.074812e-03   NA
#> 184         1        184 0.004166667  5.343633e-02 4.581105e-05   NA
#> 185         1        185 0.004166667  3.361088e-01 1.812411e-03   NA
#> 186         1        186 0.004166667  1.012782e+00 1.645619e-02   NA
#> 187         1        187 0.004166667 -4.983556e-01 3.984517e-03   NA
#> 188         1        188 0.004166667  5.540481e-01 4.924837e-03   NA
#> 189         1        189 0.004166667  9.513425e-02 1.452014e-04   NA
#> 190         1        190 0.004166667 -7.472149e-02 8.957523e-05   NA
#> 191         1        191 0.004166667  3.233136e-01 1.677046e-03   NA
#> 192         1        192 0.004166667  3.518315e-01 1.985941e-03   NA
#> 193         1        193 0.004166667  8.384894e-01 1.127956e-02   NA
#> 194         1        194 0.004166667  3.398400e-02 1.852874e-05   NA
#> 195         1        195 0.004166667  2.385462e-01 9.129390e-04   NA
#> 196         1        196 0.004166667 -4.973903e-01 3.969095e-03   NA
#> 197         1        197 0.004166667 -6.884284e-01 7.603516e-03   NA
#> 198         1        198 0.004166667  1.904055e-01 5.816425e-04   NA
#> 199         1        199 0.004166667 -7.884499e-01 9.973444e-03   NA
#> 200         1        200 0.004166667  3.265799e-02 1.711102e-05   NA
#> 201         1        201 0.004166667 -2.738684e-01 1.203319e-03   NA
#> 202         1        202 0.004166667 -5.704536e-01 5.220805e-03   NA
#> 203         1        203 0.004166667 -6.763202e-01 7.338404e-03   NA
#> 204         1        204 0.004166667 -1.090575e+00 1.908129e-02   NA
#> 205         1        205 0.004166667  1.106010e-01 1.962525e-04   NA
#> 206         1        206 0.004166667 -1.117193e-01 2.002410e-04   NA
#> 207         1        207 0.004166667 -8.921091e-02 1.276829e-04   NA
#> 208         1        208 0.004166667  2.129139e-01 7.272856e-04   NA
#> 209         1        209 0.004166667 -2.481117e-01 9.876238e-04   NA
#> 210         1        210 0.004166667  4.406495e-01 3.115182e-03   NA
#> 211         1        211 0.004166667  1.622586e-02 4.223889e-06   NA
#> 212         1        212 0.004166667  2.999505e-01 1.443432e-03   NA
#> 213         1        213 0.004166667 -7.995151e-01 1.025534e-02   NA
#> 214         1        214 0.004166667 -2.970418e-01 1.415572e-03   NA
#> 215         1        215 0.004166667 -3.741954e-01 2.246435e-03   NA
#> 216         1        216 0.004166667  2.183292e-01 7.647516e-04   NA
#> 217         1        217 0.004166667 -4.704320e-01 3.550510e-03   NA
#> 218         1        218 0.004166667 -6.039168e-01 5.851284e-03   NA
#> 219         1        219 0.004166667  2.124840e-01 7.243517e-04   NA
#> 220         1        220 0.004166667  2.129139e-01 7.272856e-04   NA
#> 221         1        221 0.004166667 -2.738684e-01 1.203319e-03   NA
#> 222         1        222 0.004166667 -8.403308e-01 1.132915e-02   NA
#> 223         1        223 0.004166667 -8.403308e-01 1.132915e-02   NA
#> 224         1        224 0.004166667 -1.185846e+00 2.256075e-02   NA
#> 225         1        225 0.004166667  8.664130e-01 1.204334e-02   NA
#> 226         1        226 0.004166667  2.608946e-02 1.092011e-05   NA
#> 227         1        227 0.004166667  8.477587e-01 1.153032e-02   NA
#> 228         1        228 0.004166667  3.284022e-01 1.730251e-03   NA
#> 229         1        229 0.004166667  8.170597e-01 1.071037e-02   NA
#> 230         1        230 0.004166667  1.951558e-01 6.110260e-04   NA
#> 231         1        231 0.004166667 -1.185846e+00 2.256075e-02   NA
#> 232         1        232 0.004166667 -3.526524e-01 1.995219e-03   NA
#> 233         1        233 0.004166667  6.257377e-02 6.281763e-05   NA
#> 234         1        234 0.004166667  3.406419e-01 1.861628e-03   NA
#> 235         1        235 0.004166667 -8.964078e-02 1.289164e-04   NA
#> 236         1        236 0.004166667  2.904271e-01 1.353228e-03   NA
#> 237         1        237 0.004166667 -5.983772e-01 5.744430e-03   NA
#> 238         1        238 0.004166667  1.845604e-01 5.464797e-04   NA
#> 239         1        239 0.004166667 -6.936485e-01 7.719262e-03   NA
#> 240         1        240 0.004166667  9.709536e-01 1.512495e-02   NA
#> 241         2          1 0.004166667 -2.177561e-01 8.757973e-04   NA
#> 242         2          2 0.004166667 -3.078252e-01 1.750134e-03   NA
#> 243         2          3 0.004166667 -5.447094e-01 5.480154e-03   NA
#> 244         2          4 0.004166667 -9.542717e-01 1.681927e-02   NA
#> 245         2          5 0.004166667  5.384911e-01 5.355746e-03   NA
#> 246         2          6 0.004166667  1.243090e-01 2.854094e-04   NA
#> 247         2          7 0.004166667 -6.983545e-01 9.007720e-03   NA
#> 248         2          8 0.004166667 -7.168995e-02 9.492477e-05   NA
#> 249         2          9 0.004166667 -3.535200e-01 2.308293e-03   NA
#> 250         2         10 0.004166667  4.164496e-01 3.203228e-03   NA
#> 251         2         11 0.004166667  5.331736e-01 5.250495e-03   NA
#> 252         2         12 0.004166667  7.217771e-01 9.622084e-03   NA
#> 253         2         13 0.004166667 -1.383356e-01 3.534524e-04   NA
#> 254         2         14 0.004166667 -2.454666e-01 1.112878e-03   NA
#> 255         2         15 0.004166667  6.749526e-01 8.414137e-03   NA
#> 256         2         16 0.004166667  6.438426e-01 7.656361e-03   NA
#> 257         2         17 0.004166667 -6.497092e-01 7.796525e-03   NA
#> 258         2         18 0.004166667 -1.383356e-01 3.534524e-04   NA
#> 259         2         19 0.004166667 -2.102150e-01 8.161882e-04   NA
#> 260         2         20 0.004166667 -2.607482e-01 1.255757e-03   NA
#> 261         2         21 0.004166667 -4.270515e-01 3.368398e-03   NA
#> 262         2         22 0.004166667  8.608246e-01 1.368650e-02   NA
#> 263         2         23 0.004166667  1.175815e-01 2.553531e-04   NA
#> 264         2         24 0.004166667  6.966525e-01 8.963867e-03   NA
#> 265         2         25 0.004166667 -3.742416e-01 2.586825e-03   NA
#> 266         2         26 0.004166667 -4.330621e-01 3.463884e-03   NA
#> 267         2         27 0.004166667  9.042180e-01 1.510112e-02   NA
#> 268         2         28 0.004166667 -4.936971e-01 4.501779e-03   NA
#> 269         2         29 0.004166667  7.524683e-02 1.045778e-04   NA
#> 270         2         30 0.004166667  1.141820e-01 2.408010e-04   NA
#> 271         2         31 0.004166667 -2.202447e-01 8.959300e-04   NA
#> 272         2         32 0.004166667 -7.643148e-05 1.078965e-10   NA
#> 273         2         33 0.004166667 -7.168995e-02 9.492477e-05   NA
#> 274         2         34 0.004166667  7.524683e-02 1.045778e-04   NA
#> 275         2         35 0.004166667  1.093276e+00 2.207612e-02   NA
#> 276         2         36 0.004166667 -7.168995e-02 9.492477e-05   NA
#> 277         2         37 0.004166667 -5.597618e-01 5.787213e-03   NA
#> 278         2         38 0.004166667  6.749526e-01 8.414137e-03   NA
#> 279         2         39 0.004166667 -3.429930e-01 2.172869e-03   NA
#> 280         2         40 0.004166667 -5.990305e-01 6.627670e-03   NA
#> 281         2         41 0.004166667 -2.411795e-01 1.074345e-03   NA
#> 282         2         42 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 283         2         43 0.004166667 -5.273565e-03 5.136550e-07   NA
#> 284         2         44 0.004166667  2.884811e-01 1.537084e-03   NA
#> 285         2         45 0.004166667  1.251438e+00 2.892554e-02   NA
#> 286         2         46 0.004166667  1.065566e+00 2.097121e-02   NA
#> 287         2         47 0.004166667  8.885351e-01 1.458183e-02   NA
#> 288         2         48 0.004166667 -4.096387e-01 3.099309e-03   NA
#> 289         2         49 0.004166667 -4.813725e-01 4.279821e-03   NA
#> 290         2         50 0.004166667  2.646021e-01 1.293152e-03   NA
#> 291         2         51 0.004166667  3.034535e-01 1.700776e-03   NA
#> 292         2         52 0.004166667 -3.427798e-01 2.170168e-03   NA
#> 293         2         53 0.004166667  6.749526e-01 8.414137e-03   NA
#> 294         2         54 0.004166667 -1.106251e-01 2.260323e-04   NA
#> 295         2         55 0.004166667  2.394775e-01 1.059235e-03   NA
#> 296         2         56 0.004166667  2.583647e-02 1.232905e-05   NA
#> 297         2         57 0.004166667 -5.090830e-01 4.786744e-03   NA
#> 298         2         58 0.004166667 -4.659866e-01 4.010605e-03   NA
#> 299         2         59 0.004166667 -1.634350e-01 4.933478e-04   NA
#> 300         2         60 0.004166667  4.856812e-01 4.356779e-03   NA
#> 301         2         61 0.004166667  1.251438e+00 2.892554e-02   NA
#> 302         2         62 0.004166667  5.298945e-01 5.186111e-03   NA
#> 303         2         63 0.004166667  9.042180e-01 1.510112e-02   NA
#> 304         2         64 0.004166667  3.311640e-01 2.025579e-03   NA
#> 305         2         65 0.004166667  5.384911e-01 5.355746e-03   NA
#> 306         2         66 0.004166667 -3.429930e-01 2.172869e-03   NA
#> 307         2         67 0.004166667  3.195911e-01 1.886481e-03   NA
#> 308         2         68 0.004166667 -3.784062e-01 2.644718e-03   NA
#> 309         2         69 0.004166667 -2.436690e-01 1.096639e-03   NA
#> 310         2         70 0.004166667 -1.537215e-01 4.364479e-04   NA
#> 311         2         71 0.004166667  2.135060e-01 8.419440e-04   NA
#> 312         2         72 0.004166667  4.753633e-02 4.173634e-05   NA
#> 313         2         73 0.004166667 -3.533068e-01 2.305510e-03   NA
#> 314         2         74 0.004166667  1.669919e-01 5.150551e-04   NA
#> 315         2         75 0.004166667  3.034535e-01 1.700776e-03   NA
#> 316         2         76 0.004166667 -5.090830e-01 4.786744e-03   NA
#> 317         2         77 0.004166667 -4.355516e-01 3.503823e-03   NA
#> 318         2         78 0.004166667  2.249552e-02 9.346632e-06   NA
#> 319         2         79 0.004166667 -4.604378e-01 3.915659e-03   NA
#> 320         2         80 0.004166667  8.647149e-02 1.381048e-04   NA
#> 321         2         81 0.004166667 -2.100695e-01 8.150587e-04   NA
#> 322         2         82 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 323         2         83 0.004166667  6.940666e-01 8.897444e-03   NA
#> 324         2         84 0.004166667 -3.118647e-02 1.796368e-05   NA
#> 325         2         85 0.004166667  4.753633e-02 4.173634e-05   NA
#> 326         2         86 0.004166667 -2.361279e-01 1.029811e-03   NA
#> 327         2         87 0.004166667  1.452920e-01 3.898940e-04   NA
#> 328         2         88 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 329         2         89 0.004166667 -2.419754e-02 1.081447e-05   NA
#> 330         2         90 0.004166667 -7.537351e-02 1.049302e-04   NA
#> 331         2         91 0.004166667 -7.168995e-02 9.492477e-05   NA
#> 332         2         92 0.004166667  8.278793e-02 1.265893e-04   NA
#> 333         2         93 0.004166667 -1.953586e-01 7.049005e-04   NA
#> 334         2         94 0.004166667 -1.695660e-01 5.310562e-04   NA
#> 335         2         95 0.004166667 -6.267410e-01 7.255030e-03   NA
#> 336         2         96 0.004166667  1.175815e-01 2.553531e-04   NA
#> 337         2         97 0.004166667 -4.270515e-01 3.368398e-03   NA
#> 338         2         98 0.004166667  1.279148e+00 3.022071e-02   NA
#> 339         2         99 0.004166667  3.468469e-01 2.221972e-03   NA
#> 340         2        100 0.004166667 -4.061167e-01 3.046244e-03   NA
#> 341         2        101 0.004166667  7.524683e-02 1.045778e-04   NA
#> 342         2        102 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 343         2        103 0.004166667  3.311640e-01 2.025579e-03   NA
#> 344         2        104 0.004166667  2.799880e-01 1.447911e-03   NA
#> 345         2        105 0.004166667  5.036064e-02 4.684308e-05   NA
#> 346         2        106 0.004166667 -4.376625e-02 3.537868e-05   NA
#> 347         2        107 0.004166667  1.831296e-01 6.194123e-04   NA
#> 348         2        108 0.004166667 -8.160125e-01 1.229863e-02   NA
#> 349         2        109 0.004166667 -3.865480e-01 2.759750e-03   NA
#> 350         2        110 0.004166667  3.905367e-01 2.816999e-03   NA
#> 351         2        111 0.004166667  2.423018e-01 1.084367e-03   NA
#> 352         2        112 0.004166667  3.664156e-01 2.479767e-03   NA
#> 353         2        113 0.004166667  5.298945e-01 5.186111e-03   NA
#> 354         2        114 0.004166667 -7.365920e-01 1.002114e-02   NA
#> 355         2        115 0.004166667  2.210471e-01 9.024698e-04   NA
#> 356         2        116 0.004166667 -7.365920e-01 1.002114e-02   NA
#> 357         2        117 0.004166667  9.291042e-01 1.594380e-02   NA
#> 358         2        118 0.004166667 -2.177561e-01 8.757973e-04   NA
#> 359         2        119 0.004166667  1.452920e-01 3.898940e-04   NA
#> 360         2        120 0.004166667  2.117084e-01 8.278263e-04   NA
#> 361         2        121 0.004166667 -2.419754e-02 1.081447e-05   NA
#> 362         2        122 0.004166667  1.175815e-01 2.553531e-04   NA
#> 363         2        123 0.004166667 -1.893479e-01 6.621921e-04   NA
#> 364         2        124 0.004166667 -6.732551e-01 8.371867e-03   NA
#> 365         2        125 0.004166667 -1.893479e-01 6.621921e-04   NA
#> 366         2        126 0.004166667 -5.989101e-01 6.625007e-03   NA
#> 367         2        127 0.004166667 -4.003000e-01 2.959607e-03   NA
#> 368         2        128 0.004166667 -2.377800e-01 1.044272e-03   NA
#> 369         2        129 0.004166667  2.135060e-01 8.419440e-04   NA
#> 370         2        130 0.004166667  3.311640e-01 2.025579e-03   NA
#> 371         2        131 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 372         2        132 0.004166667 -4.970967e-01 4.563990e-03   NA
#> 373         2        133 0.004166667  3.034535e-01 1.700776e-03   NA
#> 374         2        134 0.004166667 -1.012864e-01 1.894809e-04   NA
#> 375         2        135 0.004166667 -4.096387e-01 3.099309e-03   NA
#> 376         2        136 0.004166667 -5.320513e-01 5.228414e-03   NA
#> 377         2        137 0.004166667  1.175815e-01 2.553531e-04   NA
#> 378         2        138 0.004166667  6.041191e-01 6.740749e-03   NA
#> 379         2        139 0.004166667  9.237867e-01 1.576182e-02   NA
#> 380         2        140 0.004166667 -7.260650e-01 9.736750e-03   NA
#> 381         2        141 0.004166667 -3.276071e-01 1.982301e-03   NA
#> 382         2        142 0.004166667  2.368916e-01 1.036483e-03   NA
#> 383         2        143 0.004166667 -6.962234e-01 8.952827e-03   NA
#> 384         2        144 0.004166667  2.444773e-02 1.103926e-05   NA
#> 385         2        145 0.004166667  7.026631e-01 9.119212e-03   NA
#> 386         2        146 0.004166667  1.554191e-01 4.461404e-04   NA
#> 387         2        147 0.004166667 -2.436690e-01 1.096639e-03   NA
#> 388         2        148 0.004166667  8.608246e-01 1.368650e-02   NA
#> 389         2        149 0.004166667  2.423018e-01 1.084367e-03   NA
#> 390         2        150 0.004166667  8.885351e-01 1.458183e-02   NA
#> 391         2        151 0.004166667  8.647149e-02 1.381048e-04   NA
#> 392         2        152 0.004166667 -4.376625e-02 3.537868e-05   NA
#> 393         2        153 0.004166667  6.300906e-01 7.332786e-03   NA
#> 394         2        154 0.004166667  4.824948e-01 4.299801e-03   NA
#> 395         2        155 0.004166667  1.279148e+00 3.022071e-02   NA
#> 396         2        156 0.004166667  1.303197e-01 3.136771e-04   NA
#> 397         2        157 0.004166667 -5.071651e-01 4.750745e-03   NA
#> 398         2        158 0.004166667  3.468469e-01 2.221972e-03   NA
#> 399         2        159 0.004166667 -7.650002e-01 1.080901e-02   NA
#> 400         2        160 0.004166667 -3.277274e-01 1.983758e-03   NA
#> 401         2        161 0.004166667  1.090090e+00 2.194763e-02   NA
#> 402         2        162 0.004166667 -1.825045e-01 6.151911e-04   NA
#> 403         2        163 0.004166667 -2.100695e-01 8.150587e-04   NA
#> 404         2        164 0.004166667 -4.327273e-01 3.458530e-03   NA
#> 405         2        165 0.004166667  1.065566e+00 2.097121e-02   NA
#> 406         2        166 0.004166667 -3.725895e-01 2.564036e-03   NA
#> 407         2        167 0.004166667 -3.802038e-01 2.669905e-03   NA
#> 408         2        168 0.004166667  8.647149e-02 1.381048e-04   NA
#> 409         2        169 0.004166667 -1.418555e-01 3.716681e-04   NA
#> 410         2        170 0.004166667 -4.659055e-02 4.009209e-05   NA
#> 411         2        171 0.004166667  1.279148e+00 3.022071e-02   NA
#> 412         2        172 0.004166667 -2.419754e-02 1.081447e-05   NA
#> 413         2        173 0.004166667 -4.345249e-01 3.487324e-03   NA
#> 414         2        174 0.004166667 -4.061167e-01 3.046244e-03   NA
#> 415         2        175 0.004166667 -3.277274e-01 1.983758e-03   NA
#> 416         2        176 0.004166667 -5.187965e-01 4.971152e-03   NA
#> 417         2        177 0.004166667 -4.813725e-01 4.279821e-03   NA
#> 418         2        178 0.004166667 -4.883615e-01 4.404999e-03   NA
#> 419         2        179 0.004166667 -4.606510e-01 3.919286e-03   NA
#> 420         2        180 0.004166667 -9.819822e-01 1.781026e-02   NA
#> 421         2        181 0.004166667  1.175815e-01 2.553531e-04   NA
#> 422         2        182 0.004166667 -3.277274e-01 1.983758e-03   NA
#> 423         2        183 0.004166667  8.219732e-01 1.247896e-02   NA
#> 424         2        184 0.004166667 -1.943318e-01 6.975108e-04   NA
#> 425         2        185 0.004166667  2.763407e-02 1.410433e-05   NA
#> 426         2        186 0.004166667 -4.211416e-02 3.275815e-05   NA
#> 427         2        187 0.004166667 -6.732551e-01 8.371867e-03   NA
#> 428         2        188 0.004166667  6.501681e-02 7.807543e-05   NA
#> 429         2        189 0.004166667  3.311640e-01 2.025579e-03   NA
#> 430         2        190 0.004166667 -3.329246e-01 2.047174e-03   NA
#> 431         2        191 0.004166667  1.143952e-01 2.417011e-04   NA
#> 432         2        192 0.004166667 -5.968993e-01 6.580595e-03   NA
#> 433         2        193 0.004166667 -4.327273e-01 3.458530e-03   NA
#> 434         2        194 0.004166667 -7.643148e-05 1.078965e-10   NA
#> 435         2        195 0.004166667 -4.547620e-01 3.819717e-03   NA
#> 436         2        196 0.004166667  7.243630e-01 9.691154e-03   NA
#> 437         2        197 0.004166667 -7.372897e-01 1.004013e-02   NA
#> 438         2        198 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 439         2        199 0.004166667 -3.819282e-01 2.694178e-03   NA
#> 440         2        200 0.004166667  4.579707e-01 3.873810e-03   NA
#> 441         2        201 0.004166667  5.354697e-02 5.295815e-05   NA
#> 442         2        202 0.004166667 -4.659055e-02 4.009209e-05   NA
#> 443         2        203 0.004166667  5.107806e-01 4.818720e-03   NA
#> 444         2        204 0.004166667 -4.096387e-01 3.099309e-03   NA
#> 445         2        205 0.004166667 -3.707035e-01 2.538145e-03   NA
#> 446         2        206 0.004166667 -1.537215e-01 4.364479e-04   NA
#> 447         2        207 0.004166667  1.857955e-01 6.375781e-04   NA
#> 448         2        208 0.004166667  2.135060e-01 8.419440e-04   NA
#> 449         2        209 0.004166667 -6.189340e-01 7.075412e-03   NA
#> 450         2        210 0.004166667 -7.168995e-02 9.492477e-05   NA
#> 451         2        211 0.004166667 -2.377800e-01 1.044272e-03   NA
#> 452         2        212 0.004166667 -5.702888e-01 6.006931e-03   NA
#> 453         2        213 0.004166667  6.966525e-01 8.963867e-03   NA
#> 454         2        214 0.004166667 -1.159426e-01 2.482842e-04   NA
#> 455         2        215 0.004166667  5.384911e-01 5.355746e-03   NA
#> 456         2        216 0.004166667  1.452920e-01 3.898940e-04   NA
#> 457         2        217 0.004166667 -4.019521e-01 2.984087e-03   NA
#> 458         2        218 0.004166667 -2.454666e-01 1.112878e-03   NA
#> 459         2        219 0.004166667  3.473016e-01 2.227802e-03   NA
#> 460         2        220 0.004166667  2.135060e-01 8.419440e-04   NA
#> 461         2        221 0.004166667  5.354697e-02 5.295815e-05   NA
#> 462         2        222 0.004166667 -3.553176e-01 2.331827e-03   NA
#> 463         2        223 0.004166667 -3.553176e-01 2.331827e-03   NA
#> 464         2        224 0.004166667  4.753633e-02 4.173634e-05   NA
#> 465         2        225 0.004166667 -1.614242e-01 4.812828e-04   NA
#> 466         2        226 0.004166667 -8.625266e-01 1.374067e-02   NA
#> 467         2        227 0.004166667 -7.487629e-02 1.035503e-04   NA
#> 468         2        228 0.004166667 -8.437230e-01 1.314809e-02   NA
#> 469         2        229 0.004166667  9.042180e-01 1.510112e-02   NA
#> 470         2        230 0.004166667 -2.419754e-02 1.081447e-05   NA
#> 471         2        231 0.004166667  4.753633e-02 4.173634e-05   NA
#> 472         2        232 0.004166667 -5.196100e-01 4.986755e-03   NA
#> 473         2        233 0.004166667  2.368916e-01 1.036483e-03   NA
#> 474         2        234 0.004166667  4.858944e-01 4.360605e-03   NA
#> 475         2        235 0.004166667  3.195911e-01 1.886481e-03   NA
#> 476         2        236 0.004166667 -4.813725e-01 4.279821e-03   NA
#> 477         2        237 0.004166667 -3.178936e-01 1.866494e-03   NA
#> 478         2        238 0.004166667  7.599858e-02 1.066778e-04   NA
#> 479         2        239 0.004166667  1.392814e-01 3.583019e-04   NA
#> 480         2        240 0.004166667 -2.607482e-01 1.255757e-03   NA
#>     cos2_selected above_average distance2_full distance_selected atypical
#> 1              NA         FALSE             NA        0.37215068    FALSE
#> 2              NA          TRUE             NA        1.12861472    FALSE
#> 3              NA          TRUE             NA        0.85455578    FALSE
#> 4              NA         FALSE             NA        1.06202220    FALSE
#> 5              NA         FALSE             NA        0.65573989    FALSE
#> 6              NA         FALSE             NA        0.49309946    FALSE
#> 7              NA          TRUE             NA        0.86637687    FALSE
#> 8              NA         FALSE             NA        0.44644304    FALSE
#> 9              NA         FALSE             NA        0.36073188    FALSE
#> 10             NA         FALSE             NA        0.57861325    FALSE
#> 11             NA         FALSE             NA        0.54059838    FALSE
#> 12             NA         FALSE             NA        0.77042404    FALSE
#> 13             NA          TRUE             NA        1.07161753    FALSE
#> 14             NA          TRUE             NA        0.65189675    FALSE
#> 15             NA         FALSE             NA        0.70109404    FALSE
#> 16             NA         FALSE             NA        0.65017708    FALSE
#> 17             NA          TRUE             NA        1.24396110    FALSE
#> 18             NA          TRUE             NA        1.07161753    FALSE
#> 19             NA         FALSE             NA        0.39093222    FALSE
#> 20             NA          TRUE             NA        1.00535593    FALSE
#> 21             NA          TRUE             NA        0.68898334    FALSE
#> 22             NA         FALSE             NA        0.91591408    FALSE
#> 23             NA         FALSE             NA        0.14438535    FALSE
#> 24             NA          TRUE             NA        1.06044760    FALSE
#> 25             NA         FALSE             NA        0.41034628    FALSE
#> 26             NA         FALSE             NA        0.57044842    FALSE
#> 27             NA          TRUE             NA        1.21868646    FALSE
#> 28             NA          TRUE             NA        1.08184684    FALSE
#> 29             NA          TRUE             NA        0.88691896    FALSE
#> 30             NA         FALSE             NA        0.33736467    FALSE
#> 31             NA          TRUE             NA        0.69901737    FALSE
#> 32             NA         FALSE             NA        0.03398408    FALSE
#> 33             NA         FALSE             NA        0.44644304    FALSE
#> 34             NA          TRUE             NA        0.88691896    FALSE
#> 35             NA         FALSE             NA        1.13025736    FALSE
#> 36             NA         FALSE             NA        0.44644304    FALSE
#> 37             NA          TRUE             NA        0.85093637    FALSE
#> 38             NA         FALSE             NA        0.70109404    FALSE
#> 39             NA         FALSE             NA        0.53664404    FALSE
#> 40             NA         FALSE             NA        0.72489328    FALSE
#> 41             NA         FALSE             NA        0.48213466    FALSE
#> 42             NA         FALSE             NA        0.22832664    FALSE
#> 43             NA         FALSE             NA        0.47689698    FALSE
#> 44             NA         FALSE             NA        0.28863697    FALSE
#> 45             NA         FALSE             NA        1.25908551     TRUE
#> 46             NA         FALSE             NA        1.06567658    FALSE
#> 47             NA         FALSE             NA        0.88859990    FALSE
#> 48             NA          TRUE             NA        1.16497084    FALSE
#> 49             NA         FALSE             NA        0.56219872    FALSE
#> 50             NA         FALSE             NA        0.45057665    FALSE
#> 51             NA         FALSE             NA        0.36732697    FALSE
#> 52             NA         FALSE             NA        0.54102801    FALSE
#> 53             NA         FALSE             NA        0.70109404    FALSE
#> 54             NA          TRUE             NA        0.76852987    FALSE
#> 55             NA          TRUE             NA        0.74384731    FALSE
#> 56             NA          TRUE             NA        0.57657238    FALSE
#> 57             NA         FALSE             NA        0.50921741    FALSE
#> 58             NA          TRUE             NA        0.80833786    FALSE
#> 59             NA         FALSE             NA        0.17137155    FALSE
#> 60             NA         FALSE             NA        0.58988619    FALSE
#> 61             NA         FALSE             NA        1.25908551     TRUE
#> 62             NA          TRUE             NA        0.74196916    FALSE
#> 63             NA          TRUE             NA        1.21868646    FALSE
#> 64             NA         FALSE             NA        0.34455783    FALSE
#> 65             NA         FALSE             NA        0.65573989    FALSE
#> 66             NA         FALSE             NA        0.53664404    FALSE
#> 67             NA         FALSE             NA        0.33192464    FALSE
#> 68             NA          TRUE             NA        1.15261935    FALSE
#> 69             NA         FALSE             NA        0.39287746    FALSE
#> 70             NA         FALSE             NA        0.19003027    FALSE
#> 71             NA         FALSE             NA        0.30152470    FALSE
#> 72             NA          TRUE             NA        1.18679841    FALSE
#> 73             NA         FALSE             NA        0.36173491    FALSE
#> 74             NA         FALSE             NA        0.42564898    FALSE
#> 75             NA         FALSE             NA        0.36732697    FALSE
#> 76             NA         FALSE             NA        0.50921741    FALSE
#> 77             NA         FALSE             NA        0.64859783    FALSE
#> 78             NA         FALSE             NA        0.48244826    FALSE
#> 79             NA          TRUE             NA        0.70688745    FALSE
#> 80             NA         FALSE             NA        0.08781981    FALSE
#> 81             NA         FALSE             NA        0.38141360    FALSE
#> 82             NA         FALSE             NA        0.22832664    FALSE
#> 83             NA         FALSE             NA        0.69483634    FALSE
#> 84             NA         FALSE             NA        0.13671396    FALSE
#> 85             NA          TRUE             NA        1.18679841    FALSE
#> 86             NA         FALSE             NA        0.36656035    FALSE
#> 87             NA         FALSE             NA        0.26225445    FALSE
#> 88             NA         FALSE             NA        0.22832664    FALSE
#> 89             NA         FALSE             NA        0.19665019    FALSE
#> 90             NA         FALSE             NA        0.49201934    FALSE
#> 91             NA         FALSE             NA        0.44644304    FALSE
#> 92             NA          TRUE             NA        0.91528326    FALSE
#> 93             NA         FALSE             NA        0.40393256    FALSE
#> 94             NA         FALSE             NA        0.16991026    FALSE
#> 95             NA         FALSE             NA        0.63565529    FALSE
#> 96             NA         FALSE             NA        0.14438535    FALSE
#> 97             NA          TRUE             NA        0.68898334    FALSE
#> 98             NA         FALSE             NA        1.28956278     TRUE
#> 99             NA          TRUE             NA        0.98594918    FALSE
#> 100            NA          TRUE             NA        0.88525907    FALSE
#> 101            NA          TRUE             NA        0.88691896    FALSE
#> 102            NA         FALSE             NA        0.22832664    FALSE
#> 103            NA         FALSE             NA        0.34455783    FALSE
#> 104            NA          TRUE             NA        0.64966355    FALSE
#> 105            NA         FALSE             NA        0.14244058    FALSE
#> 106            NA          TRUE             NA        0.74991154    FALSE
#> 107            NA         FALSE             NA        0.32970858    FALSE
#> 108            NA          TRUE             NA        1.03123260    FALSE
#> 109            NA         FALSE             NA        0.45140819    FALSE
#> 110            NA         FALSE             NA        0.44260390    FALSE
#> 111            NA          TRUE             NA        0.66086470    FALSE
#> 112            NA         FALSE             NA        0.52033911    FALSE
#> 113            NA          TRUE             NA        0.74196916    FALSE
#> 114            NA         FALSE             NA        0.74803357    FALSE
#> 115            NA         FALSE             NA        0.28831438    FALSE
#> 116            NA         FALSE             NA        0.74803357    FALSE
#> 117            NA         FALSE             NA        0.95036598    FALSE
#> 118            NA         FALSE             NA        0.37215068    FALSE
#> 119            NA         FALSE             NA        0.26225445    FALSE
#> 120            NA          TRUE             NA        0.73053711    FALSE
#> 121            NA         FALSE             NA        0.19665019    FALSE
#> 122            NA         FALSE             NA        0.14438535    FALSE
#> 123            NA          TRUE             NA        0.58965727    FALSE
#> 124            NA         FALSE             NA        0.83763405    FALSE
#> 125            NA          TRUE             NA        0.58965727    FALSE
#> 126            NA          TRUE             NA        0.82413355    FALSE
#> 127            NA         FALSE             NA        0.45032514    FALSE
#> 128            NA         FALSE             NA        0.23833295    FALSE
#> 129            NA         FALSE             NA        0.30152470    FALSE
#> 130            NA         FALSE             NA        0.34455783    FALSE
#> 131            NA         FALSE             NA        0.22832664    FALSE
#> 132            NA          TRUE             NA        0.74983458    FALSE
#> 133            NA         FALSE             NA        0.36732697    FALSE
#> 134            NA         FALSE             NA        0.15992757    FALSE
#> 135            NA          TRUE             NA        1.16497084    FALSE
#> 136            NA          TRUE             NA        1.08276690    FALSE
#> 137            NA         FALSE             NA        0.14438535    FALSE
#> 138            NA         FALSE             NA        0.71755775    FALSE
#> 139            NA         FALSE             NA        0.96065467    FALSE
#> 140            NA         FALSE             NA        0.75599753    FALSE
#> 141            NA          TRUE             NA        0.63007310    FALSE
#> 142            NA         FALSE             NA        0.24501652    FALSE
#> 143            NA         FALSE             NA        0.83246770    FALSE
#> 144            NA          TRUE             NA        0.74362005    FALSE
#> 145            NA         FALSE             NA        0.71160615    FALSE
#> 146            NA          TRUE             NA        0.59688798    FALSE
#> 147            NA         FALSE             NA        0.39287746    FALSE
#> 148            NA         FALSE             NA        0.91591408    FALSE
#> 149            NA          TRUE             NA        0.66086470    FALSE
#> 150            NA         FALSE             NA        0.88859990    FALSE
#> 151            NA         FALSE             NA        0.08781981    FALSE
#> 152            NA          TRUE             NA        0.74991154    FALSE
#> 153            NA          TRUE             NA        0.82332375    FALSE
#> 154            NA          TRUE             NA        0.88498875    FALSE
#> 155            NA         FALSE             NA        1.28956278     TRUE
#> 156            NA         FALSE             NA        0.45391410    FALSE
#> 157            NA         FALSE             NA        0.51252549    FALSE
#> 158            NA          TRUE             NA        0.98594918    FALSE
#> 159            NA          TRUE             NA        1.25156738    FALSE
#> 160            NA         FALSE             NA        0.54554096    FALSE
#> 161            NA          TRUE             NA        1.29218589     TRUE
#> 162            NA         FALSE             NA        0.18456137    FALSE
#> 163            NA         FALSE             NA        0.38141360    FALSE
#> 164            NA          TRUE             NA        0.94356626    FALSE
#> 165            NA         FALSE             NA        1.06567658    FALSE
#> 166            NA         FALSE             NA        0.38471883    FALSE
#> 167            NA         FALSE             NA        0.41922966    FALSE
#> 168            NA         FALSE             NA        0.08781981    FALSE
#> 169            NA         FALSE             NA        0.34358633    FALSE
#> 170            NA          TRUE             NA        0.57235299    FALSE
#> 171            NA         FALSE             NA        1.28956278     TRUE
#> 172            NA         FALSE             NA        0.19665019    FALSE
#> 173            NA         FALSE             NA        0.44071610    FALSE
#> 174            NA          TRUE             NA        0.88525907    FALSE
#> 175            NA         FALSE             NA        0.54554096    FALSE
#> 176            NA         FALSE             NA        0.52105613    FALSE
#> 177            NA         FALSE             NA        0.56219872    FALSE
#> 178            NA         FALSE             NA        0.53912398    FALSE
#> 179            NA          TRUE             NA        0.70259192    FALSE
#> 180            NA          TRUE             NA        1.24678416    FALSE
#> 181            NA         FALSE             NA        0.14438535    FALSE
#> 182            NA         FALSE             NA        0.54554096    FALSE
#> 183            NA         FALSE             NA        0.86176209    FALSE
#> 184            NA         FALSE             NA        0.20154480    FALSE
#> 185            NA         FALSE             NA        0.33724290    FALSE
#> 186            NA          TRUE             NA        1.01365762    FALSE
#> 187            NA         FALSE             NA        0.83763405    FALSE
#> 188            NA          TRUE             NA        0.55784987    FALSE
#> 189            NA         FALSE             NA        0.34455783    FALSE
#> 190            NA         FALSE             NA        0.34120679    FALSE
#> 191            NA         FALSE             NA        0.34295472    FALSE
#> 192            NA         FALSE             NA        0.69287388    FALSE
#> 193            NA          TRUE             NA        0.94356626    FALSE
#> 194            NA         FALSE             NA        0.03398408    FALSE
#> 195            NA         FALSE             NA        0.51352965    FALSE
#> 196            NA         FALSE             NA        0.87869156    FALSE
#> 197            NA          TRUE             NA        1.00872678    FALSE
#> 198            NA         FALSE             NA        0.22832664    FALSE
#> 199            NA          TRUE             NA        0.87608355    FALSE
#> 200            NA         FALSE             NA        0.45913361    FALSE
#> 201            NA         FALSE             NA        0.27905408    FALSE
#> 202            NA          TRUE             NA        0.57235299    FALSE
#> 203            NA          TRUE             NA        0.84752923    FALSE
#> 204            NA          TRUE             NA        1.16497084    FALSE
#> 205            NA         FALSE             NA        0.38685098    FALSE
#> 206            NA         FALSE             NA        0.19003027    FALSE
#> 207            NA         FALSE             NA        0.20610327    FALSE
#> 208            NA         FALSE             NA        0.30152470    FALSE
#> 209            NA         FALSE             NA        0.66681240    FALSE
#> 210            NA         FALSE             NA        0.44644304    FALSE
#> 211            NA         FALSE             NA        0.23833295    FALSE
#> 212            NA         FALSE             NA        0.64435985    FALSE
#> 213            NA          TRUE             NA        1.06044760    FALSE
#> 214            NA         FALSE             NA        0.31886754    FALSE
#> 215            NA         FALSE             NA        0.65573989    FALSE
#> 216            NA         FALSE             NA        0.26225445    FALSE
#> 217            NA         FALSE             NA        0.61876632    FALSE
#> 218            NA          TRUE             NA        0.65189675    FALSE
#> 219            NA         FALSE             NA        0.40714603    FALSE
#> 220            NA         FALSE             NA        0.30152470    FALSE
#> 221            NA         FALSE             NA        0.27905408    FALSE
#> 222            NA          TRUE             NA        0.91236312    FALSE
#> 223            NA          TRUE             NA        0.91236312    FALSE
#> 224            NA          TRUE             NA        1.18679841    FALSE
#> 225            NA          TRUE             NA        0.88132242    FALSE
#> 226            NA         FALSE             NA        0.86292108    FALSE
#> 227            NA          TRUE             NA        0.85105892    FALSE
#> 228            NA         FALSE             NA        0.90538194    FALSE
#> 229            NA          TRUE             NA        1.21868646    FALSE
#> 230            NA         FALSE             NA        0.19665019    FALSE
#> 231            NA          TRUE             NA        1.18679841    FALSE
#> 232            NA         FALSE             NA        0.62797952    FALSE
#> 233            NA         FALSE             NA        0.24501652    FALSE
#> 234            NA         FALSE             NA        0.59340560    FALSE
#> 235            NA         FALSE             NA        0.33192464    FALSE
#> 236            NA         FALSE             NA        0.56219872    FALSE
#> 237            NA          TRUE             NA        0.67757773    FALSE
#> 238            NA         FALSE             NA        0.19959542    FALSE
#> 239            NA          TRUE             NA        0.70749381    FALSE
#> 240            NA          TRUE             NA        1.00535593    FALSE
#> 241            NA         FALSE             NA        0.37215068    FALSE
#> 242            NA         FALSE             NA        1.12861472    FALSE
#> 243            NA          TRUE             NA        0.85455578    FALSE
#> 244            NA          TRUE             NA        1.06202220    FALSE
#> 245            NA          TRUE             NA        0.65573989    FALSE
#> 246            NA         FALSE             NA        0.49309946    FALSE
#> 247            NA          TRUE             NA        0.86637687    FALSE
#> 248            NA         FALSE             NA        0.44644304    FALSE
#> 249            NA         FALSE             NA        0.36073188    FALSE
#> 250            NA         FALSE             NA        0.57861325    FALSE
#> 251            NA          TRUE             NA        0.54059838    FALSE
#> 252            NA          TRUE             NA        0.77042404    FALSE
#> 253            NA         FALSE             NA        1.07161753    FALSE
#> 254            NA         FALSE             NA        0.65189675    FALSE
#> 255            NA          TRUE             NA        0.70109404    FALSE
#> 256            NA          TRUE             NA        0.65017708    FALSE
#> 257            NA          TRUE             NA        1.24396110    FALSE
#> 258            NA         FALSE             NA        1.07161753    FALSE
#> 259            NA         FALSE             NA        0.39093222    FALSE
#> 260            NA         FALSE             NA        1.00535593    FALSE
#> 261            NA         FALSE             NA        0.68898334    FALSE
#> 262            NA          TRUE             NA        0.91591408    FALSE
#> 263            NA         FALSE             NA        0.14438535    FALSE
#> 264            NA          TRUE             NA        1.06044760    FALSE
#> 265            NA         FALSE             NA        0.41034628    FALSE
#> 266            NA         FALSE             NA        0.57044842    FALSE
#> 267            NA          TRUE             NA        1.21868646    FALSE
#> 268            NA          TRUE             NA        1.08184684    FALSE
#> 269            NA         FALSE             NA        0.88691896    FALSE
#> 270            NA         FALSE             NA        0.33736467    FALSE
#> 271            NA         FALSE             NA        0.69901737    FALSE
#> 272            NA         FALSE             NA        0.03398408    FALSE
#> 273            NA         FALSE             NA        0.44644304    FALSE
#> 274            NA         FALSE             NA        0.88691896    FALSE
#> 275            NA          TRUE             NA        1.13025736    FALSE
#> 276            NA         FALSE             NA        0.44644304    FALSE
#> 277            NA          TRUE             NA        0.85093637    FALSE
#> 278            NA          TRUE             NA        0.70109404    FALSE
#> 279            NA         FALSE             NA        0.53664404    FALSE
#> 280            NA          TRUE             NA        0.72489328    FALSE
#> 281            NA         FALSE             NA        0.48213466    FALSE
#> 282            NA         FALSE             NA        0.22832664    FALSE
#> 283            NA         FALSE             NA        0.47689698    FALSE
#> 284            NA         FALSE             NA        0.28863697    FALSE
#> 285            NA          TRUE             NA        1.25908551     TRUE
#> 286            NA          TRUE             NA        1.06567658    FALSE
#> 287            NA          TRUE             NA        0.88859990    FALSE
#> 288            NA         FALSE             NA        1.16497084    FALSE
#> 289            NA          TRUE             NA        0.56219872    FALSE
#> 290            NA         FALSE             NA        0.45057665    FALSE
#> 291            NA         FALSE             NA        0.36732697    FALSE
#> 292            NA         FALSE             NA        0.54102801    FALSE
#> 293            NA          TRUE             NA        0.70109404    FALSE
#> 294            NA         FALSE             NA        0.76852987    FALSE
#> 295            NA         FALSE             NA        0.74384731    FALSE
#> 296            NA         FALSE             NA        0.57657238    FALSE
#> 297            NA          TRUE             NA        0.50921741    FALSE
#> 298            NA         FALSE             NA        0.80833786    FALSE
#> 299            NA         FALSE             NA        0.17137155    FALSE
#> 300            NA          TRUE             NA        0.58988619    FALSE
#> 301            NA          TRUE             NA        1.25908551     TRUE
#> 302            NA          TRUE             NA        0.74196916    FALSE
#> 303            NA          TRUE             NA        1.21868646    FALSE
#> 304            NA         FALSE             NA        0.34455783    FALSE
#> 305            NA          TRUE             NA        0.65573989    FALSE
#> 306            NA         FALSE             NA        0.53664404    FALSE
#> 307            NA         FALSE             NA        0.33192464    FALSE
#> 308            NA         FALSE             NA        1.15261935    FALSE
#> 309            NA         FALSE             NA        0.39287746    FALSE
#> 310            NA         FALSE             NA        0.19003027    FALSE
#> 311            NA         FALSE             NA        0.30152470    FALSE
#> 312            NA         FALSE             NA        1.18679841    FALSE
#> 313            NA         FALSE             NA        0.36173491    FALSE
#> 314            NA         FALSE             NA        0.42564898    FALSE
#> 315            NA         FALSE             NA        0.36732697    FALSE
#> 316            NA          TRUE             NA        0.50921741    FALSE
#> 317            NA         FALSE             NA        0.64859783    FALSE
#> 318            NA         FALSE             NA        0.48244826    FALSE
#> 319            NA         FALSE             NA        0.70688745    FALSE
#> 320            NA         FALSE             NA        0.08781981    FALSE
#> 321            NA         FALSE             NA        0.38141360    FALSE
#> 322            NA         FALSE             NA        0.22832664    FALSE
#> 323            NA          TRUE             NA        0.69483634    FALSE
#> 324            NA         FALSE             NA        0.13671396    FALSE
#> 325            NA         FALSE             NA        1.18679841    FALSE
#> 326            NA         FALSE             NA        0.36656035    FALSE
#> 327            NA         FALSE             NA        0.26225445    FALSE
#> 328            NA         FALSE             NA        0.22832664    FALSE
#> 329            NA         FALSE             NA        0.19665019    FALSE
#> 330            NA         FALSE             NA        0.49201934    FALSE
#> 331            NA         FALSE             NA        0.44644304    FALSE
#> 332            NA         FALSE             NA        0.91528326    FALSE
#> 333            NA         FALSE             NA        0.40393256    FALSE
#> 334            NA         FALSE             NA        0.16991026    FALSE
#> 335            NA          TRUE             NA        0.63565529    FALSE
#> 336            NA         FALSE             NA        0.14438535    FALSE
#> 337            NA         FALSE             NA        0.68898334    FALSE
#> 338            NA          TRUE             NA        1.28956278     TRUE
#> 339            NA         FALSE             NA        0.98594918    FALSE
#> 340            NA         FALSE             NA        0.88525907    FALSE
#> 341            NA         FALSE             NA        0.88691896    FALSE
#> 342            NA         FALSE             NA        0.22832664    FALSE
#> 343            NA         FALSE             NA        0.34455783    FALSE
#> 344            NA         FALSE             NA        0.64966355    FALSE
#> 345            NA         FALSE             NA        0.14244058    FALSE
#> 346            NA         FALSE             NA        0.74991154    FALSE
#> 347            NA         FALSE             NA        0.32970858    FALSE
#> 348            NA          TRUE             NA        1.03123260    FALSE
#> 349            NA         FALSE             NA        0.45140819    FALSE
#> 350            NA         FALSE             NA        0.44260390    FALSE
#> 351            NA         FALSE             NA        0.66086470    FALSE
#> 352            NA         FALSE             NA        0.52033911    FALSE
#> 353            NA          TRUE             NA        0.74196916    FALSE
#> 354            NA          TRUE             NA        0.74803357    FALSE
#> 355            NA         FALSE             NA        0.28831438    FALSE
#> 356            NA          TRUE             NA        0.74803357    FALSE
#> 357            NA          TRUE             NA        0.95036598    FALSE
#> 358            NA         FALSE             NA        0.37215068    FALSE
#> 359            NA         FALSE             NA        0.26225445    FALSE
#> 360            NA         FALSE             NA        0.73053711    FALSE
#> 361            NA         FALSE             NA        0.19665019    FALSE
#> 362            NA         FALSE             NA        0.14438535    FALSE
#> 363            NA         FALSE             NA        0.58965727    FALSE
#> 364            NA          TRUE             NA        0.83763405    FALSE
#> 365            NA         FALSE             NA        0.58965727    FALSE
#> 366            NA          TRUE             NA        0.82413355    FALSE
#> 367            NA         FALSE             NA        0.45032514    FALSE
#> 368            NA         FALSE             NA        0.23833295    FALSE
#> 369            NA         FALSE             NA        0.30152470    FALSE
#> 370            NA         FALSE             NA        0.34455783    FALSE
#> 371            NA         FALSE             NA        0.22832664    FALSE
#> 372            NA          TRUE             NA        0.74983458    FALSE
#> 373            NA         FALSE             NA        0.36732697    FALSE
#> 374            NA         FALSE             NA        0.15992757    FALSE
#> 375            NA         FALSE             NA        1.16497084    FALSE
#> 376            NA          TRUE             NA        1.08276690    FALSE
#> 377            NA         FALSE             NA        0.14438535    FALSE
#> 378            NA          TRUE             NA        0.71755775    FALSE
#> 379            NA          TRUE             NA        0.96065467    FALSE
#> 380            NA          TRUE             NA        0.75599753    FALSE
#> 381            NA         FALSE             NA        0.63007310    FALSE
#> 382            NA         FALSE             NA        0.24501652    FALSE
#> 383            NA          TRUE             NA        0.83246770    FALSE
#> 384            NA         FALSE             NA        0.74362005    FALSE
#> 385            NA          TRUE             NA        0.71160615    FALSE
#> 386            NA         FALSE             NA        0.59688798    FALSE
#> 387            NA         FALSE             NA        0.39287746    FALSE
#> 388            NA          TRUE             NA        0.91591408    FALSE
#> 389            NA         FALSE             NA        0.66086470    FALSE
#> 390            NA          TRUE             NA        0.88859990    FALSE
#> 391            NA         FALSE             NA        0.08781981    FALSE
#> 392            NA         FALSE             NA        0.74991154    FALSE
#> 393            NA          TRUE             NA        0.82332375    FALSE
#> 394            NA          TRUE             NA        0.88498875    FALSE
#> 395            NA          TRUE             NA        1.28956278     TRUE
#> 396            NA         FALSE             NA        0.45391410    FALSE
#> 397            NA          TRUE             NA        0.51252549    FALSE
#> 398            NA         FALSE             NA        0.98594918    FALSE
#> 399            NA          TRUE             NA        1.25156738    FALSE
#> 400            NA         FALSE             NA        0.54554096    FALSE
#> 401            NA          TRUE             NA        1.29218589     TRUE
#> 402            NA         FALSE             NA        0.18456137    FALSE
#> 403            NA         FALSE             NA        0.38141360    FALSE
#> 404            NA         FALSE             NA        0.94356626    FALSE
#> 405            NA          TRUE             NA        1.06567658    FALSE
#> 406            NA         FALSE             NA        0.38471883    FALSE
#> 407            NA         FALSE             NA        0.41922966    FALSE
#> 408            NA         FALSE             NA        0.08781981    FALSE
#> 409            NA         FALSE             NA        0.34358633    FALSE
#> 410            NA         FALSE             NA        0.57235299    FALSE
#> 411            NA          TRUE             NA        1.28956278     TRUE
#> 412            NA         FALSE             NA        0.19665019    FALSE
#> 413            NA         FALSE             NA        0.44071610    FALSE
#> 414            NA         FALSE             NA        0.88525907    FALSE
#> 415            NA         FALSE             NA        0.54554096    FALSE
#> 416            NA          TRUE             NA        0.52105613    FALSE
#> 417            NA          TRUE             NA        0.56219872    FALSE
#> 418            NA          TRUE             NA        0.53912398    FALSE
#> 419            NA         FALSE             NA        0.70259192    FALSE
#> 420            NA          TRUE             NA        1.24678416    FALSE
#> 421            NA         FALSE             NA        0.14438535    FALSE
#> 422            NA         FALSE             NA        0.54554096    FALSE
#> 423            NA          TRUE             NA        0.86176209    FALSE
#> 424            NA         FALSE             NA        0.20154480    FALSE
#> 425            NA         FALSE             NA        0.33724290    FALSE
#> 426            NA         FALSE             NA        1.01365762    FALSE
#> 427            NA          TRUE             NA        0.83763405    FALSE
#> 428            NA         FALSE             NA        0.55784987    FALSE
#> 429            NA         FALSE             NA        0.34455783    FALSE
#> 430            NA         FALSE             NA        0.34120679    FALSE
#> 431            NA         FALSE             NA        0.34295472    FALSE
#> 432            NA          TRUE             NA        0.69287388    FALSE
#> 433            NA         FALSE             NA        0.94356626    FALSE
#> 434            NA         FALSE             NA        0.03398408    FALSE
#> 435            NA         FALSE             NA        0.51352965    FALSE
#> 436            NA          TRUE             NA        0.87869156    FALSE
#> 437            NA          TRUE             NA        1.00872678    FALSE
#> 438            NA         FALSE             NA        0.22832664    FALSE
#> 439            NA         FALSE             NA        0.87608355    FALSE
#> 440            NA         FALSE             NA        0.45913361    FALSE
#> 441            NA         FALSE             NA        0.27905408    FALSE
#> 442            NA         FALSE             NA        0.57235299    FALSE
#> 443            NA          TRUE             NA        0.84752923    FALSE
#> 444            NA         FALSE             NA        1.16497084    FALSE
#> 445            NA         FALSE             NA        0.38685098    FALSE
#> 446            NA         FALSE             NA        0.19003027    FALSE
#> 447            NA         FALSE             NA        0.20610327    FALSE
#> 448            NA         FALSE             NA        0.30152470    FALSE
#> 449            NA          TRUE             NA        0.66681240    FALSE
#> 450            NA         FALSE             NA        0.44644304    FALSE
#> 451            NA         FALSE             NA        0.23833295    FALSE
#> 452            NA          TRUE             NA        0.64435985    FALSE
#> 453            NA          TRUE             NA        1.06044760    FALSE
#> 454            NA         FALSE             NA        0.31886754    FALSE
#> 455            NA          TRUE             NA        0.65573989    FALSE
#> 456            NA         FALSE             NA        0.26225445    FALSE
#> 457            NA         FALSE             NA        0.61876632    FALSE
#> 458            NA         FALSE             NA        0.65189675    FALSE
#> 459            NA         FALSE             NA        0.40714603    FALSE
#> 460            NA         FALSE             NA        0.30152470    FALSE
#> 461            NA         FALSE             NA        0.27905408    FALSE
#> 462            NA         FALSE             NA        0.91236312    FALSE
#> 463            NA         FALSE             NA        0.91236312    FALSE
#> 464            NA         FALSE             NA        1.18679841    FALSE
#> 465            NA         FALSE             NA        0.88132242    FALSE
#> 466            NA          TRUE             NA        0.86292108    FALSE
#> 467            NA         FALSE             NA        0.85105892    FALSE
#> 468            NA          TRUE             NA        0.90538194    FALSE
#> 469            NA          TRUE             NA        1.21868646    FALSE
#> 470            NA         FALSE             NA        0.19665019    FALSE
#> 471            NA         FALSE             NA        1.18679841    FALSE
#> 472            NA          TRUE             NA        0.62797952    FALSE
#> 473            NA         FALSE             NA        0.24501652    FALSE
#> 474            NA          TRUE             NA        0.59340560    FALSE
#> 475            NA         FALSE             NA        0.33192464    FALSE
#> 476            NA          TRUE             NA        0.56219872    FALSE
#> 477            NA         FALSE             NA        0.67757773    FALSE
#> 478            NA         FALSE             NA        0.19959542    FALSE
#> 479            NA         FALSE             NA        0.70749381    FALSE
#> 480            NA         FALSE             NA        1.00535593    FALSE
#> 
#> $variable_contrib
#>                  Dim1        Dim2
#> region     0.01672236 0.192477187
#> farm_size  0.21121170 0.148998828
#> extension  0.27415514 0.387154464
#> adoption   0.13596828 0.001143809
#> soil_test  0.29841325 0.033960115
#> irrigation 0.06352927 0.236265598
#> 
#> $eta2
#>                  Dim1        Dim2
#> region     0.02605797 0.260529129
#> farm_size  0.32912514 0.201678627
#> extension  0.42720811 0.524036208
#> adoption   0.21187547 0.001548212
#> soil_test  0.46500882 0.045967002
#> irrigation 0.09899585 0.319799304
#> 
#> $v_test
#>                              Dim1       Dim2
#> region:Coastal zone     0.5771117 -7.1141116
#> region:Highland         1.7735774  0.7839243
#> region:Interior        -2.4360230  6.1796537
#> farm_size:small        -5.9205786  6.5224868
#> farm_size:medium       -0.5000713 -6.2884427
#> farm_size:large         8.6230327 -1.0038569
#> extension:cooperative   5.4462208 -4.4764334
#> extension:none         -9.4850458 -3.6297311
#> extension:private      -0.2381596 10.9942412
#> extension:public        3.4236305 -2.3559334
#> adoption:no            -7.1160549 -0.6082949
#> adoption:yes            7.1160549  0.6082949
#> soil_test:no          -10.5421586 -3.3145307
#> soil_test:yes          10.5421586  3.3145307
#> irrigation:drip         1.7492994  7.7063177
#> irrigation:rainfed     -4.8073579 -0.2536412
#> irrigation:sprinkler    3.8506922 -6.1562015
#> 
#> $individual_contrib
#>             Dim1         Dim2
#> 1   1.461209e-03 8.757973e-04
#> 2   1.891543e-02 1.750134e-03
#> 3   6.955740e-03 5.480154e-03
#> 4   3.485541e-03 1.681927e-02
#> 5   2.246435e-03 5.355746e-03
#> 6   3.652996e-03 2.854094e-04
#> 7   4.217973e-03 9.007720e-03
#> 8   3.115182e-03 9.492477e-05
#> 9   8.264135e-05 2.308293e-03
#> 10  2.588815e-03 3.203228e-03
#> 11  1.279069e-04 5.250495e-03
#> 12  1.164609e-03 9.622084e-03
#> 13  1.811667e-02 3.534524e-04
#> 14  5.851284e-03 1.112878e-03
#> 15  5.771105e-04 8.414137e-03
#> 16  1.315068e-04 7.656361e-03
#> 17  1.805393e-02 7.796525e-03
#> 18  1.811667e-02 3.534524e-04
#> 19  1.742919e-03 8.161882e-04
#> 20  1.512495e-02 1.255757e-03
#> 21  4.689894e-03 3.368398e-03
#> 22  1.570324e-03 1.368650e-02
#> 23  1.126523e-04 2.553531e-04
#> 24  1.025534e-02 8.963867e-03
#> 25  4.544671e-04 2.586825e-03
#> 26  2.211884e-03 3.463884e-03
#> 27  1.071037e-02 1.510112e-02
#> 28  1.486673e-02 4.501779e-03
#> 29  1.252932e-02 1.045778e-04
#> 30  1.616814e-03 2.408010e-04
#> 31  7.060990e-03 8.959300e-04
#> 32  1.852874e-05 1.078965e-10
#> 33  3.115182e-03 9.492477e-05
#> 34  1.252932e-02 1.045778e-04
#> 35  1.319230e-03 2.207612e-02
#> 36  3.115182e-03 9.492477e-05
#> 37  6.589986e-03 5.787213e-03
#> 38  5.771105e-04 8.414137e-03
#> 39  2.732878e-03 2.172869e-03
#> 40  2.673359e-03 6.627670e-03
#> 41  2.796148e-03 1.074345e-03
#> 42  5.816425e-04 2.932784e-04
#> 43  3.648320e-03 5.136550e-07
#> 44  1.443231e-06 1.537084e-03
#> 45  3.080341e-04 2.892554e-02
#> 46  3.789688e-06 2.097121e-02
#> 47  1.847949e-06 1.458183e-02
#> 48  1.908129e-02 3.099309e-03
#> 49  1.353228e-03 4.279821e-03
#> 50  2.133856e-03 1.293152e-03
#> 51  6.873817e-04 1.700776e-03
#> 52  2.811021e-03 2.170168e-03
#> 53  5.771105e-04 8.414137e-03
#> 54  9.279517e-03 2.260323e-04
#> 55  7.956883e-03 1.059235e-03
#> 56  5.322696e-03 1.232905e-05
#> 57  2.195338e-06 4.786744e-03
#> 58  6.999207e-03 4.010605e-03
#> 59  4.263069e-05 4.933478e-04
#> 60  1.798139e-03 4.356779e-03
#> 61  3.080341e-04 2.892554e-02
#> 62  4.327392e-03 5.186111e-03
#> 63  1.071037e-02 1.510112e-02
#> 64  1.452014e-04 2.025579e-03
#> 65  2.246435e-03 5.355746e-03
#> 66  2.732878e-03 2.172869e-03
#> 67  1.289164e-04 1.886481e-03
#> 68  1.901691e-02 2.644718e-03
#> 69  1.523774e-03 1.096639e-03
#> 70  2.002410e-04 4.364479e-04
#> 71  7.272856e-04 8.419440e-04
#> 72  2.256075e-02 4.173634e-05
#> 73  9.668496e-05 2.305510e-03
#> 74  2.459308e-03 5.150551e-04
#> 75  6.873817e-04 1.700776e-03
#> 76  2.195338e-06 4.786744e-03
#> 77  3.705612e-03 3.503823e-03
#> 78  3.726088e-03 9.346632e-06
#> 79  4.615482e-03 3.915659e-03
#> 80  3.770216e-06 1.381048e-04
#> 81  1.625955e-03 8.150587e-04
#> 82  5.816425e-04 2.932784e-04
#> 83  1.715247e-05 8.897444e-03
#> 84  2.842591e-04 1.796368e-05
#> 85  2.256075e-02 4.173634e-05
#> 86  1.261175e-03 1.029811e-03
#> 87  7.647516e-04 3.898940e-04
#> 88  5.816425e-04 2.932784e-04
#> 89  6.110260e-04 1.081447e-05
#> 90  3.792694e-03 1.049302e-04
#> 91  3.115182e-03 9.492477e-05
#> 92  1.333031e-02 1.265893e-04
#> 93  2.005372e-03 7.049005e-04
#> 94  1.874984e-06 5.310562e-04
#> 95  1.805425e-04 7.255030e-03
#> 96  1.126523e-04 2.553531e-04
#> 97  4.689894e-03 3.368398e-03
#> 98  4.291949e-04 3.022071e-02
#> 99  1.366567e-02 2.221972e-03
#> 100 9.926911e-03 3.046244e-03
#> 101 1.252932e-02 1.045778e-04
#> 102 5.816425e-04 2.932784e-04
#> 103 1.452014e-04 2.025579e-03
#> 104 5.513633e-03 1.447911e-03
#> 105 2.848208e-04 4.684308e-05
#> 106 8.991564e-03 3.537868e-05
#> 107 1.206005e-03 6.194123e-04
#> 108 6.378291e-03 1.229863e-02
#> 109 8.719601e-04 2.759750e-03
#> 110 6.959526e-04 2.816999e-03
#> 111 6.064925e-03 1.084367e-03
#> 112 2.189805e-03 2.479767e-03
#> 113 4.327392e-03 5.186111e-03
#> 114 2.725208e-04 1.002114e-02
#> 115 5.497014e-04 9.024698e-04
#> 116 2.725208e-04 1.002114e-02
#> 117 6.411103e-04 1.594380e-02
#> 118 1.461209e-03 8.757973e-04
#> 119 7.647516e-04 3.898940e-04
#> 120 7.843050e-03 8.278263e-04
#> 121 6.110260e-04 1.081447e-05
#> 122 1.126523e-04 2.553531e-04
#> 123 5.003029e-03 6.621921e-04
#> 124 3.984517e-03 8.371867e-03
#> 125 5.003029e-03 6.621921e-04
#> 126 5.141960e-03 6.625007e-03
#> 127 6.826901e-04 2.959607e-03
#> 128 4.223889e-06 1.044272e-03
#> 129 7.272856e-04 8.419440e-04
#> 130 1.452014e-04 2.025579e-03
#> 131 5.816425e-04 2.932784e-04
#> 132 5.056032e-03 4.563990e-03
#> 133 6.873817e-04 1.700776e-03
#> 134 2.457513e-04 1.894809e-04
#> 135 1.908129e-02 3.099309e-03
#> 136 1.426750e-02 5.228414e-03
#> 137 1.126523e-04 2.553531e-04
#> 138 2.405377e-03 6.740749e-03
#> 139 1.114625e-03 1.576182e-02
#> 140 7.117159e-04 9.736750e-03
#> 141 4.647228e-03 1.982301e-03
#> 142 6.281763e-05 1.036483e-03
#> 143 3.341451e-03 8.952827e-03
#> 144 8.861953e-03 1.103926e-05
#> 145 2.029142e-04 9.119212e-03
#> 146 5.328343e-03 4.461404e-04
#> 147 1.523774e-03 1.096639e-03
#> 148 1.570324e-03 1.368650e-02
#> 149 6.064925e-03 1.084367e-03
#> 150 1.847949e-06 1.458183e-02
#> 151 3.770216e-06 1.381048e-04
#> 152 8.991564e-03 3.537868e-05
#> 153 4.505759e-03 7.332786e-03
#> 154 8.830359e-03 4.299801e-03
#> 155 4.291949e-04 3.022071e-02
#> 156 3.033085e-03 3.136771e-04
#> 157 8.769251e-05 4.750745e-03
#> 158 1.366567e-02 2.221972e-03
#> 159 1.574173e-02 1.080901e-02
#> 160 3.051613e-03 1.983758e-03
#> 161 7.724078e-03 2.194763e-02
#> 162 1.211295e-05 6.151911e-04
#> 163 1.625955e-03 8.150587e-04
#> 164 1.127956e-02 3.458530e-03
#> 165 3.789688e-06 2.097121e-02
#> 166 1.473694e-04 2.564036e-03
#> 167 5.005321e-04 2.669905e-03
#> 168 3.770216e-06 1.381048e-04
#> 169 1.571109e-03 3.716681e-04
#> 170 5.220805e-03 4.009209e-05
#> 171 4.291949e-04 3.022071e-02
#> 172 6.110260e-04 1.081447e-05
#> 173 8.693647e-05 3.487324e-03
#> 174 9.926911e-03 3.046244e-03
#> 175 3.051613e-03 1.983758e-03
#> 176 3.769677e-05 4.971152e-03
#> 177 1.353228e-03 4.279821e-03
#> 178 8.367884e-04 4.404999e-03
#> 179 4.515197e-03 3.919286e-03
#> 180 9.468534e-03 1.781026e-02
#> 181 1.126523e-04 2.553531e-04
#> 182 3.051613e-03 1.983758e-03
#> 183 1.074812e-03 1.247896e-02
#> 184 4.581105e-05 6.975108e-04
#> 185 1.812411e-03 1.410433e-05
#> 186 1.645619e-02 3.275815e-05
#> 187 3.984517e-03 8.371867e-03
#> 188 4.924837e-03 7.807543e-05
#> 189 1.452014e-04 2.025579e-03
#> 190 8.957523e-05 2.047174e-03
#> 191 1.677046e-03 2.417011e-04
#> 192 1.985941e-03 6.580595e-03
#> 193 1.127956e-02 3.458530e-03
#> 194 1.852874e-05 1.078965e-10
#> 195 9.129390e-04 3.819717e-03
#> 196 3.969095e-03 9.691154e-03
#> 197 7.603516e-03 1.004013e-02
#> 198 5.816425e-04 2.932784e-04
#> 199 9.973444e-03 2.694178e-03
#> 200 1.711102e-05 3.873810e-03
#> 201 1.203319e-03 5.295815e-05
#> 202 5.220805e-03 4.009209e-05
#> 203 7.338404e-03 4.818720e-03
#> 204 1.908129e-02 3.099309e-03
#> 205 1.962525e-04 2.538145e-03
#> 206 2.002410e-04 4.364479e-04
#> 207 1.276829e-04 6.375781e-04
#> 208 7.272856e-04 8.419440e-04
#> 209 9.876238e-04 7.075412e-03
#> 210 3.115182e-03 9.492477e-05
#> 211 4.223889e-06 1.044272e-03
#> 212 1.443432e-03 6.006931e-03
#> 213 1.025534e-02 8.963867e-03
#> 214 1.415572e-03 2.482842e-04
#> 215 2.246435e-03 5.355746e-03
#> 216 7.647516e-04 3.898940e-04
#> 217 3.550510e-03 2.984087e-03
#> 218 5.851284e-03 1.112878e-03
#> 219 7.243517e-04 2.227802e-03
#> 220 7.272856e-04 8.419440e-04
#> 221 1.203319e-03 5.295815e-05
#> 222 1.132915e-02 2.331827e-03
#> 223 1.132915e-02 2.331827e-03
#> 224 2.256075e-02 4.173634e-05
#> 225 1.204334e-02 4.812828e-04
#> 226 1.092011e-05 1.374067e-02
#> 227 1.153032e-02 1.035503e-04
#> 228 1.730251e-03 1.314809e-02
#> 229 1.071037e-02 1.510112e-02
#> 230 6.110260e-04 1.081447e-05
#> 231 2.256075e-02 4.173634e-05
#> 232 1.995219e-03 4.986755e-03
#> 233 6.281763e-05 1.036483e-03
#> 234 1.861628e-03 4.360605e-03
#> 235 1.289164e-04 1.886481e-03
#> 236 1.353228e-03 4.279821e-03
#> 237 5.744430e-03 1.866494e-03
#> 238 5.464797e-04 1.066778e-04
#> 239 7.719262e-03 3.583019e-04
#> 240 1.512495e-02 1.255757e-03
#> 
#> $individual_cos2
#>     Dim1 Dim2
#> 1     NA   NA
#> 2     NA   NA
#> 3     NA   NA
#> 4     NA   NA
#> 5     NA   NA
#> 6     NA   NA
#> 7     NA   NA
#> 8     NA   NA
#> 9     NA   NA
#> 10    NA   NA
#> 11    NA   NA
#> 12    NA   NA
#> 13    NA   NA
#> 14    NA   NA
#> 15    NA   NA
#> 16    NA   NA
#> 17    NA   NA
#> 18    NA   NA
#> 19    NA   NA
#> 20    NA   NA
#> 21    NA   NA
#> 22    NA   NA
#> 23    NA   NA
#> 24    NA   NA
#> 25    NA   NA
#> 26    NA   NA
#> 27    NA   NA
#> 28    NA   NA
#> 29    NA   NA
#> 30    NA   NA
#> 31    NA   NA
#> 32    NA   NA
#> 33    NA   NA
#> 34    NA   NA
#> 35    NA   NA
#> 36    NA   NA
#> 37    NA   NA
#> 38    NA   NA
#> 39    NA   NA
#> 40    NA   NA
#> 41    NA   NA
#> 42    NA   NA
#> 43    NA   NA
#> 44    NA   NA
#> 45    NA   NA
#> 46    NA   NA
#> 47    NA   NA
#> 48    NA   NA
#> 49    NA   NA
#> 50    NA   NA
#> 51    NA   NA
#> 52    NA   NA
#> 53    NA   NA
#> 54    NA   NA
#> 55    NA   NA
#> 56    NA   NA
#> 57    NA   NA
#> 58    NA   NA
#> 59    NA   NA
#> 60    NA   NA
#> 61    NA   NA
#> 62    NA   NA
#> 63    NA   NA
#> 64    NA   NA
#> 65    NA   NA
#> 66    NA   NA
#> 67    NA   NA
#> 68    NA   NA
#> 69    NA   NA
#> 70    NA   NA
#> 71    NA   NA
#> 72    NA   NA
#> 73    NA   NA
#> 74    NA   NA
#> 75    NA   NA
#> 76    NA   NA
#> 77    NA   NA
#> 78    NA   NA
#> 79    NA   NA
#> 80    NA   NA
#> 81    NA   NA
#> 82    NA   NA
#> 83    NA   NA
#> 84    NA   NA
#> 85    NA   NA
#> 86    NA   NA
#> 87    NA   NA
#> 88    NA   NA
#> 89    NA   NA
#> 90    NA   NA
#> 91    NA   NA
#> 92    NA   NA
#> 93    NA   NA
#> 94    NA   NA
#> 95    NA   NA
#> 96    NA   NA
#> 97    NA   NA
#> 98    NA   NA
#> 99    NA   NA
#> 100   NA   NA
#> 101   NA   NA
#> 102   NA   NA
#> 103   NA   NA
#> 104   NA   NA
#> 105   NA   NA
#> 106   NA   NA
#> 107   NA   NA
#> 108   NA   NA
#> 109   NA   NA
#> 110   NA   NA
#> 111   NA   NA
#> 112   NA   NA
#> 113   NA   NA
#> 114   NA   NA
#> 115   NA   NA
#> 116   NA   NA
#> 117   NA   NA
#> 118   NA   NA
#> 119   NA   NA
#> 120   NA   NA
#> 121   NA   NA
#> 122   NA   NA
#> 123   NA   NA
#> 124   NA   NA
#> 125   NA   NA
#> 126   NA   NA
#> 127   NA   NA
#> 128   NA   NA
#> 129   NA   NA
#> 130   NA   NA
#> 131   NA   NA
#> 132   NA   NA
#> 133   NA   NA
#> 134   NA   NA
#> 135   NA   NA
#> 136   NA   NA
#> 137   NA   NA
#> 138   NA   NA
#> 139   NA   NA
#> 140   NA   NA
#> 141   NA   NA
#> 142   NA   NA
#> 143   NA   NA
#> 144   NA   NA
#> 145   NA   NA
#> 146   NA   NA
#> 147   NA   NA
#> 148   NA   NA
#> 149   NA   NA
#> 150   NA   NA
#> 151   NA   NA
#> 152   NA   NA
#> 153   NA   NA
#> 154   NA   NA
#> 155   NA   NA
#> 156   NA   NA
#> 157   NA   NA
#> 158   NA   NA
#> 159   NA   NA
#> 160   NA   NA
#> 161   NA   NA
#> 162   NA   NA
#> 163   NA   NA
#> 164   NA   NA
#> 165   NA   NA
#> 166   NA   NA
#> 167   NA   NA
#> 168   NA   NA
#> 169   NA   NA
#> 170   NA   NA
#> 171   NA   NA
#> 172   NA   NA
#> 173   NA   NA
#> 174   NA   NA
#> 175   NA   NA
#> 176   NA   NA
#> 177   NA   NA
#> 178   NA   NA
#> 179   NA   NA
#> 180   NA   NA
#> 181   NA   NA
#> 182   NA   NA
#> 183   NA   NA
#> 184   NA   NA
#> 185   NA   NA
#> 186   NA   NA
#> 187   NA   NA
#> 188   NA   NA
#> 189   NA   NA
#> 190   NA   NA
#> 191   NA   NA
#> 192   NA   NA
#> 193   NA   NA
#> 194   NA   NA
#> 195   NA   NA
#> 196   NA   NA
#> 197   NA   NA
#> 198   NA   NA
#> 199   NA   NA
#> 200   NA   NA
#> 201   NA   NA
#> 202   NA   NA
#> 203   NA   NA
#> 204   NA   NA
#> 205   NA   NA
#> 206   NA   NA
#> 207   NA   NA
#> 208   NA   NA
#> 209   NA   NA
#> 210   NA   NA
#> 211   NA   NA
#> 212   NA   NA
#> 213   NA   NA
#> 214   NA   NA
#> 215   NA   NA
#> 216   NA   NA
#> 217   NA   NA
#> 218   NA   NA
#> 219   NA   NA
#> 220   NA   NA
#> 221   NA   NA
#> 222   NA   NA
#> 223   NA   NA
#> 224   NA   NA
#> 225   NA   NA
#> 226   NA   NA
#> 227   NA   NA
#> 228   NA   NA
#> 229   NA   NA
#> 230   NA   NA
#> 231   NA   NA
#> 232   NA   NA
#> 233   NA   NA
#> 234   NA   NA
#> 235   NA   NA
#> 236   NA   NA
#> 237   NA   NA
#> 238   NA   NA
#> 239   NA   NA
#> 240   NA   NA
#> 
#> $rankings
#> $rankings$categories
#>    dimension   variable     category                 label   role   n
#> 1          1  soil_test           no          soil_test:no active  72
#> 2          1  extension         none        extension:none active  49
#> 3          1  farm_size        large       farm_size:large active  39
#> 4          1  soil_test          yes         soil_test:yes active 168
#> 5          1   adoption           no           adoption:no active 110
#> 6          1   adoption          yes          adoption:yes active 130
#> 7          1  extension  cooperative extension:cooperative active  54
#> 8          1  farm_size        small       farm_size:small active 129
#> 9          1 irrigation    sprinkler  irrigation:sprinkler active  68
#> 10         1 irrigation      rainfed    irrigation:rainfed active 131
#> 11         2  extension      private     extension:private active  50
#> 12         2 irrigation         drip       irrigation:drip active  41
#> 13         2     region Coastal zone   region:Coastal zone active  71
#> 14         2  farm_size       medium      farm_size:medium active  72
#> 15         2 irrigation    sprinkler  irrigation:sprinkler active  68
#> 16         2     region     Interior       region:Interior active  75
#> 17         2  farm_size        small       farm_size:small active 129
#> 18         2  extension  cooperative extension:cooperative active  54
#> 19         2  extension         none        extension:none active  49
#> 20         2  soil_test           no          soil_test:no active  72
#>    proportion       mass  coordinate contribution       cos2 cos2_selected
#> 1   0.3000000 0.05000000 -0.22821722   0.20888927 0.62883573            NA
#> 2   0.2041667 0.03402778 -0.26539244   0.19224719 0.69157254            NA
#> 3   0.1625000 0.02708333  0.27743180   0.16721063 0.75983367            NA
#> 4   0.7000000 0.11666667  0.09780738   0.08952397 0.62883573            NA
#> 5   0.4583333 0.07638889 -0.10963396   0.07364948 0.86900912            NA
#> 6   0.5416667 0.09027778  0.09276720   0.06231879 0.86900912            NA
#> 7   0.2250000 0.03750000  0.14324693   0.06172359 0.51577289            NA
#> 8   0.5375000 0.08958333 -0.07783255   0.04353104 0.44736202            NA
#> 9   0.2833333 0.04722222  0.08679187   0.02853342 0.32533337            NA
#> 10  0.5458333 0.09097222 -0.06214619   0.02818300 0.72182950            NA
#> 11  0.2083333 0.03472222  0.20638897   0.29579985 0.63069110            NA
#> 12  0.1708333 0.02847222  0.16349743   0.15221615 0.53482793            NA
#> 13  0.2958333 0.04930556 -0.10569739   0.11016455 0.60536665            NA
#> 14  0.3000000 0.05000000 -0.09250409   0.08556760 0.75924211            NA
#> 15  0.2833333 0.04722222 -0.09428704   0.08395913 0.38394988            NA
#> 16  0.3125000 0.05208333  0.08826833   0.08115701 0.53062565            NA
#> 17  0.5375000 0.08958333  0.05826520   0.06082235 0.25070045            NA
#> 18  0.2250000 0.03750000 -0.08000574   0.04800550 0.16089041            NA
#> 19  0.2041667 0.03402778 -0.06901167   0.03241127 0.04676336            NA
#> 20  0.3000000 0.05000000 -0.04875732   0.02377208 0.02870252            NA
#>    distance2_full mean_coordinate     v_test sparse above_average
#> 1              NA      -0.5308415 -10.542159  FALSE          TRUE
#> 2              NA      -0.6173125  -9.485046  FALSE          TRUE
#> 3              NA       0.6453164   8.623033  FALSE          TRUE
#> 4              NA       0.2275035  10.542159  FALSE          TRUE
#> 5              NA      -0.2550126  -7.116055  FALSE          TRUE
#> 6              NA       0.2157799   7.116055  FALSE          TRUE
#> 7              NA       0.3331976   5.446221  FALSE          TRUE
#> 8              NA      -0.1810413  -5.920579  FALSE         FALSE
#> 9              NA       0.2018810   3.850692  FALSE         FALSE
#> 10             NA      -0.1445543  -4.807358  FALSE         FALSE
#> 11             NA       0.6584473  10.994241  FALSE          TRUE
#> 12             NA       0.5216095   7.706318  FALSE          TRUE
#> 13             NA      -0.3372087  -7.114112  FALSE          TRUE
#> 14             NA      -0.2951178  -6.288443  FALSE          TRUE
#> 15             NA      -0.3008060  -6.156202  FALSE          TRUE
#> 16             NA       0.2816044   6.179654  FALSE          TRUE
#> 17             NA       0.1858848   6.522487  FALSE          TRUE
#> 18             NA      -0.2552441  -4.476433  FALSE         FALSE
#> 19             NA      -0.2201694  -3.629731  FALSE         FALSE
#> 20             NA      -0.1555516  -3.314531  FALSE         FALSE
#> 
#> $rankings$variables
#>    dimension   variable   role active_categories contribution        eta2
#> 1          1  soil_test active                 2  0.298413248 0.465008818
#> 2          1  extension active                 4  0.274155143 0.427208108
#> 3          1  farm_size active                 3  0.211211700 0.329125142
#> 4          1   adoption active                 2  0.135968277 0.211875472
#> 5          1 irrigation active                 3  0.063529273 0.098995847
#> 6          1     region active                 3  0.016722358 0.026057972
#> 7          2  extension active                 4  0.387154464 0.524036208
#> 8          2 irrigation active                 3  0.236265598 0.319799304
#> 9          2     region active                 3  0.192477187 0.260529129
#> 10         2  farm_size active                 3  0.148998828 0.201678627
#> 11         2  soil_test active                 2  0.033960115 0.045967002
#> 12         2   adoption active                 2  0.001143809 0.001548212
#>    category_count_reference above_average
#> 1                 0.1176471          TRUE
#> 2                 0.2352941          TRUE
#> 3                 0.1764706          TRUE
#> 4                 0.1176471         FALSE
#> 5                 0.1764706         FALSE
#> 6                 0.1764706         FALSE
#> 7                 0.2352941          TRUE
#> 8                 0.1764706          TRUE
#> 9                 0.1764706          TRUE
#> 10                0.1764706         FALSE
#> 11                0.1176471         FALSE
#> 12                0.1176471         FALSE
#> 
#> $rankings$eta2
#>    dimension   variable   role active_categories contribution        eta2
#> 1          1  soil_test active                 2  0.298413248 0.465008818
#> 2          1  extension active                 4  0.274155143 0.427208108
#> 3          1  farm_size active                 3  0.211211700 0.329125142
#> 4          1   adoption active                 2  0.135968277 0.211875472
#> 5          1 irrigation active                 3  0.063529273 0.098995847
#> 6          1     region active                 3  0.016722358 0.026057972
#> 7          2  extension active                 4  0.387154464 0.524036208
#> 8          2 irrigation active                 3  0.236265598 0.319799304
#> 9          2     region active                 3  0.192477187 0.260529129
#> 10         2  farm_size active                 3  0.148998828 0.201678627
#> 11         2  soil_test active                 2  0.033960115 0.045967002
#> 12         2   adoption active                 2  0.001143809 0.001548212
#>    category_count_reference above_average
#> 1                 0.1176471          TRUE
#> 2                 0.2352941          TRUE
#> 3                 0.1764706          TRUE
#> 4                 0.1176471         FALSE
#> 5                 0.1764706         FALSE
#> 6                 0.1764706         FALSE
#> 7                 0.2352941          TRUE
#> 8                 0.1764706          TRUE
#> 9                 0.1764706          TRUE
#> 10                0.1764706         FALSE
#> 11                0.1176471         FALSE
#> 12                0.1176471         FALSE
#> 
#> $rankings$v_test
#>    dimension   variable     category                 label   role   n
#> 1          1  soil_test           no          soil_test:no active  72
#> 2          1  soil_test          yes         soil_test:yes active 168
#> 3          1  extension         none        extension:none active  49
#> 4          1  farm_size        large       farm_size:large active  39
#> 5          1   adoption           no           adoption:no active 110
#> 6          1   adoption          yes          adoption:yes active 130
#> 7          1  farm_size        small       farm_size:small active 129
#> 8          1  extension  cooperative extension:cooperative active  54
#> 9          1 irrigation      rainfed    irrigation:rainfed active 131
#> 10         1 irrigation    sprinkler  irrigation:sprinkler active  68
#> 11         2  extension      private     extension:private active  50
#> 12         2 irrigation         drip       irrigation:drip active  41
#> 13         2     region Coastal zone   region:Coastal zone active  71
#> 14         2  farm_size        small       farm_size:small active 129
#> 15         2  farm_size       medium      farm_size:medium active  72
#> 16         2     region     Interior       region:Interior active  75
#> 17         2 irrigation    sprinkler  irrigation:sprinkler active  68
#> 18         2  extension  cooperative extension:cooperative active  54
#> 19         2  extension         none        extension:none active  49
#> 20         2  soil_test           no          soil_test:no active  72
#>    proportion       mass  coordinate contribution       cos2 cos2_selected
#> 1   0.3000000 0.05000000 -0.22821722   0.20888927 0.62883573            NA
#> 2   0.7000000 0.11666667  0.09780738   0.08952397 0.62883573            NA
#> 3   0.2041667 0.03402778 -0.26539244   0.19224719 0.69157254            NA
#> 4   0.1625000 0.02708333  0.27743180   0.16721063 0.75983367            NA
#> 5   0.4583333 0.07638889 -0.10963396   0.07364948 0.86900912            NA
#> 6   0.5416667 0.09027778  0.09276720   0.06231879 0.86900912            NA
#> 7   0.5375000 0.08958333 -0.07783255   0.04353104 0.44736202            NA
#> 8   0.2250000 0.03750000  0.14324693   0.06172359 0.51577289            NA
#> 9   0.5458333 0.09097222 -0.06214619   0.02818300 0.72182950            NA
#> 10  0.2833333 0.04722222  0.08679187   0.02853342 0.32533337            NA
#> 11  0.2083333 0.03472222  0.20638897   0.29579985 0.63069110            NA
#> 12  0.1708333 0.02847222  0.16349743   0.15221615 0.53482793            NA
#> 13  0.2958333 0.04930556 -0.10569739   0.11016455 0.60536665            NA
#> 14  0.5375000 0.08958333  0.05826520   0.06082235 0.25070045            NA
#> 15  0.3000000 0.05000000 -0.09250409   0.08556760 0.75924211            NA
#> 16  0.3125000 0.05208333  0.08826833   0.08115701 0.53062565            NA
#> 17  0.2833333 0.04722222 -0.09428704   0.08395913 0.38394988            NA
#> 18  0.2250000 0.03750000 -0.08000574   0.04800550 0.16089041            NA
#> 19  0.2041667 0.03402778 -0.06901167   0.03241127 0.04676336            NA
#> 20  0.3000000 0.05000000 -0.04875732   0.02377208 0.02870252            NA
#>    distance2_full mean_coordinate     v_test sparse above_average
#> 1              NA      -0.5308415 -10.542159  FALSE          TRUE
#> 2              NA       0.2275035  10.542159  FALSE          TRUE
#> 3              NA      -0.6173125  -9.485046  FALSE          TRUE
#> 4              NA       0.6453164   8.623033  FALSE          TRUE
#> 5              NA      -0.2550126  -7.116055  FALSE          TRUE
#> 6              NA       0.2157799   7.116055  FALSE          TRUE
#> 7              NA      -0.1810413  -5.920579  FALSE         FALSE
#> 8              NA       0.3331976   5.446221  FALSE          TRUE
#> 9              NA      -0.1445543  -4.807358  FALSE         FALSE
#> 10             NA       0.2018810   3.850692  FALSE         FALSE
#> 11             NA       0.6584473  10.994241  FALSE          TRUE
#> 12             NA       0.5216095   7.706318  FALSE          TRUE
#> 13             NA      -0.3372087  -7.114112  FALSE          TRUE
#> 14             NA       0.1858848   6.522487  FALSE          TRUE
#> 15             NA      -0.2951178  -6.288443  FALSE          TRUE
#> 16             NA       0.2816044   6.179654  FALSE          TRUE
#> 17             NA      -0.3008060  -6.156202  FALSE          TRUE
#> 18             NA      -0.2552441  -4.476433  FALSE         FALSE
#> 19             NA      -0.2201694  -3.629731  FALSE         FALSE
#> 20             NA      -0.1555516  -3.314531  FALSE         FALSE
#> 
#> $rankings$individuals
#>    dimension individual        mass coordinate contribution cos2 cos2_selected
#> 1          1         72 0.004166667 -1.1858460   0.02256075   NA            NA
#> 2          1         85 0.004166667 -1.1858460   0.02256075   NA            NA
#> 3          1        224 0.004166667 -1.1858460   0.02256075   NA            NA
#> 4          1        231 0.004166667 -1.1858460   0.02256075   NA            NA
#> 5          1         48 0.004166667 -1.0905747   0.01908129   NA            NA
#> 6          1        135 0.004166667 -1.0905747   0.01908129   NA            NA
#> 7          1        204 0.004166667 -1.0905747   0.01908129   NA            NA
#> 8          1         68 0.004166667  1.0887333   0.01901691   NA            NA
#> 9          1          2 0.004166667 -1.0858245   0.01891543   NA            NA
#> 10         1         13 0.004166667 -1.0626511   0.01811667   NA            NA
#> 11         2         98 0.004166667  1.2791482   0.03022071   NA            NA
#> 12         2        155 0.004166667  1.2791482   0.03022071   NA            NA
#> 13         2        171 0.004166667  1.2791482   0.03022071   NA            NA
#> 14         2         45 0.004166667  1.2514377   0.02892554   NA            NA
#> 15         2         61 0.004166667  1.2514377   0.02892554   NA            NA
#> 16         2         35 0.004166667  1.0932762   0.02207612   NA            NA
#> 17         2        161 0.004166667  1.0900899   0.02194763   NA            NA
#> 18         2         46 0.004166667  1.0655657   0.02097121   NA            NA
#> 19         2        165 0.004166667  1.0655657   0.02097121   NA            NA
#> 20         2        180 0.004166667 -0.9819822   0.01781026   NA            NA
#>    above_average distance2_full distance_selected atypical
#> 1           TRUE             NA          1.186798    FALSE
#> 2           TRUE             NA          1.186798    FALSE
#> 3           TRUE             NA          1.186798    FALSE
#> 4           TRUE             NA          1.186798    FALSE
#> 5           TRUE             NA          1.164971    FALSE
#> 6           TRUE             NA          1.164971    FALSE
#> 7           TRUE             NA          1.164971    FALSE
#> 8           TRUE             NA          1.152619    FALSE
#> 9           TRUE             NA          1.128615    FALSE
#> 10          TRUE             NA          1.071618    FALSE
#> 11          TRUE             NA          1.289563     TRUE
#> 12          TRUE             NA          1.289563     TRUE
#> 13          TRUE             NA          1.289563     TRUE
#> 14          TRUE             NA          1.259086     TRUE
#> 15          TRUE             NA          1.259086     TRUE
#> 16          TRUE             NA          1.130257    FALSE
#> 17          TRUE             NA          1.292186     TRUE
#> 18          TRUE             NA          1.065677    FALSE
#> 19          TRUE             NA          1.065677    FALSE
#> 20          TRUE             NA          1.246784    FALSE
#> 
#> 
#> $metadata
#> $metadata$method
#> [1] "adjusted"
#> 
#> $metadata$weight_type
#> [1] "equal"
#> 
#> $metadata$design_inference
#> [1] FALSE
#> 
#> $metadata$effective_n
#> [1] 240
#> 
#> $metadata$v_test_available
#> [1] TRUE
#> 
#> $metadata$v_test_definition
#> [1] "descriptive random-group standardized mean, not a calibrated p-value"
#> 
#> $metadata$category_cos2
#> [1] "backend method-specific quality; adjusted may be clipped by ca"
#> 
#> $metadata$individual_contribution
#> [1] "projected score-cloud share, not adjusted/Burt inertia contribution"
#> 
#> $metadata$eta2
#> [1] "weighted score variance explained by all levels, including passive levels"
#> 
#> $metadata$sparse_prop
#> [1] 0.01
#> 
#> $metadata$sparse_n
#> [1] 5
#> 
#> $metadata$outlier_prob
#> [1] 0.975
#> 
#> $metadata$outlier_cutoff
#> [1] 1.251755
#> 
#> $metadata$outlier_definition
#> [1] "unweighted empirical quantile of centered selected-axis distances; no automatic exclusion"
#> 
#> $metadata$engine
#> [1] "ca::mjca"
#> 
#> $metadata$axes
#> [1] 1 2
#> 
#> $metadata$top_n
#> [1] 10
#> 
#> $metadata$min_contribution
#> NULL
#> 
#> $metadata$min_cos2
#> NULL
#> 
#> $metadata$exclude_sparse
#> [1] FALSE
#> 
#> $metadata$design_present
#> [1] FALSE
#> 
#> $metadata$inertia_type
#> [1] "adjusted"
#> 
#> 
#> attr(,"class")
#> [1] "agri_mca_diagnostics" "list"
```

## 8. Indicator and adjusted MCA answer the same substantive question with different inertia conventions

Compare the retained dimension summaries:

``` r

diag_ind$inertia
#>    dimension     value   percent
#> 1          1 0.2597119 14.166103
#> 2          2 0.2255931 12.305077
#> 3          3 0.1993328 10.872701
#> 4          4 0.1708074  9.316765
#> 5          5 0.1657238  9.039482
#> 6          6 0.1625630  8.867072
#> 7          7 0.1530939  8.350576
#> 8          8 0.1495761  8.158696
#> 9          9 0.1254116  6.840632
#> 10        10 0.1179575  6.434048
#> 11        11 0.1035622  5.648847
diag_adj$inertia
#>   dimension        value     percent
#> 1         1 1.246668e-02 47.73271365
#> 2         2 5.000144e-03 19.14467283
#> 3         3 1.536594e-03  5.88334850
#> 4         4 2.468926e-05  0.09453085
```

The coordinates and inertia summaries are not expected to be identical
under every MCA variant. Report the method explicitly rather than
writing simply “an MCA was performed.”

## 9. Contribution: which categories define the axis?

``` r

diag_adj$category_contrib
#>                               Dim1         Dim2
#> region:Coastal zone   0.0006297297 1.101646e-01
#> region:Highland       0.0051380806 1.155620e-03
#> region:Interior       0.0109545481 8.115701e-02
#> farm_size:small       0.0435310405 6.082235e-02
#> farm_size:medium      0.0004700250 8.556760e-02
#> farm_size:large       0.1672106341 2.608877e-03
#> extension:cooperative 0.0617235942 4.800550e-02
#> extension:none        0.1922471894 3.241127e-02
#> extension:private     0.0001205695 2.957999e-01
#> extension:public      0.0200637902 1.093783e-02
#> adoption:no           0.0736494836 6.195632e-04
#> adoption:yes          0.0623187938 5.242458e-04
#> soil_test:no          0.2088892739 2.377208e-02
#> soil_test:yes         0.0895239745 1.018803e-02
#> irrigation:drip       0.0068128551 1.522161e-01
#> irrigation:rainfed    0.0281829978 9.031917e-05
#> irrigation:sprinkler  0.0285334200 8.395913e-02
```

A high contribution means that a category has substantial influence on
the orientation of that axis.

When naming Dimension 1, look for a coherent set of high-contribution
categories. If the main positive side contains `extension=public`,
`soil_test=yes`, and `adoption=yes`, while the negative side contains
`extension=none` and `soil_test=no`, an “access to technical support and
management adoption” interpretation may be plausible **if** those
categories are also well represented and stable.

Do not label the axis from one category alone.

## 10. Cos2: is the category represented well enough to interpret?

``` r

diag_adj$category_cos2
#>                               Dim1         Dim2
#> region:Coastal zone   0.0086277784 0.6053666494
#> region:Highland       0.1477681632 0.0133298958
#> region:Interior       0.1785767138 0.5306256507
#> farm_size:small       0.4473620156 0.2507004471
#> farm_size:medium      0.0103982455 0.7592421133
#> farm_size:large       0.7598336731 0.0047548850
#> extension:cooperative 0.5157728886 0.1608904117
#> extension:none        0.6915725368 0.0467633553
#> extension:private     0.0006409505 0.6306910958
#> extension:public      0.1899171279 0.0415254423
#> adoption:no           0.8690091167 0.0029320546
#> adoption:yes          0.8690091167 0.0029320546
#> soil_test:no          0.6288357251 0.0287025238
#> soil_test:yes         0.6288357251 0.0287025238
#> irrigation:drip       0.0596830057 0.5348279326
#> irrigation:rainfed    0.7218294975 0.0009278104
#> irrigation:sprinkler  0.3253333684 0.3839498840
```

Cos2 measures representation quality. A category can lie far from the
origin on a plot yet have low cos2 on the displayed plane, meaning that
much of its geometry lies in dimensions not shown.

A disciplined interpretation uses both:

- **contribution** to identify axis-defining categories;
- **cos2** to determine whether displayed coordinates are trustworthy
  summaries of those categories.

## 11. Filter diagnostics when teaching or reporting

``` r

mca_diagnostics(
  m_adj,
  axes = 1:2,
  min_contribution = 0.05,
  min_cos2 = 0.20
)
#> $method
#> [1] "adjusted"
#> 
#> $inertia
#>   dimension        value     percent
#> 1         1 1.246668e-02 47.73271365
#> 2         2 5.000144e-03 19.14467283
#> 3         3 1.536594e-03  5.88334850
#> 4         4 2.468926e-05  0.09453085
#> 
#> $category_contrib
#>                               Dim1         Dim2
#> region:Coastal zone   0.0006297297 1.101646e-01
#> region:Interior       0.0109545481 8.115701e-02
#> farm_size:small       0.0435310405 6.082235e-02
#> farm_size:medium      0.0004700250 8.556760e-02
#> farm_size:large       0.1672106341 2.608877e-03
#> extension:cooperative 0.0617235942 4.800550e-02
#> extension:none        0.1922471894 3.241127e-02
#> extension:private     0.0001205695 2.957999e-01
#> adoption:no           0.0736494836 6.195632e-04
#> adoption:yes          0.0623187938 5.242458e-04
#> soil_test:no          0.2088892739 2.377208e-02
#> soil_test:yes         0.0895239745 1.018803e-02
#> irrigation:drip       0.0068128551 1.522161e-01
#> irrigation:rainfed    0.0281829978 9.031917e-05
#> irrigation:sprinkler  0.0285334200 8.395913e-02
#> 
#> $category_cos2
#>                               Dim1         Dim2
#> region:Coastal zone   0.0086277784 0.6053666494
#> region:Interior       0.1785767138 0.5306256507
#> farm_size:small       0.4473620156 0.2507004471
#> farm_size:medium      0.0103982455 0.7592421133
#> farm_size:large       0.7598336731 0.0047548850
#> extension:cooperative 0.5157728886 0.1608904117
#> extension:none        0.6915725368 0.0467633553
#> extension:private     0.0006409505 0.6306910958
#> adoption:no           0.8690091167 0.0029320546
#> adoption:yes          0.8690091167 0.0029320546
#> soil_test:no          0.6288357251 0.0287025238
#> soil_test:yes         0.6288357251 0.0287025238
#> irrigation:drip       0.0596830057 0.5348279326
#> irrigation:rainfed    0.7218294975 0.0009278104
#> irrigation:sprinkler  0.3253333684 0.3839498840
#> 
#> $passive
#> character(0)
#> 
#> $categories
#>    dimension   variable     category                 label   role   n
#> 1          1     region Coastal zone   region:Coastal zone active  71
#> 2          1     region     Highland       region:Highland active  94
#> 3          1     region     Interior       region:Interior active  75
#> 4          1  farm_size        small       farm_size:small active 129
#> 5          1  farm_size       medium      farm_size:medium active  72
#> 6          1  farm_size        large       farm_size:large active  39
#> 7          1  extension  cooperative extension:cooperative active  54
#> 8          1  extension         none        extension:none active  49
#> 9          1  extension      private     extension:private active  50
#> 10         1  extension       public      extension:public active  87
#> 11         1   adoption           no           adoption:no active 110
#> 12         1   adoption          yes          adoption:yes active 130
#> 13         1  soil_test           no          soil_test:no active  72
#> 14         1  soil_test          yes         soil_test:yes active 168
#> 15         1 irrigation         drip       irrigation:drip active  41
#> 16         1 irrigation      rainfed    irrigation:rainfed active 131
#> 17         1 irrigation    sprinkler  irrigation:sprinkler active  68
#> 18         2     region Coastal zone   region:Coastal zone active  71
#> 19         2     region     Highland       region:Highland active  94
#> 20         2     region     Interior       region:Interior active  75
#> 21         2  farm_size        small       farm_size:small active 129
#> 22         2  farm_size       medium      farm_size:medium active  72
#> 23         2  farm_size        large       farm_size:large active  39
#> 24         2  extension  cooperative extension:cooperative active  54
#> 25         2  extension         none        extension:none active  49
#> 26         2  extension      private     extension:private active  50
#> 27         2  extension       public      extension:public active  87
#> 28         2   adoption           no           adoption:no active 110
#> 29         2   adoption          yes          adoption:yes active 130
#> 30         2  soil_test           no          soil_test:no active  72
#> 31         2  soil_test          yes         soil_test:yes active 168
#> 32         2 irrigation         drip       irrigation:drip active  41
#> 33         2 irrigation      rainfed    irrigation:rainfed active 131
#> 34         2 irrigation    sprinkler  irrigation:sprinkler active  68
#>    proportion       mass   coordinate contribution         cos2 cos2_selected
#> 1   0.2958333 0.04930556  0.012618406 6.297297e-04 0.0086277784            NA
#> 2   0.3916667 0.06527778  0.031325147 5.138081e-03 0.1477681632            NA
#> 3   0.3125000 0.05208333 -0.051206276 1.095455e-02 0.1785767138            NA
#> 4   0.5375000 0.08958333 -0.077832550 4.353104e-02 0.4473620156            NA
#> 5   0.3000000 0.05000000 -0.010825571 4.700250e-04 0.0103982455            NA
#> 6   0.1625000 0.02708333  0.277431796 1.672106e-01 0.7598336731            NA
#> 7   0.2250000 0.03750000  0.143246927 6.172359e-02 0.5157728886            NA
#> 8   0.2041667 0.03402778 -0.265392441 1.922472e-01 0.6915725368            NA
#> 9   0.2083333 0.03472222 -0.006579462 1.205695e-04 0.0006409505            NA
#> 10  0.3625000 0.06041667  0.064343318 2.006379e-02 0.1899171279            NA
#> 11  0.4583333 0.07638889 -0.109633960 7.364948e-02 0.8690091167            NA
#> 12  0.5416667 0.09027778  0.092767197 6.231879e-02 0.8690091167            NA
#> 13  0.3000000 0.05000000 -0.228217221 2.088893e-01 0.6288357251            NA
#> 14  0.7000000 0.11666667  0.097807380 8.952397e-02 0.6288357251            NA
#> 15  0.1708333 0.02847222  0.054617176 6.812855e-03 0.0596830057            NA
#> 16  0.5458333 0.09097222 -0.062146194 2.818300e-02 0.7218294975            NA
#> 17  0.2833333 0.04722222  0.086791870 2.853342e-02 0.3253333684            NA
#> 18  0.2958333 0.04930556 -0.105697391 1.101646e-01 0.6053666494            NA
#> 19  0.3916667 0.06527778  0.009408406 1.155620e-03 0.0133298958            NA
#> 20  0.3125000 0.05208333  0.088268328 8.115701e-02 0.5306256507            NA
#> 21  0.5375000 0.08958333  0.058265202 6.082235e-02 0.2507004471            NA
#> 22  0.3000000 0.05000000 -0.092504087 8.556760e-02 0.7592421133            NA
#> 23  0.1625000 0.02708333 -0.021946586 2.608877e-03 0.0047548850            NA
#> 24  0.2250000 0.03750000 -0.080005739 4.800550e-02 0.1608904117            NA
#> 25  0.2041667 0.03402778 -0.069011666 3.241127e-02 0.0467633553            NA
#> 26  0.2083333 0.03472222  0.206388966 2.957999e-01 0.6306910958            NA
#> 27  0.3625000 0.06041667 -0.030086975 1.093783e-02 0.0415254423            NA
#> 28  0.4583333 0.07638889 -0.006368233 6.195632e-04 0.0029320546            NA
#> 29  0.5416667 0.09027778  0.005388505 5.242458e-04 0.0029320546            NA
#> 30  0.3000000 0.05000000 -0.048757323 2.377208e-02 0.0287025238            NA
#> 31  0.7000000 0.11666667  0.020895996 1.018803e-02 0.0287025238            NA
#> 32  0.1708333 0.02847222  0.163497432 1.522161e-01 0.5348279326            NA
#> 33  0.5458333 0.09097222 -0.002228060 9.031917e-05 0.0009278104            NA
#> 34  0.2833333 0.04722222 -0.094287043 8.395913e-02 0.3839498840            NA
#>    distance2_full mean_coordinate      v_test sparse above_average
#> 1              NA     0.029350872   0.5771117  FALSE         FALSE
#> 2              NA     0.072863430   1.7735774  FALSE         FALSE
#> 3              NA    -0.119107658  -2.4360230  FALSE         FALSE
#> 4              NA    -0.181041339  -5.9205786  FALSE         FALSE
#> 5              NA    -0.025180671  -0.5000713  FALSE         FALSE
#> 6              NA     0.645316437   8.6230327  FALSE          TRUE
#> 7              NA     0.333197556   5.4462208  FALSE          TRUE
#> 8              NA    -0.617312461  -9.4850458  FALSE          TRUE
#> 9              NA    -0.015304067  -0.2381596  FALSE         FALSE
#> 10             NA     0.149664895   3.4236305  FALSE         FALSE
#> 11             NA    -0.255012574  -7.1160549  FALSE          TRUE
#> 12             NA     0.215779870   7.1160549  FALSE          TRUE
#> 13             NA    -0.530841547 -10.5421586  FALSE          TRUE
#> 14             NA     0.227503520  10.5421586  FALSE          TRUE
#> 15             NA     0.127041535   1.7492994  FALSE         FALSE
#> 16             NA    -0.144554305  -4.8073579  FALSE         FALSE
#> 17             NA     0.201881044   3.8506922  FALSE         FALSE
#> 18             NA    -0.337208712  -7.1141116  FALSE          TRUE
#> 19             NA     0.030015845   0.7839243  FALSE         FALSE
#> 20             NA     0.281604387   6.1796537  FALSE          TRUE
#> 21             NA     0.185884757   6.5224868  FALSE          TRUE
#> 22             NA    -0.295117823  -6.2884427  FALSE          TRUE
#> 23             NA    -0.070016676  -1.0038569  FALSE         FALSE
#> 24             NA    -0.255244068  -4.4764334  FALSE         FALSE
#> 25             NA    -0.220169437  -3.6297311  FALSE         FALSE
#> 26             NA     0.658447260  10.9942412  FALSE          TRUE
#> 27             NA    -0.095987137  -2.3559334  FALSE         FALSE
#> 28             NA    -0.020316714  -0.6082949  FALSE         FALSE
#> 29             NA     0.017191066   0.6082949  FALSE         FALSE
#> 30             NA    -0.155551560  -3.3145307  FALSE         FALSE
#> 31             NA     0.066664954   3.3145307  FALSE         FALSE
#> 32             NA     0.521609454   7.7063177  FALSE          TRUE
#> 33             NA    -0.007108228  -0.2536412  FALSE         FALSE
#> 34             NA    -0.300806026  -6.1562015  FALSE          TRUE
#> 
#> $variables
#>    dimension   variable   role active_categories contribution        eta2
#> 1          1     region active                 3  0.016722358 0.026057972
#> 2          1  farm_size active                 3  0.211211700 0.329125142
#> 3          1  extension active                 4  0.274155143 0.427208108
#> 4          1   adoption active                 2  0.135968277 0.211875472
#> 5          1  soil_test active                 2  0.298413248 0.465008818
#> 6          1 irrigation active                 3  0.063529273 0.098995847
#> 7          2     region active                 3  0.192477187 0.260529129
#> 8          2  farm_size active                 3  0.148998828 0.201678627
#> 9          2  extension active                 4  0.387154464 0.524036208
#> 10         2   adoption active                 2  0.001143809 0.001548212
#> 11         2  soil_test active                 2  0.033960115 0.045967002
#> 12         2 irrigation active                 3  0.236265598 0.319799304
#>    category_count_reference above_average
#> 1                 0.1764706         FALSE
#> 2                 0.1764706          TRUE
#> 3                 0.2352941          TRUE
#> 4                 0.1176471         FALSE
#> 5                 0.1176471          TRUE
#> 6                 0.1764706         FALSE
#> 7                 0.1764706          TRUE
#> 8                 0.1764706         FALSE
#> 9                 0.2352941          TRUE
#> 10                0.1176471         FALSE
#> 11                0.1176471         FALSE
#> 12                0.1764706          TRUE
#> 
#> $individuals
#>     dimension individual        mass    coordinate contribution cos2
#> 1           1          1 0.004166667 -3.017920e-01 1.461209e-03   NA
#> 2           1          2 0.004166667 -1.085824e+00 1.891543e-02   NA
#> 3           1          3 0.004166667  6.584506e-01 6.955740e-03   NA
#> 4           1          4 0.004166667 -4.661081e-01 3.485541e-03   NA
#> 5           1          5 0.004166667 -3.741954e-01 2.246435e-03   NA
#> 6           1          6 0.004166667 -4.771733e-01 3.652996e-03   NA
#> 7           1          7 0.004166667  5.127474e-01 4.217973e-03   NA
#> 8           1          8 0.004166667  4.406495e-01 3.115182e-03   NA
#> 9           1          9 0.004166667  7.177121e-02 8.264135e-05   NA
#> 10          1         10 0.004166667 -4.017002e-01 2.588815e-03   NA
#> 11          1         11 0.004166667  8.928913e-02 1.279069e-04   NA
#> 12          1         12 0.004166667  2.694273e-01 1.164609e-03   NA
#> 13          1         13 0.004166667 -1.062651e+00 1.811667e-02   NA
#> 14          1         14 0.004166667 -6.039168e-01 5.851284e-03   NA
#> 15          1         15 0.004166667 -1.896623e-01 5.771105e-04   NA
#> 16          1         16 0.004166667 -9.053691e-02 1.315068e-04   NA
#> 17          1         17 0.004166667  1.060810e+00 1.805393e-02   NA
#> 18          1         18 0.004166667 -1.062651e+00 1.811667e-02   NA
#> 19          1         19 0.004166667 -3.296023e-01 1.742919e-03   NA
#> 20          1         20 0.004166667  9.709536e-01 1.512495e-02   NA
#> 21          1         21 0.004166667  5.406710e-01 4.689894e-03   NA
#> 22          1         22 0.004166667 -3.128572e-01 1.570324e-03   NA
#> 23          1         23 0.004166667 -8.379566e-02 1.126523e-04   NA
#> 24          1         24 0.004166667 -7.995151e-01 1.025534e-02   NA
#> 25          1         25 0.004166667 -1.683072e-01 4.544671e-04   NA
#> 26          1         26 0.004166667 -3.713066e-01 2.211884e-03   NA
#> 27          1         27 0.004166667  8.170597e-01 1.071037e-02   NA
#> 28          1         28 0.004166667 -9.626296e-01 1.486673e-02   NA
#> 29          1         29 0.004166667 -8.837212e-01 1.252932e-02   NA
#> 30          1         30 0.004166667  3.174545e-01 1.616814e-03   NA
#> 31          1         31 0.004166667  6.634135e-01 7.060990e-03   NA
#> 32          1         32 0.004166667  3.398400e-02 1.852874e-05   NA
#> 33          1         33 0.004166667  4.406495e-01 3.115182e-03   NA
#> 34          1         34 0.004166667 -8.837212e-01 1.252932e-02   NA
#> 35          1         35 0.004166667  2.867555e-01 1.319230e-03   NA
#> 36          1         36 0.004166667  4.406495e-01 3.115182e-03   NA
#> 37          1         37 0.004166667  6.409052e-01 6.589986e-03   NA
#> 38          1         38 0.004166667 -1.896623e-01 5.771105e-04   NA
#> 39          1         39 0.004166667  4.127258e-01 2.732878e-03   NA
#> 40          1         40 0.004166667  4.082067e-01 2.673359e-03   NA
#> 41          1         41 0.004166667  4.174761e-01 2.796148e-03   NA
#> 42          1         42 0.004166667  1.904055e-01 5.816425e-04   NA
#> 43          1         43 0.004166667 -4.768678e-01 3.648320e-03   NA
#> 44          1         44 0.004166667  9.484609e-03 1.443231e-06   NA
#> 45          1         45 0.004166667 -1.385642e-01 3.080341e-04   NA
#> 46          1         46 0.004166667 -1.536927e-02 3.789688e-06   NA
#> 47          1         47 0.004166667 -1.073239e-02 1.847949e-06   NA
#> 48          1         48 0.004166667 -1.090575e+00 1.908129e-02   NA
#> 49          1         49 0.004166667  2.904271e-01 1.353228e-03   NA
#> 50          1         50 0.004166667  3.646986e-01 2.133856e-03   NA
#> 51          1         51 0.004166667 -2.069906e-01 6.873817e-04   NA
#> 52          1         52 0.004166667  4.185849e-01 2.811021e-03   NA
#> 53          1         53 0.004166667 -1.896623e-01 5.771105e-04   NA
#> 54          1         54 0.004166667 -7.605263e-01 9.279517e-03   NA
#> 55          1         55 0.004166667 -7.042438e-01 7.956883e-03   NA
#> 56          1         56 0.004166667 -5.759932e-01 5.322696e-03   NA
#> 57          1         57 0.004166667 -1.169775e-02 2.195338e-06   NA
#> 58          1         58 0.004166667 -6.605048e-01 6.999207e-03   NA
#> 59          1         59 0.004166667 -5.154810e-02 4.263069e-05   NA
#> 60          1         60 0.004166667  3.347828e-01 1.798139e-03   NA
#> 61          1         61 0.004166667 -1.385642e-01 3.080341e-04   NA
#> 62          1         62 0.004166667 -5.193554e-01 4.327392e-03   NA
#> 63          1         63 0.004166667  8.170597e-01 1.071037e-02   NA
#> 64          1         64 0.004166667  9.513425e-02 1.452014e-04   NA
#> 65          1         65 0.004166667 -3.741954e-01 2.246435e-03   NA
#> 66          1         66 0.004166667  4.127258e-01 2.732878e-03   NA
#> 67          1         67 0.004166667 -8.964078e-02 1.289164e-04   NA
#> 68          1         68 0.004166667  1.088733e+00 1.901691e-02   NA
#> 69          1         69 0.004166667  3.081852e-01 1.523774e-03   NA
#> 70          1         70 0.004166667 -1.117193e-01 2.002410e-04   NA
#> 71          1         71 0.004166667  2.129139e-01 7.272856e-04   NA
#> 72          1         72 0.004166667 -1.185846e+00 2.256075e-02   NA
#> 73          1         73 0.004166667  7.763025e-02 9.668496e-05   NA
#> 74          1         74 0.004166667 -3.915236e-01 2.459308e-03   NA
#> 75          1         75 0.004166667 -2.069906e-01 6.873817e-04   NA
#> 76          1         76 0.004166667 -1.169775e-02 2.195338e-06   NA
#> 77          1         77 0.004166667 -4.805975e-01 3.705612e-03   NA
#> 78          1         78 0.004166667 -4.819235e-01 3.726088e-03   NA
#> 79          1         79 0.004166667  5.363645e-01 4.615482e-03   NA
#> 80          1         80 0.004166667  1.532974e-02 3.770216e-06   NA
#> 81          1         81 0.004166667  3.183507e-01 1.625955e-03   NA
#> 82          1         82 0.004166667  1.904055e-01 5.816425e-04   NA
#> 83          1         83 0.004166667 -3.269753e-02 1.715247e-05   NA
#> 84          1         84 0.004166667  1.331094e-01 2.842591e-04   NA
#> 85          1         85 0.004166667 -1.185846e+00 2.256075e-02   NA
#> 86          1         86 0.004166667  2.803749e-01 1.261175e-03   NA
#> 87          1         87 0.004166667  2.183292e-01 7.647516e-04   NA
#> 88          1         88 0.004166667  1.904055e-01 5.816425e-04   NA
#> 89          1         89 0.004166667  1.951558e-01 6.110260e-04   NA
#> 90          1         90 0.004166667 -4.862117e-01 3.792694e-03   NA
#> 91          1         91 0.004166667  4.406495e-01 3.115182e-03   NA
#> 92          1         92 0.004166667 -9.115315e-01 1.333031e-02   NA
#> 93          1         93 0.004166667 -3.535485e-01 2.005372e-03   NA
#> 94          1         94 0.004166667  1.081061e-02 1.874984e-06   NA
#> 95          1         95 0.004166667  1.060819e-01 1.805425e-04   NA
#> 96          1         96 0.004166667 -8.379566e-02 1.126523e-04   NA
#> 97          1         97 0.004166667  5.406710e-01 4.689894e-03   NA
#> 98          1         98 0.004166667  1.635606e-01 4.291949e-04   NA
#> 99          1         99 0.004166667  9.229263e-01 1.366567e-02   NA
#> 100         1        100 0.004166667  7.866084e-01 9.926911e-03   NA
#> 101         1        101 0.004166667 -8.837212e-01 1.252932e-02   NA
#> 102         1        102 0.004166667  1.904055e-01 5.816425e-04   NA
#> 103         1        103 0.004166667  9.513425e-02 1.452014e-04   NA
#> 104         1        104 0.004166667 -5.862333e-01 5.513633e-03   NA
#> 105         1        105 0.004166667  1.332409e-01 2.848208e-04   NA
#> 106         1        106 0.004166667  7.486333e-01 8.991564e-03   NA
#> 107         1        107 0.004166667 -2.741739e-01 1.206005e-03   NA
#> 108         1        108 0.004166667  6.305270e-01 6.378291e-03   NA
#> 109         1        109 0.004166667  2.331309e-01 8.719601e-04   NA
#> 110         1        110 0.004166667  2.082770e-01 6.959526e-04   NA
#> 111         1        111 0.004166667  6.148431e-01 6.064925e-03   NA
#> 112         1        112 0.004166667  3.694488e-01 2.189805e-03   NA
#> 113         1        113 0.004166667 -5.193554e-01 4.327392e-03   NA
#> 114         1        114 0.004166667 -1.303321e-01 2.725208e-04   NA
#> 115         1        115 0.004166667  1.851036e-01 5.497014e-04   NA
#> 116         1        116 0.004166667 -1.303321e-01 2.725208e-04   NA
#> 117         1        117 0.004166667 -1.999024e-01 6.411103e-04   NA
#> 118         1        118 0.004166667 -3.017920e-01 1.461209e-03   NA
#> 119         1        119 0.004166667  2.183292e-01 7.647516e-04   NA
#> 120         1        120 0.004166667 -6.991881e-01 7.843050e-03   NA
#> 121         1        121 0.004166667  1.951558e-01 6.110260e-04   NA
#> 122         1        122 0.004166667 -8.379566e-02 1.126523e-04   NA
#> 123         1        123 0.004166667  5.584291e-01 5.003029e-03   NA
#> 124         1        124 0.004166667 -4.983556e-01 3.984517e-03   NA
#> 125         1        125 0.004166667  5.584291e-01 5.003029e-03   NA
#> 126         1        126 0.004166667 -5.661296e-01 5.141960e-03   NA
#> 127         1        127 0.004166667 -2.062830e-01 6.826901e-04   NA
#> 128         1        128 0.004166667  1.622586e-02 4.223889e-06   NA
#> 129         1        129 0.004166667  2.129139e-01 7.272856e-04   NA
#> 130         1        130 0.004166667  9.513425e-02 1.452014e-04   NA
#> 131         1        131 0.004166667  1.904055e-01 5.816425e-04   NA
#> 132         1        132 0.004166667 -5.613794e-01 5.056032e-03   NA
#> 133         1        133 0.004166667 -2.069906e-01 6.873817e-04   NA
#> 134         1        134 0.004166667  1.237655e-01 2.457513e-04   NA
#> 135         1        135 0.004166667 -1.090575e+00 1.908129e-02   NA
#> 136         1        136 0.004166667  9.430300e-01 1.426750e-02   NA
#> 137         1        137 0.004166667 -8.379566e-02 1.126523e-04   NA
#> 138         1        138 0.004166667  3.872069e-01 2.405377e-03   NA
#> 139         1        139 0.004166667  2.635822e-01 1.114625e-03   NA
#> 140         1        140 0.004166667  2.106225e-01 7.117159e-04   NA
#> 141         1        141 0.004166667 -5.382060e-01 4.647228e-03   NA
#> 142         1        142 0.004166667  6.257377e-02 6.281763e-05   NA
#> 143         1        143 0.004166667  4.563721e-01 3.341451e-03   NA
#> 144         1        144 0.004166667  7.432181e-01 8.861953e-03   NA
#> 145         1        145 0.004166667  1.124625e-01 2.029142e-04   NA
#> 146         1        146 0.004166667 -5.762987e-01 5.328343e-03   NA
#> 147         1        147 0.004166667  3.081852e-01 1.523774e-03   NA
#> 148         1        148 0.004166667 -3.128572e-01 1.570324e-03   NA
#> 149         1        149 0.004166667  6.148431e-01 6.064925e-03   NA
#> 150         1        150 0.004166667 -1.073239e-02 1.847949e-06   NA
#> 151         1        151 0.004166667  1.532974e-02 3.770216e-06   NA
#> 152         1        152 0.004166667  7.486333e-01 8.991564e-03   NA
#> 153         1        153 0.004166667 -5.299508e-01 4.505759e-03   NA
#> 154         1        154 0.004166667  7.418921e-01 8.830359e-03   NA
#> 155         1        155 0.004166667  1.635606e-01 4.291949e-04   NA
#> 156         1        156 0.004166667  4.348043e-01 3.033085e-03   NA
#> 157         1        157 0.004166667 -7.393206e-02 8.769251e-05   NA
#> 158         1        158 0.004166667  9.229263e-01 1.366567e-02   NA
#> 159         1        159 0.004166667 -9.905532e-01 1.574173e-02   NA
#> 160         1        160 0.004166667  4.361303e-01 3.051613e-03   NA
#> 161         1        161 0.004166667  6.938648e-01 7.724078e-03   NA
#> 162         1        162 0.004166667 -2.747746e-02 1.211295e-05   NA
#> 163         1        163 0.004166667  3.183507e-01 1.625955e-03   NA
#> 164         1        164 0.004166667  8.384894e-01 1.127956e-02   NA
#> 165         1        165 0.004166667 -1.536927e-02 3.789688e-06   NA
#> 166         1        166 0.004166667  9.584185e-02 1.473694e-04   NA
#> 167         1        167 0.004166667  1.766312e-01 5.005321e-04   NA
#> 168         1        168 0.004166667  1.532974e-02 3.770216e-06   NA
#> 169         1        169 0.004166667  3.129354e-01 1.571109e-03   NA
#> 170         1        170 0.004166667 -5.704536e-01 5.220805e-03   NA
#> 171         1        171 0.004166667  1.635606e-01 4.291949e-04   NA
#> 172         1        172 0.004166667  1.951558e-01 6.110260e-04   NA
#> 173         1        173 0.004166667 -7.361267e-02 8.693647e-05   NA
#> 174         1        174 0.004166667  7.866084e-01 9.926911e-03   NA
#> 175         1        175 0.004166667  4.361303e-01 3.051613e-03   NA
#> 176         1        176 0.004166667  4.847341e-02 3.769677e-05   NA
#> 177         1        177 0.004166667  2.904271e-01 1.353228e-03   NA
#> 178         1        178 0.004166667  2.283807e-01 8.367884e-04   NA
#> 179         1        179 0.004166667  5.305055e-01 4.515197e-03   NA
#> 180         1        180 0.004166667 -7.682329e-01 9.468534e-03   NA
#> 181         1        181 0.004166667 -8.379566e-02 1.126523e-04   NA
#> 182         1        182 0.004166667  4.361303e-01 3.051613e-03   NA
#> 183         1        183 0.004166667  2.588319e-01 1.074812e-03   NA
#> 184         1        184 0.004166667  5.343633e-02 4.581105e-05   NA
#> 185         1        185 0.004166667  3.361088e-01 1.812411e-03   NA
#> 186         1        186 0.004166667  1.012782e+00 1.645619e-02   NA
#> 187         1        187 0.004166667 -4.983556e-01 3.984517e-03   NA
#> 188         1        188 0.004166667  5.540481e-01 4.924837e-03   NA
#> 189         1        189 0.004166667  9.513425e-02 1.452014e-04   NA
#> 190         1        190 0.004166667 -7.472149e-02 8.957523e-05   NA
#> 191         1        191 0.004166667  3.233136e-01 1.677046e-03   NA
#> 192         1        192 0.004166667  3.518315e-01 1.985941e-03   NA
#> 193         1        193 0.004166667  8.384894e-01 1.127956e-02   NA
#> 194         1        194 0.004166667  3.398400e-02 1.852874e-05   NA
#> 195         1        195 0.004166667  2.385462e-01 9.129390e-04   NA
#> 196         1        196 0.004166667 -4.973903e-01 3.969095e-03   NA
#> 197         1        197 0.004166667 -6.884284e-01 7.603516e-03   NA
#> 198         1        198 0.004166667  1.904055e-01 5.816425e-04   NA
#> 199         1        199 0.004166667 -7.884499e-01 9.973444e-03   NA
#> 200         1        200 0.004166667  3.265799e-02 1.711102e-05   NA
#> 201         1        201 0.004166667 -2.738684e-01 1.203319e-03   NA
#> 202         1        202 0.004166667 -5.704536e-01 5.220805e-03   NA
#> 203         1        203 0.004166667 -6.763202e-01 7.338404e-03   NA
#> 204         1        204 0.004166667 -1.090575e+00 1.908129e-02   NA
#> 205         1        205 0.004166667  1.106010e-01 1.962525e-04   NA
#> 206         1        206 0.004166667 -1.117193e-01 2.002410e-04   NA
#> 207         1        207 0.004166667 -8.921091e-02 1.276829e-04   NA
#> 208         1        208 0.004166667  2.129139e-01 7.272856e-04   NA
#> 209         1        209 0.004166667 -2.481117e-01 9.876238e-04   NA
#> 210         1        210 0.004166667  4.406495e-01 3.115182e-03   NA
#> 211         1        211 0.004166667  1.622586e-02 4.223889e-06   NA
#> 212         1        212 0.004166667  2.999505e-01 1.443432e-03   NA
#> 213         1        213 0.004166667 -7.995151e-01 1.025534e-02   NA
#> 214         1        214 0.004166667 -2.970418e-01 1.415572e-03   NA
#> 215         1        215 0.004166667 -3.741954e-01 2.246435e-03   NA
#> 216         1        216 0.004166667  2.183292e-01 7.647516e-04   NA
#> 217         1        217 0.004166667 -4.704320e-01 3.550510e-03   NA
#> 218         1        218 0.004166667 -6.039168e-01 5.851284e-03   NA
#> 219         1        219 0.004166667  2.124840e-01 7.243517e-04   NA
#> 220         1        220 0.004166667  2.129139e-01 7.272856e-04   NA
#> 221         1        221 0.004166667 -2.738684e-01 1.203319e-03   NA
#> 222         1        222 0.004166667 -8.403308e-01 1.132915e-02   NA
#> 223         1        223 0.004166667 -8.403308e-01 1.132915e-02   NA
#> 224         1        224 0.004166667 -1.185846e+00 2.256075e-02   NA
#> 225         1        225 0.004166667  8.664130e-01 1.204334e-02   NA
#> 226         1        226 0.004166667  2.608946e-02 1.092011e-05   NA
#> 227         1        227 0.004166667  8.477587e-01 1.153032e-02   NA
#> 228         1        228 0.004166667  3.284022e-01 1.730251e-03   NA
#> 229         1        229 0.004166667  8.170597e-01 1.071037e-02   NA
#> 230         1        230 0.004166667  1.951558e-01 6.110260e-04   NA
#> 231         1        231 0.004166667 -1.185846e+00 2.256075e-02   NA
#> 232         1        232 0.004166667 -3.526524e-01 1.995219e-03   NA
#> 233         1        233 0.004166667  6.257377e-02 6.281763e-05   NA
#> 234         1        234 0.004166667  3.406419e-01 1.861628e-03   NA
#> 235         1        235 0.004166667 -8.964078e-02 1.289164e-04   NA
#> 236         1        236 0.004166667  2.904271e-01 1.353228e-03   NA
#> 237         1        237 0.004166667 -5.983772e-01 5.744430e-03   NA
#> 238         1        238 0.004166667  1.845604e-01 5.464797e-04   NA
#> 239         1        239 0.004166667 -6.936485e-01 7.719262e-03   NA
#> 240         1        240 0.004166667  9.709536e-01 1.512495e-02   NA
#> 241         2          1 0.004166667 -2.177561e-01 8.757973e-04   NA
#> 242         2          2 0.004166667 -3.078252e-01 1.750134e-03   NA
#> 243         2          3 0.004166667 -5.447094e-01 5.480154e-03   NA
#> 244         2          4 0.004166667 -9.542717e-01 1.681927e-02   NA
#> 245         2          5 0.004166667  5.384911e-01 5.355746e-03   NA
#> 246         2          6 0.004166667  1.243090e-01 2.854094e-04   NA
#> 247         2          7 0.004166667 -6.983545e-01 9.007720e-03   NA
#> 248         2          8 0.004166667 -7.168995e-02 9.492477e-05   NA
#> 249         2          9 0.004166667 -3.535200e-01 2.308293e-03   NA
#> 250         2         10 0.004166667  4.164496e-01 3.203228e-03   NA
#> 251         2         11 0.004166667  5.331736e-01 5.250495e-03   NA
#> 252         2         12 0.004166667  7.217771e-01 9.622084e-03   NA
#> 253         2         13 0.004166667 -1.383356e-01 3.534524e-04   NA
#> 254         2         14 0.004166667 -2.454666e-01 1.112878e-03   NA
#> 255         2         15 0.004166667  6.749526e-01 8.414137e-03   NA
#> 256         2         16 0.004166667  6.438426e-01 7.656361e-03   NA
#> 257         2         17 0.004166667 -6.497092e-01 7.796525e-03   NA
#> 258         2         18 0.004166667 -1.383356e-01 3.534524e-04   NA
#> 259         2         19 0.004166667 -2.102150e-01 8.161882e-04   NA
#> 260         2         20 0.004166667 -2.607482e-01 1.255757e-03   NA
#> 261         2         21 0.004166667 -4.270515e-01 3.368398e-03   NA
#> 262         2         22 0.004166667  8.608246e-01 1.368650e-02   NA
#> 263         2         23 0.004166667  1.175815e-01 2.553531e-04   NA
#> 264         2         24 0.004166667  6.966525e-01 8.963867e-03   NA
#> 265         2         25 0.004166667 -3.742416e-01 2.586825e-03   NA
#> 266         2         26 0.004166667 -4.330621e-01 3.463884e-03   NA
#> 267         2         27 0.004166667  9.042180e-01 1.510112e-02   NA
#> 268         2         28 0.004166667 -4.936971e-01 4.501779e-03   NA
#> 269         2         29 0.004166667  7.524683e-02 1.045778e-04   NA
#> 270         2         30 0.004166667  1.141820e-01 2.408010e-04   NA
#> 271         2         31 0.004166667 -2.202447e-01 8.959300e-04   NA
#> 272         2         32 0.004166667 -7.643148e-05 1.078965e-10   NA
#> 273         2         33 0.004166667 -7.168995e-02 9.492477e-05   NA
#> 274         2         34 0.004166667  7.524683e-02 1.045778e-04   NA
#> 275         2         35 0.004166667  1.093276e+00 2.207612e-02   NA
#> 276         2         36 0.004166667 -7.168995e-02 9.492477e-05   NA
#> 277         2         37 0.004166667 -5.597618e-01 5.787213e-03   NA
#> 278         2         38 0.004166667  6.749526e-01 8.414137e-03   NA
#> 279         2         39 0.004166667 -3.429930e-01 2.172869e-03   NA
#> 280         2         40 0.004166667 -5.990305e-01 6.627670e-03   NA
#> 281         2         41 0.004166667 -2.411795e-01 1.074345e-03   NA
#> 282         2         42 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 283         2         43 0.004166667 -5.273565e-03 5.136550e-07   NA
#> 284         2         44 0.004166667  2.884811e-01 1.537084e-03   NA
#> 285         2         45 0.004166667  1.251438e+00 2.892554e-02   NA
#> 286         2         46 0.004166667  1.065566e+00 2.097121e-02   NA
#> 287         2         47 0.004166667  8.885351e-01 1.458183e-02   NA
#> 288         2         48 0.004166667 -4.096387e-01 3.099309e-03   NA
#> 289         2         49 0.004166667 -4.813725e-01 4.279821e-03   NA
#> 290         2         50 0.004166667  2.646021e-01 1.293152e-03   NA
#> 291         2         51 0.004166667  3.034535e-01 1.700776e-03   NA
#> 292         2         52 0.004166667 -3.427798e-01 2.170168e-03   NA
#> 293         2         53 0.004166667  6.749526e-01 8.414137e-03   NA
#> 294         2         54 0.004166667 -1.106251e-01 2.260323e-04   NA
#> 295         2         55 0.004166667  2.394775e-01 1.059235e-03   NA
#> 296         2         56 0.004166667  2.583647e-02 1.232905e-05   NA
#> 297         2         57 0.004166667 -5.090830e-01 4.786744e-03   NA
#> 298         2         58 0.004166667 -4.659866e-01 4.010605e-03   NA
#> 299         2         59 0.004166667 -1.634350e-01 4.933478e-04   NA
#> 300         2         60 0.004166667  4.856812e-01 4.356779e-03   NA
#> 301         2         61 0.004166667  1.251438e+00 2.892554e-02   NA
#> 302         2         62 0.004166667  5.298945e-01 5.186111e-03   NA
#> 303         2         63 0.004166667  9.042180e-01 1.510112e-02   NA
#> 304         2         64 0.004166667  3.311640e-01 2.025579e-03   NA
#> 305         2         65 0.004166667  5.384911e-01 5.355746e-03   NA
#> 306         2         66 0.004166667 -3.429930e-01 2.172869e-03   NA
#> 307         2         67 0.004166667  3.195911e-01 1.886481e-03   NA
#> 308         2         68 0.004166667 -3.784062e-01 2.644718e-03   NA
#> 309         2         69 0.004166667 -2.436690e-01 1.096639e-03   NA
#> 310         2         70 0.004166667 -1.537215e-01 4.364479e-04   NA
#> 311         2         71 0.004166667  2.135060e-01 8.419440e-04   NA
#> 312         2         72 0.004166667  4.753633e-02 4.173634e-05   NA
#> 313         2         73 0.004166667 -3.533068e-01 2.305510e-03   NA
#> 314         2         74 0.004166667  1.669919e-01 5.150551e-04   NA
#> 315         2         75 0.004166667  3.034535e-01 1.700776e-03   NA
#> 316         2         76 0.004166667 -5.090830e-01 4.786744e-03   NA
#> 317         2         77 0.004166667 -4.355516e-01 3.503823e-03   NA
#> 318         2         78 0.004166667  2.249552e-02 9.346632e-06   NA
#> 319         2         79 0.004166667 -4.604378e-01 3.915659e-03   NA
#> 320         2         80 0.004166667  8.647149e-02 1.381048e-04   NA
#> 321         2         81 0.004166667 -2.100695e-01 8.150587e-04   NA
#> 322         2         82 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 323         2         83 0.004166667  6.940666e-01 8.897444e-03   NA
#> 324         2         84 0.004166667 -3.118647e-02 1.796368e-05   NA
#> 325         2         85 0.004166667  4.753633e-02 4.173634e-05   NA
#> 326         2         86 0.004166667 -2.361279e-01 1.029811e-03   NA
#> 327         2         87 0.004166667  1.452920e-01 3.898940e-04   NA
#> 328         2         88 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 329         2         89 0.004166667 -2.419754e-02 1.081447e-05   NA
#> 330         2         90 0.004166667 -7.537351e-02 1.049302e-04   NA
#> 331         2         91 0.004166667 -7.168995e-02 9.492477e-05   NA
#> 332         2         92 0.004166667  8.278793e-02 1.265893e-04   NA
#> 333         2         93 0.004166667 -1.953586e-01 7.049005e-04   NA
#> 334         2         94 0.004166667 -1.695660e-01 5.310562e-04   NA
#> 335         2         95 0.004166667 -6.267410e-01 7.255030e-03   NA
#> 336         2         96 0.004166667  1.175815e-01 2.553531e-04   NA
#> 337         2         97 0.004166667 -4.270515e-01 3.368398e-03   NA
#> 338         2         98 0.004166667  1.279148e+00 3.022071e-02   NA
#> 339         2         99 0.004166667  3.468469e-01 2.221972e-03   NA
#> 340         2        100 0.004166667 -4.061167e-01 3.046244e-03   NA
#> 341         2        101 0.004166667  7.524683e-02 1.045778e-04   NA
#> 342         2        102 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 343         2        103 0.004166667  3.311640e-01 2.025579e-03   NA
#> 344         2        104 0.004166667  2.799880e-01 1.447911e-03   NA
#> 345         2        105 0.004166667  5.036064e-02 4.684308e-05   NA
#> 346         2        106 0.004166667 -4.376625e-02 3.537868e-05   NA
#> 347         2        107 0.004166667  1.831296e-01 6.194123e-04   NA
#> 348         2        108 0.004166667 -8.160125e-01 1.229863e-02   NA
#> 349         2        109 0.004166667 -3.865480e-01 2.759750e-03   NA
#> 350         2        110 0.004166667  3.905367e-01 2.816999e-03   NA
#> 351         2        111 0.004166667  2.423018e-01 1.084367e-03   NA
#> 352         2        112 0.004166667  3.664156e-01 2.479767e-03   NA
#> 353         2        113 0.004166667  5.298945e-01 5.186111e-03   NA
#> 354         2        114 0.004166667 -7.365920e-01 1.002114e-02   NA
#> 355         2        115 0.004166667  2.210471e-01 9.024698e-04   NA
#> 356         2        116 0.004166667 -7.365920e-01 1.002114e-02   NA
#> 357         2        117 0.004166667  9.291042e-01 1.594380e-02   NA
#> 358         2        118 0.004166667 -2.177561e-01 8.757973e-04   NA
#> 359         2        119 0.004166667  1.452920e-01 3.898940e-04   NA
#> 360         2        120 0.004166667  2.117084e-01 8.278263e-04   NA
#> 361         2        121 0.004166667 -2.419754e-02 1.081447e-05   NA
#> 362         2        122 0.004166667  1.175815e-01 2.553531e-04   NA
#> 363         2        123 0.004166667 -1.893479e-01 6.621921e-04   NA
#> 364         2        124 0.004166667 -6.732551e-01 8.371867e-03   NA
#> 365         2        125 0.004166667 -1.893479e-01 6.621921e-04   NA
#> 366         2        126 0.004166667 -5.989101e-01 6.625007e-03   NA
#> 367         2        127 0.004166667 -4.003000e-01 2.959607e-03   NA
#> 368         2        128 0.004166667 -2.377800e-01 1.044272e-03   NA
#> 369         2        129 0.004166667  2.135060e-01 8.419440e-04   NA
#> 370         2        130 0.004166667  3.311640e-01 2.025579e-03   NA
#> 371         2        131 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 372         2        132 0.004166667 -4.970967e-01 4.563990e-03   NA
#> 373         2        133 0.004166667  3.034535e-01 1.700776e-03   NA
#> 374         2        134 0.004166667 -1.012864e-01 1.894809e-04   NA
#> 375         2        135 0.004166667 -4.096387e-01 3.099309e-03   NA
#> 376         2        136 0.004166667 -5.320513e-01 5.228414e-03   NA
#> 377         2        137 0.004166667  1.175815e-01 2.553531e-04   NA
#> 378         2        138 0.004166667  6.041191e-01 6.740749e-03   NA
#> 379         2        139 0.004166667  9.237867e-01 1.576182e-02   NA
#> 380         2        140 0.004166667 -7.260650e-01 9.736750e-03   NA
#> 381         2        141 0.004166667 -3.276071e-01 1.982301e-03   NA
#> 382         2        142 0.004166667  2.368916e-01 1.036483e-03   NA
#> 383         2        143 0.004166667 -6.962234e-01 8.952827e-03   NA
#> 384         2        144 0.004166667  2.444773e-02 1.103926e-05   NA
#> 385         2        145 0.004166667  7.026631e-01 9.119212e-03   NA
#> 386         2        146 0.004166667  1.554191e-01 4.461404e-04   NA
#> 387         2        147 0.004166667 -2.436690e-01 1.096639e-03   NA
#> 388         2        148 0.004166667  8.608246e-01 1.368650e-02   NA
#> 389         2        149 0.004166667  2.423018e-01 1.084367e-03   NA
#> 390         2        150 0.004166667  8.885351e-01 1.458183e-02   NA
#> 391         2        151 0.004166667  8.647149e-02 1.381048e-04   NA
#> 392         2        152 0.004166667 -4.376625e-02 3.537868e-05   NA
#> 393         2        153 0.004166667  6.300906e-01 7.332786e-03   NA
#> 394         2        154 0.004166667  4.824948e-01 4.299801e-03   NA
#> 395         2        155 0.004166667  1.279148e+00 3.022071e-02   NA
#> 396         2        156 0.004166667  1.303197e-01 3.136771e-04   NA
#> 397         2        157 0.004166667 -5.071651e-01 4.750745e-03   NA
#> 398         2        158 0.004166667  3.468469e-01 2.221972e-03   NA
#> 399         2        159 0.004166667 -7.650002e-01 1.080901e-02   NA
#> 400         2        160 0.004166667 -3.277274e-01 1.983758e-03   NA
#> 401         2        161 0.004166667  1.090090e+00 2.194763e-02   NA
#> 402         2        162 0.004166667 -1.825045e-01 6.151911e-04   NA
#> 403         2        163 0.004166667 -2.100695e-01 8.150587e-04   NA
#> 404         2        164 0.004166667 -4.327273e-01 3.458530e-03   NA
#> 405         2        165 0.004166667  1.065566e+00 2.097121e-02   NA
#> 406         2        166 0.004166667 -3.725895e-01 2.564036e-03   NA
#> 407         2        167 0.004166667 -3.802038e-01 2.669905e-03   NA
#> 408         2        168 0.004166667  8.647149e-02 1.381048e-04   NA
#> 409         2        169 0.004166667 -1.418555e-01 3.716681e-04   NA
#> 410         2        170 0.004166667 -4.659055e-02 4.009209e-05   NA
#> 411         2        171 0.004166667  1.279148e+00 3.022071e-02   NA
#> 412         2        172 0.004166667 -2.419754e-02 1.081447e-05   NA
#> 413         2        173 0.004166667 -4.345249e-01 3.487324e-03   NA
#> 414         2        174 0.004166667 -4.061167e-01 3.046244e-03   NA
#> 415         2        175 0.004166667 -3.277274e-01 1.983758e-03   NA
#> 416         2        176 0.004166667 -5.187965e-01 4.971152e-03   NA
#> 417         2        177 0.004166667 -4.813725e-01 4.279821e-03   NA
#> 418         2        178 0.004166667 -4.883615e-01 4.404999e-03   NA
#> 419         2        179 0.004166667 -4.606510e-01 3.919286e-03   NA
#> 420         2        180 0.004166667 -9.819822e-01 1.781026e-02   NA
#> 421         2        181 0.004166667  1.175815e-01 2.553531e-04   NA
#> 422         2        182 0.004166667 -3.277274e-01 1.983758e-03   NA
#> 423         2        183 0.004166667  8.219732e-01 1.247896e-02   NA
#> 424         2        184 0.004166667 -1.943318e-01 6.975108e-04   NA
#> 425         2        185 0.004166667  2.763407e-02 1.410433e-05   NA
#> 426         2        186 0.004166667 -4.211416e-02 3.275815e-05   NA
#> 427         2        187 0.004166667 -6.732551e-01 8.371867e-03   NA
#> 428         2        188 0.004166667  6.501681e-02 7.807543e-05   NA
#> 429         2        189 0.004166667  3.311640e-01 2.025579e-03   NA
#> 430         2        190 0.004166667 -3.329246e-01 2.047174e-03   NA
#> 431         2        191 0.004166667  1.143952e-01 2.417011e-04   NA
#> 432         2        192 0.004166667 -5.968993e-01 6.580595e-03   NA
#> 433         2        193 0.004166667 -4.327273e-01 3.458530e-03   NA
#> 434         2        194 0.004166667 -7.643148e-05 1.078965e-10   NA
#> 435         2        195 0.004166667 -4.547620e-01 3.819717e-03   NA
#> 436         2        196 0.004166667  7.243630e-01 9.691154e-03   NA
#> 437         2        197 0.004166667 -7.372897e-01 1.004013e-02   NA
#> 438         2        198 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 439         2        199 0.004166667 -3.819282e-01 2.694178e-03   NA
#> 440         2        200 0.004166667  4.579707e-01 3.873810e-03   NA
#> 441         2        201 0.004166667  5.354697e-02 5.295815e-05   NA
#> 442         2        202 0.004166667 -4.659055e-02 4.009209e-05   NA
#> 443         2        203 0.004166667  5.107806e-01 4.818720e-03   NA
#> 444         2        204 0.004166667 -4.096387e-01 3.099309e-03   NA
#> 445         2        205 0.004166667 -3.707035e-01 2.538145e-03   NA
#> 446         2        206 0.004166667 -1.537215e-01 4.364479e-04   NA
#> 447         2        207 0.004166667  1.857955e-01 6.375781e-04   NA
#> 448         2        208 0.004166667  2.135060e-01 8.419440e-04   NA
#> 449         2        209 0.004166667 -6.189340e-01 7.075412e-03   NA
#> 450         2        210 0.004166667 -7.168995e-02 9.492477e-05   NA
#> 451         2        211 0.004166667 -2.377800e-01 1.044272e-03   NA
#> 452         2        212 0.004166667 -5.702888e-01 6.006931e-03   NA
#> 453         2        213 0.004166667  6.966525e-01 8.963867e-03   NA
#> 454         2        214 0.004166667 -1.159426e-01 2.482842e-04   NA
#> 455         2        215 0.004166667  5.384911e-01 5.355746e-03   NA
#> 456         2        216 0.004166667  1.452920e-01 3.898940e-04   NA
#> 457         2        217 0.004166667 -4.019521e-01 2.984087e-03   NA
#> 458         2        218 0.004166667 -2.454666e-01 1.112878e-03   NA
#> 459         2        219 0.004166667  3.473016e-01 2.227802e-03   NA
#> 460         2        220 0.004166667  2.135060e-01 8.419440e-04   NA
#> 461         2        221 0.004166667  5.354697e-02 5.295815e-05   NA
#> 462         2        222 0.004166667 -3.553176e-01 2.331827e-03   NA
#> 463         2        223 0.004166667 -3.553176e-01 2.331827e-03   NA
#> 464         2        224 0.004166667  4.753633e-02 4.173634e-05   NA
#> 465         2        225 0.004166667 -1.614242e-01 4.812828e-04   NA
#> 466         2        226 0.004166667 -8.625266e-01 1.374067e-02   NA
#> 467         2        227 0.004166667 -7.487629e-02 1.035503e-04   NA
#> 468         2        228 0.004166667 -8.437230e-01 1.314809e-02   NA
#> 469         2        229 0.004166667  9.042180e-01 1.510112e-02   NA
#> 470         2        230 0.004166667 -2.419754e-02 1.081447e-05   NA
#> 471         2        231 0.004166667  4.753633e-02 4.173634e-05   NA
#> 472         2        232 0.004166667 -5.196100e-01 4.986755e-03   NA
#> 473         2        233 0.004166667  2.368916e-01 1.036483e-03   NA
#> 474         2        234 0.004166667  4.858944e-01 4.360605e-03   NA
#> 475         2        235 0.004166667  3.195911e-01 1.886481e-03   NA
#> 476         2        236 0.004166667 -4.813725e-01 4.279821e-03   NA
#> 477         2        237 0.004166667 -3.178936e-01 1.866494e-03   NA
#> 478         2        238 0.004166667  7.599858e-02 1.066778e-04   NA
#> 479         2        239 0.004166667  1.392814e-01 3.583019e-04   NA
#> 480         2        240 0.004166667 -2.607482e-01 1.255757e-03   NA
#>     cos2_selected above_average distance2_full distance_selected atypical
#> 1              NA         FALSE             NA        0.37215068    FALSE
#> 2              NA          TRUE             NA        1.12861472    FALSE
#> 3              NA          TRUE             NA        0.85455578    FALSE
#> 4              NA         FALSE             NA        1.06202220    FALSE
#> 5              NA         FALSE             NA        0.65573989    FALSE
#> 6              NA         FALSE             NA        0.49309946    FALSE
#> 7              NA          TRUE             NA        0.86637687    FALSE
#> 8              NA         FALSE             NA        0.44644304    FALSE
#> 9              NA         FALSE             NA        0.36073188    FALSE
#> 10             NA         FALSE             NA        0.57861325    FALSE
#> 11             NA         FALSE             NA        0.54059838    FALSE
#> 12             NA         FALSE             NA        0.77042404    FALSE
#> 13             NA          TRUE             NA        1.07161753    FALSE
#> 14             NA          TRUE             NA        0.65189675    FALSE
#> 15             NA         FALSE             NA        0.70109404    FALSE
#> 16             NA         FALSE             NA        0.65017708    FALSE
#> 17             NA          TRUE             NA        1.24396110    FALSE
#> 18             NA          TRUE             NA        1.07161753    FALSE
#> 19             NA         FALSE             NA        0.39093222    FALSE
#> 20             NA          TRUE             NA        1.00535593    FALSE
#> 21             NA          TRUE             NA        0.68898334    FALSE
#> 22             NA         FALSE             NA        0.91591408    FALSE
#> 23             NA         FALSE             NA        0.14438535    FALSE
#> 24             NA          TRUE             NA        1.06044760    FALSE
#> 25             NA         FALSE             NA        0.41034628    FALSE
#> 26             NA         FALSE             NA        0.57044842    FALSE
#> 27             NA          TRUE             NA        1.21868646    FALSE
#> 28             NA          TRUE             NA        1.08184684    FALSE
#> 29             NA          TRUE             NA        0.88691896    FALSE
#> 30             NA         FALSE             NA        0.33736467    FALSE
#> 31             NA          TRUE             NA        0.69901737    FALSE
#> 32             NA         FALSE             NA        0.03398408    FALSE
#> 33             NA         FALSE             NA        0.44644304    FALSE
#> 34             NA          TRUE             NA        0.88691896    FALSE
#> 35             NA         FALSE             NA        1.13025736    FALSE
#> 36             NA         FALSE             NA        0.44644304    FALSE
#> 37             NA          TRUE             NA        0.85093637    FALSE
#> 38             NA         FALSE             NA        0.70109404    FALSE
#> 39             NA         FALSE             NA        0.53664404    FALSE
#> 40             NA         FALSE             NA        0.72489328    FALSE
#> 41             NA         FALSE             NA        0.48213466    FALSE
#> 42             NA         FALSE             NA        0.22832664    FALSE
#> 43             NA         FALSE             NA        0.47689698    FALSE
#> 44             NA         FALSE             NA        0.28863697    FALSE
#> 45             NA         FALSE             NA        1.25908551     TRUE
#> 46             NA         FALSE             NA        1.06567658    FALSE
#> 47             NA         FALSE             NA        0.88859990    FALSE
#> 48             NA          TRUE             NA        1.16497084    FALSE
#> 49             NA         FALSE             NA        0.56219872    FALSE
#> 50             NA         FALSE             NA        0.45057665    FALSE
#> 51             NA         FALSE             NA        0.36732697    FALSE
#> 52             NA         FALSE             NA        0.54102801    FALSE
#> 53             NA         FALSE             NA        0.70109404    FALSE
#> 54             NA          TRUE             NA        0.76852987    FALSE
#> 55             NA          TRUE             NA        0.74384731    FALSE
#> 56             NA          TRUE             NA        0.57657238    FALSE
#> 57             NA         FALSE             NA        0.50921741    FALSE
#> 58             NA          TRUE             NA        0.80833786    FALSE
#> 59             NA         FALSE             NA        0.17137155    FALSE
#> 60             NA         FALSE             NA        0.58988619    FALSE
#> 61             NA         FALSE             NA        1.25908551     TRUE
#> 62             NA          TRUE             NA        0.74196916    FALSE
#> 63             NA          TRUE             NA        1.21868646    FALSE
#> 64             NA         FALSE             NA        0.34455783    FALSE
#> 65             NA         FALSE             NA        0.65573989    FALSE
#> 66             NA         FALSE             NA        0.53664404    FALSE
#> 67             NA         FALSE             NA        0.33192464    FALSE
#> 68             NA          TRUE             NA        1.15261935    FALSE
#> 69             NA         FALSE             NA        0.39287746    FALSE
#> 70             NA         FALSE             NA        0.19003027    FALSE
#> 71             NA         FALSE             NA        0.30152470    FALSE
#> 72             NA          TRUE             NA        1.18679841    FALSE
#> 73             NA         FALSE             NA        0.36173491    FALSE
#> 74             NA         FALSE             NA        0.42564898    FALSE
#> 75             NA         FALSE             NA        0.36732697    FALSE
#> 76             NA         FALSE             NA        0.50921741    FALSE
#> 77             NA         FALSE             NA        0.64859783    FALSE
#> 78             NA         FALSE             NA        0.48244826    FALSE
#> 79             NA          TRUE             NA        0.70688745    FALSE
#> 80             NA         FALSE             NA        0.08781981    FALSE
#> 81             NA         FALSE             NA        0.38141360    FALSE
#> 82             NA         FALSE             NA        0.22832664    FALSE
#> 83             NA         FALSE             NA        0.69483634    FALSE
#> 84             NA         FALSE             NA        0.13671396    FALSE
#> 85             NA          TRUE             NA        1.18679841    FALSE
#> 86             NA         FALSE             NA        0.36656035    FALSE
#> 87             NA         FALSE             NA        0.26225445    FALSE
#> 88             NA         FALSE             NA        0.22832664    FALSE
#> 89             NA         FALSE             NA        0.19665019    FALSE
#> 90             NA         FALSE             NA        0.49201934    FALSE
#> 91             NA         FALSE             NA        0.44644304    FALSE
#> 92             NA          TRUE             NA        0.91528326    FALSE
#> 93             NA         FALSE             NA        0.40393256    FALSE
#> 94             NA         FALSE             NA        0.16991026    FALSE
#> 95             NA         FALSE             NA        0.63565529    FALSE
#> 96             NA         FALSE             NA        0.14438535    FALSE
#> 97             NA          TRUE             NA        0.68898334    FALSE
#> 98             NA         FALSE             NA        1.28956278     TRUE
#> 99             NA          TRUE             NA        0.98594918    FALSE
#> 100            NA          TRUE             NA        0.88525907    FALSE
#> 101            NA          TRUE             NA        0.88691896    FALSE
#> 102            NA         FALSE             NA        0.22832664    FALSE
#> 103            NA         FALSE             NA        0.34455783    FALSE
#> 104            NA          TRUE             NA        0.64966355    FALSE
#> 105            NA         FALSE             NA        0.14244058    FALSE
#> 106            NA          TRUE             NA        0.74991154    FALSE
#> 107            NA         FALSE             NA        0.32970858    FALSE
#> 108            NA          TRUE             NA        1.03123260    FALSE
#> 109            NA         FALSE             NA        0.45140819    FALSE
#> 110            NA         FALSE             NA        0.44260390    FALSE
#> 111            NA          TRUE             NA        0.66086470    FALSE
#> 112            NA         FALSE             NA        0.52033911    FALSE
#> 113            NA          TRUE             NA        0.74196916    FALSE
#> 114            NA         FALSE             NA        0.74803357    FALSE
#> 115            NA         FALSE             NA        0.28831438    FALSE
#> 116            NA         FALSE             NA        0.74803357    FALSE
#> 117            NA         FALSE             NA        0.95036598    FALSE
#> 118            NA         FALSE             NA        0.37215068    FALSE
#> 119            NA         FALSE             NA        0.26225445    FALSE
#> 120            NA          TRUE             NA        0.73053711    FALSE
#> 121            NA         FALSE             NA        0.19665019    FALSE
#> 122            NA         FALSE             NA        0.14438535    FALSE
#> 123            NA          TRUE             NA        0.58965727    FALSE
#> 124            NA         FALSE             NA        0.83763405    FALSE
#> 125            NA          TRUE             NA        0.58965727    FALSE
#> 126            NA          TRUE             NA        0.82413355    FALSE
#> 127            NA         FALSE             NA        0.45032514    FALSE
#> 128            NA         FALSE             NA        0.23833295    FALSE
#> 129            NA         FALSE             NA        0.30152470    FALSE
#> 130            NA         FALSE             NA        0.34455783    FALSE
#> 131            NA         FALSE             NA        0.22832664    FALSE
#> 132            NA          TRUE             NA        0.74983458    FALSE
#> 133            NA         FALSE             NA        0.36732697    FALSE
#> 134            NA         FALSE             NA        0.15992757    FALSE
#> 135            NA          TRUE             NA        1.16497084    FALSE
#> 136            NA          TRUE             NA        1.08276690    FALSE
#> 137            NA         FALSE             NA        0.14438535    FALSE
#> 138            NA         FALSE             NA        0.71755775    FALSE
#> 139            NA         FALSE             NA        0.96065467    FALSE
#> 140            NA         FALSE             NA        0.75599753    FALSE
#> 141            NA          TRUE             NA        0.63007310    FALSE
#> 142            NA         FALSE             NA        0.24501652    FALSE
#> 143            NA         FALSE             NA        0.83246770    FALSE
#> 144            NA          TRUE             NA        0.74362005    FALSE
#> 145            NA         FALSE             NA        0.71160615    FALSE
#> 146            NA          TRUE             NA        0.59688798    FALSE
#> 147            NA         FALSE             NA        0.39287746    FALSE
#> 148            NA         FALSE             NA        0.91591408    FALSE
#> 149            NA          TRUE             NA        0.66086470    FALSE
#> 150            NA         FALSE             NA        0.88859990    FALSE
#> 151            NA         FALSE             NA        0.08781981    FALSE
#> 152            NA          TRUE             NA        0.74991154    FALSE
#> 153            NA          TRUE             NA        0.82332375    FALSE
#> 154            NA          TRUE             NA        0.88498875    FALSE
#> 155            NA         FALSE             NA        1.28956278     TRUE
#> 156            NA         FALSE             NA        0.45391410    FALSE
#> 157            NA         FALSE             NA        0.51252549    FALSE
#> 158            NA          TRUE             NA        0.98594918    FALSE
#> 159            NA          TRUE             NA        1.25156738    FALSE
#> 160            NA         FALSE             NA        0.54554096    FALSE
#> 161            NA          TRUE             NA        1.29218589     TRUE
#> 162            NA         FALSE             NA        0.18456137    FALSE
#> 163            NA         FALSE             NA        0.38141360    FALSE
#> 164            NA          TRUE             NA        0.94356626    FALSE
#> 165            NA         FALSE             NA        1.06567658    FALSE
#> 166            NA         FALSE             NA        0.38471883    FALSE
#> 167            NA         FALSE             NA        0.41922966    FALSE
#> 168            NA         FALSE             NA        0.08781981    FALSE
#> 169            NA         FALSE             NA        0.34358633    FALSE
#> 170            NA          TRUE             NA        0.57235299    FALSE
#> 171            NA         FALSE             NA        1.28956278     TRUE
#> 172            NA         FALSE             NA        0.19665019    FALSE
#> 173            NA         FALSE             NA        0.44071610    FALSE
#> 174            NA          TRUE             NA        0.88525907    FALSE
#> 175            NA         FALSE             NA        0.54554096    FALSE
#> 176            NA         FALSE             NA        0.52105613    FALSE
#> 177            NA         FALSE             NA        0.56219872    FALSE
#> 178            NA         FALSE             NA        0.53912398    FALSE
#> 179            NA          TRUE             NA        0.70259192    FALSE
#> 180            NA          TRUE             NA        1.24678416    FALSE
#> 181            NA         FALSE             NA        0.14438535    FALSE
#> 182            NA         FALSE             NA        0.54554096    FALSE
#> 183            NA         FALSE             NA        0.86176209    FALSE
#> 184            NA         FALSE             NA        0.20154480    FALSE
#> 185            NA         FALSE             NA        0.33724290    FALSE
#> 186            NA          TRUE             NA        1.01365762    FALSE
#> 187            NA         FALSE             NA        0.83763405    FALSE
#> 188            NA          TRUE             NA        0.55784987    FALSE
#> 189            NA         FALSE             NA        0.34455783    FALSE
#> 190            NA         FALSE             NA        0.34120679    FALSE
#> 191            NA         FALSE             NA        0.34295472    FALSE
#> 192            NA         FALSE             NA        0.69287388    FALSE
#> 193            NA          TRUE             NA        0.94356626    FALSE
#> 194            NA         FALSE             NA        0.03398408    FALSE
#> 195            NA         FALSE             NA        0.51352965    FALSE
#> 196            NA         FALSE             NA        0.87869156    FALSE
#> 197            NA          TRUE             NA        1.00872678    FALSE
#> 198            NA         FALSE             NA        0.22832664    FALSE
#> 199            NA          TRUE             NA        0.87608355    FALSE
#> 200            NA         FALSE             NA        0.45913361    FALSE
#> 201            NA         FALSE             NA        0.27905408    FALSE
#> 202            NA          TRUE             NA        0.57235299    FALSE
#> 203            NA          TRUE             NA        0.84752923    FALSE
#> 204            NA          TRUE             NA        1.16497084    FALSE
#> 205            NA         FALSE             NA        0.38685098    FALSE
#> 206            NA         FALSE             NA        0.19003027    FALSE
#> 207            NA         FALSE             NA        0.20610327    FALSE
#> 208            NA         FALSE             NA        0.30152470    FALSE
#> 209            NA         FALSE             NA        0.66681240    FALSE
#> 210            NA         FALSE             NA        0.44644304    FALSE
#> 211            NA         FALSE             NA        0.23833295    FALSE
#> 212            NA         FALSE             NA        0.64435985    FALSE
#> 213            NA          TRUE             NA        1.06044760    FALSE
#> 214            NA         FALSE             NA        0.31886754    FALSE
#> 215            NA         FALSE             NA        0.65573989    FALSE
#> 216            NA         FALSE             NA        0.26225445    FALSE
#> 217            NA         FALSE             NA        0.61876632    FALSE
#> 218            NA          TRUE             NA        0.65189675    FALSE
#> 219            NA         FALSE             NA        0.40714603    FALSE
#> 220            NA         FALSE             NA        0.30152470    FALSE
#> 221            NA         FALSE             NA        0.27905408    FALSE
#> 222            NA          TRUE             NA        0.91236312    FALSE
#> 223            NA          TRUE             NA        0.91236312    FALSE
#> 224            NA          TRUE             NA        1.18679841    FALSE
#> 225            NA          TRUE             NA        0.88132242    FALSE
#> 226            NA         FALSE             NA        0.86292108    FALSE
#> 227            NA          TRUE             NA        0.85105892    FALSE
#> 228            NA         FALSE             NA        0.90538194    FALSE
#> 229            NA          TRUE             NA        1.21868646    FALSE
#> 230            NA         FALSE             NA        0.19665019    FALSE
#> 231            NA          TRUE             NA        1.18679841    FALSE
#> 232            NA         FALSE             NA        0.62797952    FALSE
#> 233            NA         FALSE             NA        0.24501652    FALSE
#> 234            NA         FALSE             NA        0.59340560    FALSE
#> 235            NA         FALSE             NA        0.33192464    FALSE
#> 236            NA         FALSE             NA        0.56219872    FALSE
#> 237            NA          TRUE             NA        0.67757773    FALSE
#> 238            NA         FALSE             NA        0.19959542    FALSE
#> 239            NA          TRUE             NA        0.70749381    FALSE
#> 240            NA          TRUE             NA        1.00535593    FALSE
#> 241            NA         FALSE             NA        0.37215068    FALSE
#> 242            NA         FALSE             NA        1.12861472    FALSE
#> 243            NA          TRUE             NA        0.85455578    FALSE
#> 244            NA          TRUE             NA        1.06202220    FALSE
#> 245            NA          TRUE             NA        0.65573989    FALSE
#> 246            NA         FALSE             NA        0.49309946    FALSE
#> 247            NA          TRUE             NA        0.86637687    FALSE
#> 248            NA         FALSE             NA        0.44644304    FALSE
#> 249            NA         FALSE             NA        0.36073188    FALSE
#> 250            NA         FALSE             NA        0.57861325    FALSE
#> 251            NA          TRUE             NA        0.54059838    FALSE
#> 252            NA          TRUE             NA        0.77042404    FALSE
#> 253            NA         FALSE             NA        1.07161753    FALSE
#> 254            NA         FALSE             NA        0.65189675    FALSE
#> 255            NA          TRUE             NA        0.70109404    FALSE
#> 256            NA          TRUE             NA        0.65017708    FALSE
#> 257            NA          TRUE             NA        1.24396110    FALSE
#> 258            NA         FALSE             NA        1.07161753    FALSE
#> 259            NA         FALSE             NA        0.39093222    FALSE
#> 260            NA         FALSE             NA        1.00535593    FALSE
#> 261            NA         FALSE             NA        0.68898334    FALSE
#> 262            NA          TRUE             NA        0.91591408    FALSE
#> 263            NA         FALSE             NA        0.14438535    FALSE
#> 264            NA          TRUE             NA        1.06044760    FALSE
#> 265            NA         FALSE             NA        0.41034628    FALSE
#> 266            NA         FALSE             NA        0.57044842    FALSE
#> 267            NA          TRUE             NA        1.21868646    FALSE
#> 268            NA          TRUE             NA        1.08184684    FALSE
#> 269            NA         FALSE             NA        0.88691896    FALSE
#> 270            NA         FALSE             NA        0.33736467    FALSE
#> 271            NA         FALSE             NA        0.69901737    FALSE
#> 272            NA         FALSE             NA        0.03398408    FALSE
#> 273            NA         FALSE             NA        0.44644304    FALSE
#> 274            NA         FALSE             NA        0.88691896    FALSE
#> 275            NA          TRUE             NA        1.13025736    FALSE
#> 276            NA         FALSE             NA        0.44644304    FALSE
#> 277            NA          TRUE             NA        0.85093637    FALSE
#> 278            NA          TRUE             NA        0.70109404    FALSE
#> 279            NA         FALSE             NA        0.53664404    FALSE
#> 280            NA          TRUE             NA        0.72489328    FALSE
#> 281            NA         FALSE             NA        0.48213466    FALSE
#> 282            NA         FALSE             NA        0.22832664    FALSE
#> 283            NA         FALSE             NA        0.47689698    FALSE
#> 284            NA         FALSE             NA        0.28863697    FALSE
#> 285            NA          TRUE             NA        1.25908551     TRUE
#> 286            NA          TRUE             NA        1.06567658    FALSE
#> 287            NA          TRUE             NA        0.88859990    FALSE
#> 288            NA         FALSE             NA        1.16497084    FALSE
#> 289            NA          TRUE             NA        0.56219872    FALSE
#> 290            NA         FALSE             NA        0.45057665    FALSE
#> 291            NA         FALSE             NA        0.36732697    FALSE
#> 292            NA         FALSE             NA        0.54102801    FALSE
#> 293            NA          TRUE             NA        0.70109404    FALSE
#> 294            NA         FALSE             NA        0.76852987    FALSE
#> 295            NA         FALSE             NA        0.74384731    FALSE
#> 296            NA         FALSE             NA        0.57657238    FALSE
#> 297            NA          TRUE             NA        0.50921741    FALSE
#> 298            NA         FALSE             NA        0.80833786    FALSE
#> 299            NA         FALSE             NA        0.17137155    FALSE
#> 300            NA          TRUE             NA        0.58988619    FALSE
#> 301            NA          TRUE             NA        1.25908551     TRUE
#> 302            NA          TRUE             NA        0.74196916    FALSE
#> 303            NA          TRUE             NA        1.21868646    FALSE
#> 304            NA         FALSE             NA        0.34455783    FALSE
#> 305            NA          TRUE             NA        0.65573989    FALSE
#> 306            NA         FALSE             NA        0.53664404    FALSE
#> 307            NA         FALSE             NA        0.33192464    FALSE
#> 308            NA         FALSE             NA        1.15261935    FALSE
#> 309            NA         FALSE             NA        0.39287746    FALSE
#> 310            NA         FALSE             NA        0.19003027    FALSE
#> 311            NA         FALSE             NA        0.30152470    FALSE
#> 312            NA         FALSE             NA        1.18679841    FALSE
#> 313            NA         FALSE             NA        0.36173491    FALSE
#> 314            NA         FALSE             NA        0.42564898    FALSE
#> 315            NA         FALSE             NA        0.36732697    FALSE
#> 316            NA          TRUE             NA        0.50921741    FALSE
#> 317            NA         FALSE             NA        0.64859783    FALSE
#> 318            NA         FALSE             NA        0.48244826    FALSE
#> 319            NA         FALSE             NA        0.70688745    FALSE
#> 320            NA         FALSE             NA        0.08781981    FALSE
#> 321            NA         FALSE             NA        0.38141360    FALSE
#> 322            NA         FALSE             NA        0.22832664    FALSE
#> 323            NA          TRUE             NA        0.69483634    FALSE
#> 324            NA         FALSE             NA        0.13671396    FALSE
#> 325            NA         FALSE             NA        1.18679841    FALSE
#> 326            NA         FALSE             NA        0.36656035    FALSE
#> 327            NA         FALSE             NA        0.26225445    FALSE
#> 328            NA         FALSE             NA        0.22832664    FALSE
#> 329            NA         FALSE             NA        0.19665019    FALSE
#> 330            NA         FALSE             NA        0.49201934    FALSE
#> 331            NA         FALSE             NA        0.44644304    FALSE
#> 332            NA         FALSE             NA        0.91528326    FALSE
#> 333            NA         FALSE             NA        0.40393256    FALSE
#> 334            NA         FALSE             NA        0.16991026    FALSE
#> 335            NA          TRUE             NA        0.63565529    FALSE
#> 336            NA         FALSE             NA        0.14438535    FALSE
#> 337            NA         FALSE             NA        0.68898334    FALSE
#> 338            NA          TRUE             NA        1.28956278     TRUE
#> 339            NA         FALSE             NA        0.98594918    FALSE
#> 340            NA         FALSE             NA        0.88525907    FALSE
#> 341            NA         FALSE             NA        0.88691896    FALSE
#> 342            NA         FALSE             NA        0.22832664    FALSE
#> 343            NA         FALSE             NA        0.34455783    FALSE
#> 344            NA         FALSE             NA        0.64966355    FALSE
#> 345            NA         FALSE             NA        0.14244058    FALSE
#> 346            NA         FALSE             NA        0.74991154    FALSE
#> 347            NA         FALSE             NA        0.32970858    FALSE
#> 348            NA          TRUE             NA        1.03123260    FALSE
#> 349            NA         FALSE             NA        0.45140819    FALSE
#> 350            NA         FALSE             NA        0.44260390    FALSE
#> 351            NA         FALSE             NA        0.66086470    FALSE
#> 352            NA         FALSE             NA        0.52033911    FALSE
#> 353            NA          TRUE             NA        0.74196916    FALSE
#> 354            NA          TRUE             NA        0.74803357    FALSE
#> 355            NA         FALSE             NA        0.28831438    FALSE
#> 356            NA          TRUE             NA        0.74803357    FALSE
#> 357            NA          TRUE             NA        0.95036598    FALSE
#> 358            NA         FALSE             NA        0.37215068    FALSE
#> 359            NA         FALSE             NA        0.26225445    FALSE
#> 360            NA         FALSE             NA        0.73053711    FALSE
#> 361            NA         FALSE             NA        0.19665019    FALSE
#> 362            NA         FALSE             NA        0.14438535    FALSE
#> 363            NA         FALSE             NA        0.58965727    FALSE
#> 364            NA          TRUE             NA        0.83763405    FALSE
#> 365            NA         FALSE             NA        0.58965727    FALSE
#> 366            NA          TRUE             NA        0.82413355    FALSE
#> 367            NA         FALSE             NA        0.45032514    FALSE
#> 368            NA         FALSE             NA        0.23833295    FALSE
#> 369            NA         FALSE             NA        0.30152470    FALSE
#> 370            NA         FALSE             NA        0.34455783    FALSE
#> 371            NA         FALSE             NA        0.22832664    FALSE
#> 372            NA          TRUE             NA        0.74983458    FALSE
#> 373            NA         FALSE             NA        0.36732697    FALSE
#> 374            NA         FALSE             NA        0.15992757    FALSE
#> 375            NA         FALSE             NA        1.16497084    FALSE
#> 376            NA          TRUE             NA        1.08276690    FALSE
#> 377            NA         FALSE             NA        0.14438535    FALSE
#> 378            NA          TRUE             NA        0.71755775    FALSE
#> 379            NA          TRUE             NA        0.96065467    FALSE
#> 380            NA          TRUE             NA        0.75599753    FALSE
#> 381            NA         FALSE             NA        0.63007310    FALSE
#> 382            NA         FALSE             NA        0.24501652    FALSE
#> 383            NA          TRUE             NA        0.83246770    FALSE
#> 384            NA         FALSE             NA        0.74362005    FALSE
#> 385            NA          TRUE             NA        0.71160615    FALSE
#> 386            NA         FALSE             NA        0.59688798    FALSE
#> 387            NA         FALSE             NA        0.39287746    FALSE
#> 388            NA          TRUE             NA        0.91591408    FALSE
#> 389            NA         FALSE             NA        0.66086470    FALSE
#> 390            NA          TRUE             NA        0.88859990    FALSE
#> 391            NA         FALSE             NA        0.08781981    FALSE
#> 392            NA         FALSE             NA        0.74991154    FALSE
#> 393            NA          TRUE             NA        0.82332375    FALSE
#> 394            NA          TRUE             NA        0.88498875    FALSE
#> 395            NA          TRUE             NA        1.28956278     TRUE
#> 396            NA         FALSE             NA        0.45391410    FALSE
#> 397            NA          TRUE             NA        0.51252549    FALSE
#> 398            NA         FALSE             NA        0.98594918    FALSE
#> 399            NA          TRUE             NA        1.25156738    FALSE
#> 400            NA         FALSE             NA        0.54554096    FALSE
#> 401            NA          TRUE             NA        1.29218589     TRUE
#> 402            NA         FALSE             NA        0.18456137    FALSE
#> 403            NA         FALSE             NA        0.38141360    FALSE
#> 404            NA         FALSE             NA        0.94356626    FALSE
#> 405            NA          TRUE             NA        1.06567658    FALSE
#> 406            NA         FALSE             NA        0.38471883    FALSE
#> 407            NA         FALSE             NA        0.41922966    FALSE
#> 408            NA         FALSE             NA        0.08781981    FALSE
#> 409            NA         FALSE             NA        0.34358633    FALSE
#> 410            NA         FALSE             NA        0.57235299    FALSE
#> 411            NA          TRUE             NA        1.28956278     TRUE
#> 412            NA         FALSE             NA        0.19665019    FALSE
#> 413            NA         FALSE             NA        0.44071610    FALSE
#> 414            NA         FALSE             NA        0.88525907    FALSE
#> 415            NA         FALSE             NA        0.54554096    FALSE
#> 416            NA          TRUE             NA        0.52105613    FALSE
#> 417            NA          TRUE             NA        0.56219872    FALSE
#> 418            NA          TRUE             NA        0.53912398    FALSE
#> 419            NA         FALSE             NA        0.70259192    FALSE
#> 420            NA          TRUE             NA        1.24678416    FALSE
#> 421            NA         FALSE             NA        0.14438535    FALSE
#> 422            NA         FALSE             NA        0.54554096    FALSE
#> 423            NA          TRUE             NA        0.86176209    FALSE
#> 424            NA         FALSE             NA        0.20154480    FALSE
#> 425            NA         FALSE             NA        0.33724290    FALSE
#> 426            NA         FALSE             NA        1.01365762    FALSE
#> 427            NA          TRUE             NA        0.83763405    FALSE
#> 428            NA         FALSE             NA        0.55784987    FALSE
#> 429            NA         FALSE             NA        0.34455783    FALSE
#> 430            NA         FALSE             NA        0.34120679    FALSE
#> 431            NA         FALSE             NA        0.34295472    FALSE
#> 432            NA          TRUE             NA        0.69287388    FALSE
#> 433            NA         FALSE             NA        0.94356626    FALSE
#> 434            NA         FALSE             NA        0.03398408    FALSE
#> 435            NA         FALSE             NA        0.51352965    FALSE
#> 436            NA          TRUE             NA        0.87869156    FALSE
#> 437            NA          TRUE             NA        1.00872678    FALSE
#> 438            NA         FALSE             NA        0.22832664    FALSE
#> 439            NA         FALSE             NA        0.87608355    FALSE
#> 440            NA         FALSE             NA        0.45913361    FALSE
#> 441            NA         FALSE             NA        0.27905408    FALSE
#> 442            NA         FALSE             NA        0.57235299    FALSE
#> 443            NA          TRUE             NA        0.84752923    FALSE
#> 444            NA         FALSE             NA        1.16497084    FALSE
#> 445            NA         FALSE             NA        0.38685098    FALSE
#> 446            NA         FALSE             NA        0.19003027    FALSE
#> 447            NA         FALSE             NA        0.20610327    FALSE
#> 448            NA         FALSE             NA        0.30152470    FALSE
#> 449            NA          TRUE             NA        0.66681240    FALSE
#> 450            NA         FALSE             NA        0.44644304    FALSE
#> 451            NA         FALSE             NA        0.23833295    FALSE
#> 452            NA          TRUE             NA        0.64435985    FALSE
#> 453            NA          TRUE             NA        1.06044760    FALSE
#> 454            NA         FALSE             NA        0.31886754    FALSE
#> 455            NA          TRUE             NA        0.65573989    FALSE
#> 456            NA         FALSE             NA        0.26225445    FALSE
#> 457            NA         FALSE             NA        0.61876632    FALSE
#> 458            NA         FALSE             NA        0.65189675    FALSE
#> 459            NA         FALSE             NA        0.40714603    FALSE
#> 460            NA         FALSE             NA        0.30152470    FALSE
#> 461            NA         FALSE             NA        0.27905408    FALSE
#> 462            NA         FALSE             NA        0.91236312    FALSE
#> 463            NA         FALSE             NA        0.91236312    FALSE
#> 464            NA         FALSE             NA        1.18679841    FALSE
#> 465            NA         FALSE             NA        0.88132242    FALSE
#> 466            NA          TRUE             NA        0.86292108    FALSE
#> 467            NA         FALSE             NA        0.85105892    FALSE
#> 468            NA          TRUE             NA        0.90538194    FALSE
#> 469            NA          TRUE             NA        1.21868646    FALSE
#> 470            NA         FALSE             NA        0.19665019    FALSE
#> 471            NA         FALSE             NA        1.18679841    FALSE
#> 472            NA          TRUE             NA        0.62797952    FALSE
#> 473            NA         FALSE             NA        0.24501652    FALSE
#> 474            NA          TRUE             NA        0.59340560    FALSE
#> 475            NA         FALSE             NA        0.33192464    FALSE
#> 476            NA          TRUE             NA        0.56219872    FALSE
#> 477            NA         FALSE             NA        0.67757773    FALSE
#> 478            NA         FALSE             NA        0.19959542    FALSE
#> 479            NA         FALSE             NA        0.70749381    FALSE
#> 480            NA         FALSE             NA        1.00535593    FALSE
#> 
#> $variable_contrib
#>                  Dim1        Dim2
#> region     0.01672236 0.192477187
#> farm_size  0.21121170 0.148998828
#> extension  0.27415514 0.387154464
#> adoption   0.13596828 0.001143809
#> soil_test  0.29841325 0.033960115
#> irrigation 0.06352927 0.236265598
#> 
#> $eta2
#>                  Dim1        Dim2
#> region     0.02605797 0.260529129
#> farm_size  0.32912514 0.201678627
#> extension  0.42720811 0.524036208
#> adoption   0.21187547 0.001548212
#> soil_test  0.46500882 0.045967002
#> irrigation 0.09899585 0.319799304
#> 
#> $v_test
#>                              Dim1       Dim2
#> region:Coastal zone     0.5771117 -7.1141116
#> region:Highland         1.7735774  0.7839243
#> region:Interior        -2.4360230  6.1796537
#> farm_size:small        -5.9205786  6.5224868
#> farm_size:medium       -0.5000713 -6.2884427
#> farm_size:large         8.6230327 -1.0038569
#> extension:cooperative   5.4462208 -4.4764334
#> extension:none         -9.4850458 -3.6297311
#> extension:private      -0.2381596 10.9942412
#> extension:public        3.4236305 -2.3559334
#> adoption:no            -7.1160549 -0.6082949
#> adoption:yes            7.1160549  0.6082949
#> soil_test:no          -10.5421586 -3.3145307
#> soil_test:yes          10.5421586  3.3145307
#> irrigation:drip         1.7492994  7.7063177
#> irrigation:rainfed     -4.8073579 -0.2536412
#> irrigation:sprinkler    3.8506922 -6.1562015
#> 
#> $individual_contrib
#>             Dim1         Dim2
#> 1   1.461209e-03 8.757973e-04
#> 2   1.891543e-02 1.750134e-03
#> 3   6.955740e-03 5.480154e-03
#> 4   3.485541e-03 1.681927e-02
#> 5   2.246435e-03 5.355746e-03
#> 6   3.652996e-03 2.854094e-04
#> 7   4.217973e-03 9.007720e-03
#> 8   3.115182e-03 9.492477e-05
#> 9   8.264135e-05 2.308293e-03
#> 10  2.588815e-03 3.203228e-03
#> 11  1.279069e-04 5.250495e-03
#> 12  1.164609e-03 9.622084e-03
#> 13  1.811667e-02 3.534524e-04
#> 14  5.851284e-03 1.112878e-03
#> 15  5.771105e-04 8.414137e-03
#> 16  1.315068e-04 7.656361e-03
#> 17  1.805393e-02 7.796525e-03
#> 18  1.811667e-02 3.534524e-04
#> 19  1.742919e-03 8.161882e-04
#> 20  1.512495e-02 1.255757e-03
#> 21  4.689894e-03 3.368398e-03
#> 22  1.570324e-03 1.368650e-02
#> 23  1.126523e-04 2.553531e-04
#> 24  1.025534e-02 8.963867e-03
#> 25  4.544671e-04 2.586825e-03
#> 26  2.211884e-03 3.463884e-03
#> 27  1.071037e-02 1.510112e-02
#> 28  1.486673e-02 4.501779e-03
#> 29  1.252932e-02 1.045778e-04
#> 30  1.616814e-03 2.408010e-04
#> 31  7.060990e-03 8.959300e-04
#> 32  1.852874e-05 1.078965e-10
#> 33  3.115182e-03 9.492477e-05
#> 34  1.252932e-02 1.045778e-04
#> 35  1.319230e-03 2.207612e-02
#> 36  3.115182e-03 9.492477e-05
#> 37  6.589986e-03 5.787213e-03
#> 38  5.771105e-04 8.414137e-03
#> 39  2.732878e-03 2.172869e-03
#> 40  2.673359e-03 6.627670e-03
#> 41  2.796148e-03 1.074345e-03
#> 42  5.816425e-04 2.932784e-04
#> 43  3.648320e-03 5.136550e-07
#> 44  1.443231e-06 1.537084e-03
#> 45  3.080341e-04 2.892554e-02
#> 46  3.789688e-06 2.097121e-02
#> 47  1.847949e-06 1.458183e-02
#> 48  1.908129e-02 3.099309e-03
#> 49  1.353228e-03 4.279821e-03
#> 50  2.133856e-03 1.293152e-03
#> 51  6.873817e-04 1.700776e-03
#> 52  2.811021e-03 2.170168e-03
#> 53  5.771105e-04 8.414137e-03
#> 54  9.279517e-03 2.260323e-04
#> 55  7.956883e-03 1.059235e-03
#> 56  5.322696e-03 1.232905e-05
#> 57  2.195338e-06 4.786744e-03
#> 58  6.999207e-03 4.010605e-03
#> 59  4.263069e-05 4.933478e-04
#> 60  1.798139e-03 4.356779e-03
#> 61  3.080341e-04 2.892554e-02
#> 62  4.327392e-03 5.186111e-03
#> 63  1.071037e-02 1.510112e-02
#> 64  1.452014e-04 2.025579e-03
#> 65  2.246435e-03 5.355746e-03
#> 66  2.732878e-03 2.172869e-03
#> 67  1.289164e-04 1.886481e-03
#> 68  1.901691e-02 2.644718e-03
#> 69  1.523774e-03 1.096639e-03
#> 70  2.002410e-04 4.364479e-04
#> 71  7.272856e-04 8.419440e-04
#> 72  2.256075e-02 4.173634e-05
#> 73  9.668496e-05 2.305510e-03
#> 74  2.459308e-03 5.150551e-04
#> 75  6.873817e-04 1.700776e-03
#> 76  2.195338e-06 4.786744e-03
#> 77  3.705612e-03 3.503823e-03
#> 78  3.726088e-03 9.346632e-06
#> 79  4.615482e-03 3.915659e-03
#> 80  3.770216e-06 1.381048e-04
#> 81  1.625955e-03 8.150587e-04
#> 82  5.816425e-04 2.932784e-04
#> 83  1.715247e-05 8.897444e-03
#> 84  2.842591e-04 1.796368e-05
#> 85  2.256075e-02 4.173634e-05
#> 86  1.261175e-03 1.029811e-03
#> 87  7.647516e-04 3.898940e-04
#> 88  5.816425e-04 2.932784e-04
#> 89  6.110260e-04 1.081447e-05
#> 90  3.792694e-03 1.049302e-04
#> 91  3.115182e-03 9.492477e-05
#> 92  1.333031e-02 1.265893e-04
#> 93  2.005372e-03 7.049005e-04
#> 94  1.874984e-06 5.310562e-04
#> 95  1.805425e-04 7.255030e-03
#> 96  1.126523e-04 2.553531e-04
#> 97  4.689894e-03 3.368398e-03
#> 98  4.291949e-04 3.022071e-02
#> 99  1.366567e-02 2.221972e-03
#> 100 9.926911e-03 3.046244e-03
#> 101 1.252932e-02 1.045778e-04
#> 102 5.816425e-04 2.932784e-04
#> 103 1.452014e-04 2.025579e-03
#> 104 5.513633e-03 1.447911e-03
#> 105 2.848208e-04 4.684308e-05
#> 106 8.991564e-03 3.537868e-05
#> 107 1.206005e-03 6.194123e-04
#> 108 6.378291e-03 1.229863e-02
#> 109 8.719601e-04 2.759750e-03
#> 110 6.959526e-04 2.816999e-03
#> 111 6.064925e-03 1.084367e-03
#> 112 2.189805e-03 2.479767e-03
#> 113 4.327392e-03 5.186111e-03
#> 114 2.725208e-04 1.002114e-02
#> 115 5.497014e-04 9.024698e-04
#> 116 2.725208e-04 1.002114e-02
#> 117 6.411103e-04 1.594380e-02
#> 118 1.461209e-03 8.757973e-04
#> 119 7.647516e-04 3.898940e-04
#> 120 7.843050e-03 8.278263e-04
#> 121 6.110260e-04 1.081447e-05
#> 122 1.126523e-04 2.553531e-04
#> 123 5.003029e-03 6.621921e-04
#> 124 3.984517e-03 8.371867e-03
#> 125 5.003029e-03 6.621921e-04
#> 126 5.141960e-03 6.625007e-03
#> 127 6.826901e-04 2.959607e-03
#> 128 4.223889e-06 1.044272e-03
#> 129 7.272856e-04 8.419440e-04
#> 130 1.452014e-04 2.025579e-03
#> 131 5.816425e-04 2.932784e-04
#> 132 5.056032e-03 4.563990e-03
#> 133 6.873817e-04 1.700776e-03
#> 134 2.457513e-04 1.894809e-04
#> 135 1.908129e-02 3.099309e-03
#> 136 1.426750e-02 5.228414e-03
#> 137 1.126523e-04 2.553531e-04
#> 138 2.405377e-03 6.740749e-03
#> 139 1.114625e-03 1.576182e-02
#> 140 7.117159e-04 9.736750e-03
#> 141 4.647228e-03 1.982301e-03
#> 142 6.281763e-05 1.036483e-03
#> 143 3.341451e-03 8.952827e-03
#> 144 8.861953e-03 1.103926e-05
#> 145 2.029142e-04 9.119212e-03
#> 146 5.328343e-03 4.461404e-04
#> 147 1.523774e-03 1.096639e-03
#> 148 1.570324e-03 1.368650e-02
#> 149 6.064925e-03 1.084367e-03
#> 150 1.847949e-06 1.458183e-02
#> 151 3.770216e-06 1.381048e-04
#> 152 8.991564e-03 3.537868e-05
#> 153 4.505759e-03 7.332786e-03
#> 154 8.830359e-03 4.299801e-03
#> 155 4.291949e-04 3.022071e-02
#> 156 3.033085e-03 3.136771e-04
#> 157 8.769251e-05 4.750745e-03
#> 158 1.366567e-02 2.221972e-03
#> 159 1.574173e-02 1.080901e-02
#> 160 3.051613e-03 1.983758e-03
#> 161 7.724078e-03 2.194763e-02
#> 162 1.211295e-05 6.151911e-04
#> 163 1.625955e-03 8.150587e-04
#> 164 1.127956e-02 3.458530e-03
#> 165 3.789688e-06 2.097121e-02
#> 166 1.473694e-04 2.564036e-03
#> 167 5.005321e-04 2.669905e-03
#> 168 3.770216e-06 1.381048e-04
#> 169 1.571109e-03 3.716681e-04
#> 170 5.220805e-03 4.009209e-05
#> 171 4.291949e-04 3.022071e-02
#> 172 6.110260e-04 1.081447e-05
#> 173 8.693647e-05 3.487324e-03
#> 174 9.926911e-03 3.046244e-03
#> 175 3.051613e-03 1.983758e-03
#> 176 3.769677e-05 4.971152e-03
#> 177 1.353228e-03 4.279821e-03
#> 178 8.367884e-04 4.404999e-03
#> 179 4.515197e-03 3.919286e-03
#> 180 9.468534e-03 1.781026e-02
#> 181 1.126523e-04 2.553531e-04
#> 182 3.051613e-03 1.983758e-03
#> 183 1.074812e-03 1.247896e-02
#> 184 4.581105e-05 6.975108e-04
#> 185 1.812411e-03 1.410433e-05
#> 186 1.645619e-02 3.275815e-05
#> 187 3.984517e-03 8.371867e-03
#> 188 4.924837e-03 7.807543e-05
#> 189 1.452014e-04 2.025579e-03
#> 190 8.957523e-05 2.047174e-03
#> 191 1.677046e-03 2.417011e-04
#> 192 1.985941e-03 6.580595e-03
#> 193 1.127956e-02 3.458530e-03
#> 194 1.852874e-05 1.078965e-10
#> 195 9.129390e-04 3.819717e-03
#> 196 3.969095e-03 9.691154e-03
#> 197 7.603516e-03 1.004013e-02
#> 198 5.816425e-04 2.932784e-04
#> 199 9.973444e-03 2.694178e-03
#> 200 1.711102e-05 3.873810e-03
#> 201 1.203319e-03 5.295815e-05
#> 202 5.220805e-03 4.009209e-05
#> 203 7.338404e-03 4.818720e-03
#> 204 1.908129e-02 3.099309e-03
#> 205 1.962525e-04 2.538145e-03
#> 206 2.002410e-04 4.364479e-04
#> 207 1.276829e-04 6.375781e-04
#> 208 7.272856e-04 8.419440e-04
#> 209 9.876238e-04 7.075412e-03
#> 210 3.115182e-03 9.492477e-05
#> 211 4.223889e-06 1.044272e-03
#> 212 1.443432e-03 6.006931e-03
#> 213 1.025534e-02 8.963867e-03
#> 214 1.415572e-03 2.482842e-04
#> 215 2.246435e-03 5.355746e-03
#> 216 7.647516e-04 3.898940e-04
#> 217 3.550510e-03 2.984087e-03
#> 218 5.851284e-03 1.112878e-03
#> 219 7.243517e-04 2.227802e-03
#> 220 7.272856e-04 8.419440e-04
#> 221 1.203319e-03 5.295815e-05
#> 222 1.132915e-02 2.331827e-03
#> 223 1.132915e-02 2.331827e-03
#> 224 2.256075e-02 4.173634e-05
#> 225 1.204334e-02 4.812828e-04
#> 226 1.092011e-05 1.374067e-02
#> 227 1.153032e-02 1.035503e-04
#> 228 1.730251e-03 1.314809e-02
#> 229 1.071037e-02 1.510112e-02
#> 230 6.110260e-04 1.081447e-05
#> 231 2.256075e-02 4.173634e-05
#> 232 1.995219e-03 4.986755e-03
#> 233 6.281763e-05 1.036483e-03
#> 234 1.861628e-03 4.360605e-03
#> 235 1.289164e-04 1.886481e-03
#> 236 1.353228e-03 4.279821e-03
#> 237 5.744430e-03 1.866494e-03
#> 238 5.464797e-04 1.066778e-04
#> 239 7.719262e-03 3.583019e-04
#> 240 1.512495e-02 1.255757e-03
#> 
#> $individual_cos2
#>     Dim1 Dim2
#> 1     NA   NA
#> 2     NA   NA
#> 3     NA   NA
#> 4     NA   NA
#> 5     NA   NA
#> 6     NA   NA
#> 7     NA   NA
#> 8     NA   NA
#> 9     NA   NA
#> 10    NA   NA
#> 11    NA   NA
#> 12    NA   NA
#> 13    NA   NA
#> 14    NA   NA
#> 15    NA   NA
#> 16    NA   NA
#> 17    NA   NA
#> 18    NA   NA
#> 19    NA   NA
#> 20    NA   NA
#> 21    NA   NA
#> 22    NA   NA
#> 23    NA   NA
#> 24    NA   NA
#> 25    NA   NA
#> 26    NA   NA
#> 27    NA   NA
#> 28    NA   NA
#> 29    NA   NA
#> 30    NA   NA
#> 31    NA   NA
#> 32    NA   NA
#> 33    NA   NA
#> 34    NA   NA
#> 35    NA   NA
#> 36    NA   NA
#> 37    NA   NA
#> 38    NA   NA
#> 39    NA   NA
#> 40    NA   NA
#> 41    NA   NA
#> 42    NA   NA
#> 43    NA   NA
#> 44    NA   NA
#> 45    NA   NA
#> 46    NA   NA
#> 47    NA   NA
#> 48    NA   NA
#> 49    NA   NA
#> 50    NA   NA
#> 51    NA   NA
#> 52    NA   NA
#> 53    NA   NA
#> 54    NA   NA
#> 55    NA   NA
#> 56    NA   NA
#> 57    NA   NA
#> 58    NA   NA
#> 59    NA   NA
#> 60    NA   NA
#> 61    NA   NA
#> 62    NA   NA
#> 63    NA   NA
#> 64    NA   NA
#> 65    NA   NA
#> 66    NA   NA
#> 67    NA   NA
#> 68    NA   NA
#> 69    NA   NA
#> 70    NA   NA
#> 71    NA   NA
#> 72    NA   NA
#> 73    NA   NA
#> 74    NA   NA
#> 75    NA   NA
#> 76    NA   NA
#> 77    NA   NA
#> 78    NA   NA
#> 79    NA   NA
#> 80    NA   NA
#> 81    NA   NA
#> 82    NA   NA
#> 83    NA   NA
#> 84    NA   NA
#> 85    NA   NA
#> 86    NA   NA
#> 87    NA   NA
#> 88    NA   NA
#> 89    NA   NA
#> 90    NA   NA
#> 91    NA   NA
#> 92    NA   NA
#> 93    NA   NA
#> 94    NA   NA
#> 95    NA   NA
#> 96    NA   NA
#> 97    NA   NA
#> 98    NA   NA
#> 99    NA   NA
#> 100   NA   NA
#> 101   NA   NA
#> 102   NA   NA
#> 103   NA   NA
#> 104   NA   NA
#> 105   NA   NA
#> 106   NA   NA
#> 107   NA   NA
#> 108   NA   NA
#> 109   NA   NA
#> 110   NA   NA
#> 111   NA   NA
#> 112   NA   NA
#> 113   NA   NA
#> 114   NA   NA
#> 115   NA   NA
#> 116   NA   NA
#> 117   NA   NA
#> 118   NA   NA
#> 119   NA   NA
#> 120   NA   NA
#> 121   NA   NA
#> 122   NA   NA
#> 123   NA   NA
#> 124   NA   NA
#> 125   NA   NA
#> 126   NA   NA
#> 127   NA   NA
#> 128   NA   NA
#> 129   NA   NA
#> 130   NA   NA
#> 131   NA   NA
#> 132   NA   NA
#> 133   NA   NA
#> 134   NA   NA
#> 135   NA   NA
#> 136   NA   NA
#> 137   NA   NA
#> 138   NA   NA
#> 139   NA   NA
#> 140   NA   NA
#> 141   NA   NA
#> 142   NA   NA
#> 143   NA   NA
#> 144   NA   NA
#> 145   NA   NA
#> 146   NA   NA
#> 147   NA   NA
#> 148   NA   NA
#> 149   NA   NA
#> 150   NA   NA
#> 151   NA   NA
#> 152   NA   NA
#> 153   NA   NA
#> 154   NA   NA
#> 155   NA   NA
#> 156   NA   NA
#> 157   NA   NA
#> 158   NA   NA
#> 159   NA   NA
#> 160   NA   NA
#> 161   NA   NA
#> 162   NA   NA
#> 163   NA   NA
#> 164   NA   NA
#> 165   NA   NA
#> 166   NA   NA
#> 167   NA   NA
#> 168   NA   NA
#> 169   NA   NA
#> 170   NA   NA
#> 171   NA   NA
#> 172   NA   NA
#> 173   NA   NA
#> 174   NA   NA
#> 175   NA   NA
#> 176   NA   NA
#> 177   NA   NA
#> 178   NA   NA
#> 179   NA   NA
#> 180   NA   NA
#> 181   NA   NA
#> 182   NA   NA
#> 183   NA   NA
#> 184   NA   NA
#> 185   NA   NA
#> 186   NA   NA
#> 187   NA   NA
#> 188   NA   NA
#> 189   NA   NA
#> 190   NA   NA
#> 191   NA   NA
#> 192   NA   NA
#> 193   NA   NA
#> 194   NA   NA
#> 195   NA   NA
#> 196   NA   NA
#> 197   NA   NA
#> 198   NA   NA
#> 199   NA   NA
#> 200   NA   NA
#> 201   NA   NA
#> 202   NA   NA
#> 203   NA   NA
#> 204   NA   NA
#> 205   NA   NA
#> 206   NA   NA
#> 207   NA   NA
#> 208   NA   NA
#> 209   NA   NA
#> 210   NA   NA
#> 211   NA   NA
#> 212   NA   NA
#> 213   NA   NA
#> 214   NA   NA
#> 215   NA   NA
#> 216   NA   NA
#> 217   NA   NA
#> 218   NA   NA
#> 219   NA   NA
#> 220   NA   NA
#> 221   NA   NA
#> 222   NA   NA
#> 223   NA   NA
#> 224   NA   NA
#> 225   NA   NA
#> 226   NA   NA
#> 227   NA   NA
#> 228   NA   NA
#> 229   NA   NA
#> 230   NA   NA
#> 231   NA   NA
#> 232   NA   NA
#> 233   NA   NA
#> 234   NA   NA
#> 235   NA   NA
#> 236   NA   NA
#> 237   NA   NA
#> 238   NA   NA
#> 239   NA   NA
#> 240   NA   NA
#> 
#> $rankings
#> $rankings$categories
#>    dimension   variable     category                 label   role   n
#> 1          1  soil_test           no          soil_test:no active  72
#> 2          1  extension         none        extension:none active  49
#> 3          1  farm_size        large       farm_size:large active  39
#> 4          1  soil_test          yes         soil_test:yes active 168
#> 5          1   adoption           no           adoption:no active 110
#> 6          1   adoption          yes          adoption:yes active 130
#> 7          1  extension  cooperative extension:cooperative active  54
#> 8          2  extension      private     extension:private active  50
#> 9          2 irrigation         drip       irrigation:drip active  41
#> 10         2     region Coastal zone   region:Coastal zone active  71
#> 11         2  farm_size       medium      farm_size:medium active  72
#> 12         2 irrigation    sprinkler  irrigation:sprinkler active  68
#> 13         2     region     Interior       region:Interior active  75
#> 14         2  farm_size        small       farm_size:small active 129
#>    proportion       mass  coordinate contribution      cos2 cos2_selected
#> 1   0.3000000 0.05000000 -0.22821722   0.20888927 0.6288357            NA
#> 2   0.2041667 0.03402778 -0.26539244   0.19224719 0.6915725            NA
#> 3   0.1625000 0.02708333  0.27743180   0.16721063 0.7598337            NA
#> 4   0.7000000 0.11666667  0.09780738   0.08952397 0.6288357            NA
#> 5   0.4583333 0.07638889 -0.10963396   0.07364948 0.8690091            NA
#> 6   0.5416667 0.09027778  0.09276720   0.06231879 0.8690091            NA
#> 7   0.2250000 0.03750000  0.14324693   0.06172359 0.5157729            NA
#> 8   0.2083333 0.03472222  0.20638897   0.29579985 0.6306911            NA
#> 9   0.1708333 0.02847222  0.16349743   0.15221615 0.5348279            NA
#> 10  0.2958333 0.04930556 -0.10569739   0.11016455 0.6053666            NA
#> 11  0.3000000 0.05000000 -0.09250409   0.08556760 0.7592421            NA
#> 12  0.2833333 0.04722222 -0.09428704   0.08395913 0.3839499            NA
#> 13  0.3125000 0.05208333  0.08826833   0.08115701 0.5306257            NA
#> 14  0.5375000 0.08958333  0.05826520   0.06082235 0.2507004            NA
#>    distance2_full mean_coordinate     v_test sparse above_average
#> 1              NA      -0.5308415 -10.542159  FALSE          TRUE
#> 2              NA      -0.6173125  -9.485046  FALSE          TRUE
#> 3              NA       0.6453164   8.623033  FALSE          TRUE
#> 4              NA       0.2275035  10.542159  FALSE          TRUE
#> 5              NA      -0.2550126  -7.116055  FALSE          TRUE
#> 6              NA       0.2157799   7.116055  FALSE          TRUE
#> 7              NA       0.3331976   5.446221  FALSE          TRUE
#> 8              NA       0.6584473  10.994241  FALSE          TRUE
#> 9              NA       0.5216095   7.706318  FALSE          TRUE
#> 10             NA      -0.3372087  -7.114112  FALSE          TRUE
#> 11             NA      -0.2951178  -6.288443  FALSE          TRUE
#> 12             NA      -0.3008060  -6.156202  FALSE          TRUE
#> 13             NA       0.2816044   6.179654  FALSE          TRUE
#> 14             NA       0.1858848   6.522487  FALSE          TRUE
#> 
#> $rankings$variables
#>    dimension   variable   role active_categories contribution        eta2
#> 1          1  soil_test active                 2  0.298413248 0.465008818
#> 2          1  extension active                 4  0.274155143 0.427208108
#> 3          1  farm_size active                 3  0.211211700 0.329125142
#> 4          1   adoption active                 2  0.135968277 0.211875472
#> 5          1 irrigation active                 3  0.063529273 0.098995847
#> 6          1     region active                 3  0.016722358 0.026057972
#> 7          2  extension active                 4  0.387154464 0.524036208
#> 8          2 irrigation active                 3  0.236265598 0.319799304
#> 9          2     region active                 3  0.192477187 0.260529129
#> 10         2  farm_size active                 3  0.148998828 0.201678627
#> 11         2  soil_test active                 2  0.033960115 0.045967002
#> 12         2   adoption active                 2  0.001143809 0.001548212
#>    category_count_reference above_average
#> 1                 0.1176471          TRUE
#> 2                 0.2352941          TRUE
#> 3                 0.1764706          TRUE
#> 4                 0.1176471         FALSE
#> 5                 0.1764706         FALSE
#> 6                 0.1764706         FALSE
#> 7                 0.2352941          TRUE
#> 8                 0.1764706          TRUE
#> 9                 0.1764706          TRUE
#> 10                0.1764706         FALSE
#> 11                0.1176471         FALSE
#> 12                0.1176471         FALSE
#> 
#> $rankings$eta2
#>    dimension   variable   role active_categories contribution        eta2
#> 1          1  soil_test active                 2  0.298413248 0.465008818
#> 2          1  extension active                 4  0.274155143 0.427208108
#> 3          1  farm_size active                 3  0.211211700 0.329125142
#> 4          1   adoption active                 2  0.135968277 0.211875472
#> 5          1 irrigation active                 3  0.063529273 0.098995847
#> 6          1     region active                 3  0.016722358 0.026057972
#> 7          2  extension active                 4  0.387154464 0.524036208
#> 8          2 irrigation active                 3  0.236265598 0.319799304
#> 9          2     region active                 3  0.192477187 0.260529129
#> 10         2  farm_size active                 3  0.148998828 0.201678627
#> 11         2  soil_test active                 2  0.033960115 0.045967002
#> 12         2   adoption active                 2  0.001143809 0.001548212
#>    category_count_reference above_average
#> 1                 0.1176471          TRUE
#> 2                 0.2352941          TRUE
#> 3                 0.1764706          TRUE
#> 4                 0.1176471         FALSE
#> 5                 0.1764706         FALSE
#> 6                 0.1764706         FALSE
#> 7                 0.2352941          TRUE
#> 8                 0.1764706          TRUE
#> 9                 0.1764706          TRUE
#> 10                0.1764706         FALSE
#> 11                0.1176471         FALSE
#> 12                0.1176471         FALSE
#> 
#> $rankings$v_test
#>    dimension   variable     category                 label   role   n
#> 1          1  soil_test           no          soil_test:no active  72
#> 2          1  soil_test          yes         soil_test:yes active 168
#> 3          1  extension         none        extension:none active  49
#> 4          1  farm_size        large       farm_size:large active  39
#> 5          1   adoption           no           adoption:no active 110
#> 6          1   adoption          yes          adoption:yes active 130
#> 7          1  farm_size        small       farm_size:small active 129
#> 8          1  extension  cooperative extension:cooperative active  54
#> 9          1 irrigation      rainfed    irrigation:rainfed active 131
#> 10         1 irrigation    sprinkler  irrigation:sprinkler active  68
#> 11         2  extension      private     extension:private active  50
#> 12         2 irrigation         drip       irrigation:drip active  41
#> 13         2     region Coastal zone   region:Coastal zone active  71
#> 14         2  farm_size        small       farm_size:small active 129
#> 15         2  farm_size       medium      farm_size:medium active  72
#> 16         2     region     Interior       region:Interior active  75
#> 17         2 irrigation    sprinkler  irrigation:sprinkler active  68
#> 18         2  extension  cooperative extension:cooperative active  54
#> 19         2  extension         none        extension:none active  49
#> 20         2  soil_test           no          soil_test:no active  72
#>    proportion       mass  coordinate contribution       cos2 cos2_selected
#> 1   0.3000000 0.05000000 -0.22821722   0.20888927 0.62883573            NA
#> 2   0.7000000 0.11666667  0.09780738   0.08952397 0.62883573            NA
#> 3   0.2041667 0.03402778 -0.26539244   0.19224719 0.69157254            NA
#> 4   0.1625000 0.02708333  0.27743180   0.16721063 0.75983367            NA
#> 5   0.4583333 0.07638889 -0.10963396   0.07364948 0.86900912            NA
#> 6   0.5416667 0.09027778  0.09276720   0.06231879 0.86900912            NA
#> 7   0.5375000 0.08958333 -0.07783255   0.04353104 0.44736202            NA
#> 8   0.2250000 0.03750000  0.14324693   0.06172359 0.51577289            NA
#> 9   0.5458333 0.09097222 -0.06214619   0.02818300 0.72182950            NA
#> 10  0.2833333 0.04722222  0.08679187   0.02853342 0.32533337            NA
#> 11  0.2083333 0.03472222  0.20638897   0.29579985 0.63069110            NA
#> 12  0.1708333 0.02847222  0.16349743   0.15221615 0.53482793            NA
#> 13  0.2958333 0.04930556 -0.10569739   0.11016455 0.60536665            NA
#> 14  0.5375000 0.08958333  0.05826520   0.06082235 0.25070045            NA
#> 15  0.3000000 0.05000000 -0.09250409   0.08556760 0.75924211            NA
#> 16  0.3125000 0.05208333  0.08826833   0.08115701 0.53062565            NA
#> 17  0.2833333 0.04722222 -0.09428704   0.08395913 0.38394988            NA
#> 18  0.2250000 0.03750000 -0.08000574   0.04800550 0.16089041            NA
#> 19  0.2041667 0.03402778 -0.06901167   0.03241127 0.04676336            NA
#> 20  0.3000000 0.05000000 -0.04875732   0.02377208 0.02870252            NA
#>    distance2_full mean_coordinate     v_test sparse above_average
#> 1              NA      -0.5308415 -10.542159  FALSE          TRUE
#> 2              NA       0.2275035  10.542159  FALSE          TRUE
#> 3              NA      -0.6173125  -9.485046  FALSE          TRUE
#> 4              NA       0.6453164   8.623033  FALSE          TRUE
#> 5              NA      -0.2550126  -7.116055  FALSE          TRUE
#> 6              NA       0.2157799   7.116055  FALSE          TRUE
#> 7              NA      -0.1810413  -5.920579  FALSE         FALSE
#> 8              NA       0.3331976   5.446221  FALSE          TRUE
#> 9              NA      -0.1445543  -4.807358  FALSE         FALSE
#> 10             NA       0.2018810   3.850692  FALSE         FALSE
#> 11             NA       0.6584473  10.994241  FALSE          TRUE
#> 12             NA       0.5216095   7.706318  FALSE          TRUE
#> 13             NA      -0.3372087  -7.114112  FALSE          TRUE
#> 14             NA       0.1858848   6.522487  FALSE          TRUE
#> 15             NA      -0.2951178  -6.288443  FALSE          TRUE
#> 16             NA       0.2816044   6.179654  FALSE          TRUE
#> 17             NA      -0.3008060  -6.156202  FALSE          TRUE
#> 18             NA      -0.2552441  -4.476433  FALSE         FALSE
#> 19             NA      -0.2201694  -3.629731  FALSE         FALSE
#> 20             NA      -0.1555516  -3.314531  FALSE         FALSE
#> 
#> $rankings$individuals
#>    dimension individual        mass coordinate contribution cos2 cos2_selected
#> 1          1         72 0.004166667 -1.1858460   0.02256075   NA            NA
#> 2          1         85 0.004166667 -1.1858460   0.02256075   NA            NA
#> 3          1        224 0.004166667 -1.1858460   0.02256075   NA            NA
#> 4          1        231 0.004166667 -1.1858460   0.02256075   NA            NA
#> 5          1         48 0.004166667 -1.0905747   0.01908129   NA            NA
#> 6          1        135 0.004166667 -1.0905747   0.01908129   NA            NA
#> 7          1        204 0.004166667 -1.0905747   0.01908129   NA            NA
#> 8          1         68 0.004166667  1.0887333   0.01901691   NA            NA
#> 9          1          2 0.004166667 -1.0858245   0.01891543   NA            NA
#> 10         1         13 0.004166667 -1.0626511   0.01811667   NA            NA
#> 11         2         98 0.004166667  1.2791482   0.03022071   NA            NA
#> 12         2        155 0.004166667  1.2791482   0.03022071   NA            NA
#> 13         2        171 0.004166667  1.2791482   0.03022071   NA            NA
#> 14         2         45 0.004166667  1.2514377   0.02892554   NA            NA
#> 15         2         61 0.004166667  1.2514377   0.02892554   NA            NA
#> 16         2         35 0.004166667  1.0932762   0.02207612   NA            NA
#> 17         2        161 0.004166667  1.0900899   0.02194763   NA            NA
#> 18         2         46 0.004166667  1.0655657   0.02097121   NA            NA
#> 19         2        165 0.004166667  1.0655657   0.02097121   NA            NA
#> 20         2        180 0.004166667 -0.9819822   0.01781026   NA            NA
#>    above_average distance2_full distance_selected atypical
#> 1           TRUE             NA          1.186798    FALSE
#> 2           TRUE             NA          1.186798    FALSE
#> 3           TRUE             NA          1.186798    FALSE
#> 4           TRUE             NA          1.186798    FALSE
#> 5           TRUE             NA          1.164971    FALSE
#> 6           TRUE             NA          1.164971    FALSE
#> 7           TRUE             NA          1.164971    FALSE
#> 8           TRUE             NA          1.152619    FALSE
#> 9           TRUE             NA          1.128615    FALSE
#> 10          TRUE             NA          1.071618    FALSE
#> 11          TRUE             NA          1.289563     TRUE
#> 12          TRUE             NA          1.289563     TRUE
#> 13          TRUE             NA          1.289563     TRUE
#> 14          TRUE             NA          1.259086     TRUE
#> 15          TRUE             NA          1.259086     TRUE
#> 16          TRUE             NA          1.130257    FALSE
#> 17          TRUE             NA          1.292186     TRUE
#> 18          TRUE             NA          1.065677    FALSE
#> 19          TRUE             NA          1.065677    FALSE
#> 20          TRUE             NA          1.246784    FALSE
#> 
#> 
#> $metadata
#> $metadata$method
#> [1] "adjusted"
#> 
#> $metadata$weight_type
#> [1] "equal"
#> 
#> $metadata$design_inference
#> [1] FALSE
#> 
#> $metadata$effective_n
#> [1] 240
#> 
#> $metadata$v_test_available
#> [1] TRUE
#> 
#> $metadata$v_test_definition
#> [1] "descriptive random-group standardized mean, not a calibrated p-value"
#> 
#> $metadata$category_cos2
#> [1] "backend method-specific quality; adjusted may be clipped by ca"
#> 
#> $metadata$individual_contribution
#> [1] "projected score-cloud share, not adjusted/Burt inertia contribution"
#> 
#> $metadata$eta2
#> [1] "weighted score variance explained by all levels, including passive levels"
#> 
#> $metadata$sparse_prop
#> [1] 0.01
#> 
#> $metadata$sparse_n
#> [1] 5
#> 
#> $metadata$outlier_prob
#> [1] 0.975
#> 
#> $metadata$outlier_cutoff
#> [1] 1.251755
#> 
#> $metadata$outlier_definition
#> [1] "unweighted empirical quantile of centered selected-axis distances; no automatic exclusion"
#> 
#> $metadata$engine
#> [1] "ca::mjca"
#> 
#> $metadata$axes
#> [1] 1 2
#> 
#> $metadata$top_n
#> [1] 10
#> 
#> $metadata$min_contribution
#> [1] 0.05
#> 
#> $metadata$min_cos2
#> [1] 0.2
#> 
#> $metadata$exclude_sparse
#> [1] FALSE
#> 
#> $metadata$design_present
#> [1] FALSE
#> 
#> $metadata$inertia_type
#> [1] "adjusted"
#> 
#> 
#> attr(,"class")
#> [1] "agri_mca_diagnostics" "list"
```

Thresholds are descriptive filters, not universal significance cutoffs.
They can help focus a table or figure but should not be tuned merely to
support a preferred narrative.

## 12. Make axis labeling auditable with `mca_dimdesc()`

Subjective axis naming is a common weakness in MCA reporting.
[`mca_dimdesc()`](https://wep69.github.io/agriFormFlow/reference/mca_dimdesc.md)
uses the stored respondent coordinates to rank variables and categories
associated with each axis.

``` r

desc <- mca_dimdesc(
  m_ind,
  axes = 1:2,
  top = 8,
  engine = "native"
)

desc$variables
#>    dimension   variable   role active_categories contribution        eta2
#> 1          1  soil_test active                 2  0.298413248 0.465008818
#> 2          1  extension active                 4  0.274155143 0.427208108
#> 3          1  farm_size active                 3  0.211211700 0.329125142
#> 4          1   adoption active                 2  0.135968277 0.211875472
#> 5          1 irrigation active                 3  0.063529273 0.098995847
#> 6          1     region active                 3  0.016722358 0.026057972
#> 7          2  extension active                 4  0.387154464 0.524036208
#> 8          2 irrigation active                 3  0.236265598 0.319799304
#> 9          2     region active                 3  0.192477187 0.260529129
#> 10         2  farm_size active                 3  0.148998828 0.201678627
#> 11         2  soil_test active                 2  0.033960115 0.045967002
#> 12         2   adoption active                 2  0.001143809 0.001548212
#>    category_count_reference above_average p_value
#> 1                 0.1176471          TRUE      NA
#> 2                 0.2352941          TRUE      NA
#> 3                 0.1764706          TRUE      NA
#> 4                 0.1176471         FALSE      NA
#> 5                 0.1764706         FALSE      NA
#> 6                 0.1764706         FALSE      NA
#> 7                 0.2352941          TRUE      NA
#> 8                 0.1764706          TRUE      NA
#> 9                 0.1764706          TRUE      NA
#> 10                0.1764706         FALSE      NA
#> 11                0.1176471         FALSE      NA
#> 12                0.1176471         FALSE      NA
desc$categories
#>    dimension   variable     category                 label   role   n
#> 1          1  soil_test           no          soil_test:no active  72
#> 2          1  soil_test          yes         soil_test:yes active 168
#> 3          1  extension         none        extension:none active  49
#> 4          1  farm_size        large       farm_size:large active  39
#> 5          1   adoption           no           adoption:no active 110
#> 6          1   adoption          yes          adoption:yes active 130
#> 7          1  farm_size        small       farm_size:small active 129
#> 8          1  extension  cooperative extension:cooperative active  54
#> 9          2  extension      private     extension:private active  50
#> 10         2 irrigation         drip       irrigation:drip active  41
#> 11         2     region Coastal zone   region:Coastal zone active  71
#> 12         2  farm_size        small       farm_size:small active 129
#> 13         2  farm_size       medium      farm_size:medium active  72
#> 14         2     region     Interior       region:Interior active  75
#> 15         2 irrigation    sprinkler  irrigation:sprinkler active  68
#> 16         2  extension  cooperative extension:cooperative active  54
#>    proportion       mass coordinate contribution       cos2 cos2_selected
#> 1   0.3000000 0.05000000  1.0416432   0.20888927 0.46500882     0.5109758
#> 2   0.7000000 0.11666667 -0.4464185   0.08952397 0.46500882     0.5109758
#> 3   0.2041667 0.03402778  1.2113207   0.19224719 0.37642717     0.4315525
#> 4   0.1625000 0.02708333 -1.2662714   0.16721063 0.31111587     0.3153323
#> 5   0.4583333 0.07638889  0.5003981   0.07364948 0.21187547     0.2134237
#> 6   0.5416667 0.09027778 -0.4234138   0.06231879 0.21187547     0.2134237
#> 7   0.5375000 0.08958333  0.3552482   0.04353104 0.14666632     0.3246698
#> 8   0.2250000 0.03750000 -0.6538165   0.06172359 0.12410595     0.2079489
#> 9   0.2083333 0.03472222  1.3863028   0.29579985 0.50574619     0.5059835
#> 10  0.1708333 0.02847222  1.0982029   0.15221615 0.24848256     0.2612861
#> 11  0.2958333 0.04930556 -0.7099633   0.11016455 0.21175976     0.2131533
#> 12  0.5375000 0.08958333  0.3913640   0.06082235 0.17800349     0.3246698
#> 13  0.3000000 0.05000000 -0.6213446   0.08556760 0.16545821     0.1665045
#> 14  0.3125000 0.05208333  0.5928933   0.08115701 0.15978293     0.1846123
#> 15  0.2833333 0.04722222 -0.6333206   0.08395913 0.15857246     0.2206136
#> 16  0.2250000 0.03750000 -0.5373939   0.04800550 0.08384291     0.2079489
#>    distance2_full mean_coordinate     v_test sparse above_average
#> 1       2.3333333       0.5308415  10.542159  FALSE          TRUE
#> 2       0.4285714      -0.2275035 -10.542159  FALSE          TRUE
#> 3       3.8979592       0.6173125   9.485046  FALSE          TRUE
#> 4       5.1538462      -0.6453164  -8.623033  FALSE          TRUE
#> 5       1.1818182       0.2550126   7.116055  FALSE          TRUE
#> 6       0.8461538      -0.2157799  -7.116055  FALSE          TRUE
#> 7       0.8604651       0.1810413   5.920579  FALSE         FALSE
#> 8       3.4444444      -0.3331976  -5.446221  FALSE          TRUE
#> 9       3.8000000       0.6584473  10.994241  FALSE          TRUE
#> 10      4.8536585       0.5216095   7.706318  FALSE          TRUE
#> 11      2.3802817      -0.3372087  -7.114112  FALSE          TRUE
#> 12      0.8604651       0.1858848   6.522487  FALSE          TRUE
#> 13      2.3333333      -0.2951178  -6.288443  FALSE          TRUE
#> 14      2.2000000       0.2816044   6.179654  FALSE          TRUE
#> 15      2.5294118      -0.3008060  -6.156202  FALSE          TRUE
#> 16      3.4444444      -0.2552441  -4.476433  FALSE         FALSE
cat(paste(interpret(desc), collapse = "\n"))
#> MCA dimensions were described from the stored scores.
#> Dimension 1: soil_test has descriptive eta-squared 0.465.
#> Dimension 1: extension has descriptive eta-squared 0.427.
#> Dimension 1: farm_size has descriptive eta-squared 0.329.
#> Dimension 2: extension has descriptive eta-squared 0.524.
#> Dimension 2: irrigation has descriptive eta-squared 0.320.
#> Dimension 2: region has descriptive eta-squared 0.261.
#> No confirmatory p-values are inferred from data-selected axes.
```

The native routine describes the existing MCA rather than silently
fitting a different model solely to obtain axis labels.

## 13. What the dimension description means

At variable level, the workflow asks how strongly category membership
differentiates respondent coordinates along the axis. At category level,
standardized deviations identify categories located characteristically
on positive or negative portions of the dimension.

This does not make the dimension “causal.” It provides a reproducible
description of which questionnaire variables are structurally aligned
with the axis.

## 14. Optional GDAtools engine

`GDAtools` provides dimension-description tools rooted in geometric data
analysis ([Le Roux and Rouanet 2005](#ref-lerouxRouanet2005); [Robette
2026](#ref-gdatools2025)). When available, it can serve as a backend or
cross-check.

``` r

# The GDAtools engine needs a stored specific MCA fit; an indicator
# fit from another backend is rejected rather than silently refitted.
m_spec <- mca_fit(farmer_adoption, active = vars, method = "specific",
                  nd = 2)
mca_dimdesc(
  m_spec,
  axes = 1:2,
  top = 8,
  engine = "GDAtools"
)
#> MCA dimension description | GDAtools::dimdescr 
#> $dim.1
#> $dim.1$variables
#>     variable measure association
#> 1  soil_test    Eta2       0.465
#> 2  extension    Eta2       0.427
#> 3   adoption    Eta2       0.212
#> 4 irrigation    Eta2       0.099
#> 5     region    Eta2       0.026
#> 6  farm_size    Eta2       0.026
#> 
#> $dim.1$categories
#>               categories avg.coord.in.cat sd.coord.in.cat sd.coord.in.dim
#> 1           soil_test.no            0.531           0.405            0.51
#> 2         extension.none            0.617           0.389            0.51
#> 3            adoption.no            0.255           0.458            0.51
#> 4        farm_size.small            0.181           0.449            0.51
#> 5     irrigation.rainfed            0.145           0.499            0.51
#> 6        region.Interior            0.119           0.488            0.51
#> 7       farm_size.medium            0.025           0.414            0.51
#> 8      extension.private            0.015           0.425            0.51
#> 9    region.Coastal zone           -0.029           0.517            0.51
#> 10       irrigation.drip           -0.127           0.454            0.51
#> 11       region.Highland           -0.073           0.504            0.51
#> 12      extension.public           -0.150           0.379            0.51
#> 13  irrigation.sprinkler           -0.202           0.470            0.51
#> 14 extension.cooperative           -0.333           0.353            0.51
#> 15          adoption.yes           -0.216           0.448            0.51
#> 16       farm_size.large           -0.645           0.299            0.51
#> 17         soil_test.yes           -0.228           0.358            0.51
#>       cor
#> 1   0.682
#> 2   0.614
#> 3   0.460
#> 4   0.383
#> 5   0.311
#> 6   0.158
#> 7   0.032
#> 8   0.015
#> 9  -0.037
#> 10 -0.113
#> 11 -0.115
#> 12 -0.221
#> 13 -0.249
#> 14 -0.352
#> 15 -0.460
#> 16 -0.558
#> 17 -0.682
#> 
#> 
#> $dim.2
#> $dim.2$variables
#>     variable measure association
#> 1  extension    Eta2       0.524
#> 2 irrigation    Eta2       0.320
#> 3     region    Eta2       0.261
#> 4  farm_size    Eta2       0.261
#> 5  soil_test    Eta2       0.046
#> 6   adoption    Eta2       0.002
#> 
#> $dim.2$categories
#>               categories avg.coord.in.cat sd.coord.in.cat sd.coord.in.dim
#> 1    region.Coastal zone            0.337           0.344           0.475
#> 2       farm_size.medium            0.295           0.374           0.475
#> 3   irrigation.sprinkler            0.301           0.348           0.475
#> 4  extension.cooperative            0.255           0.313           0.475
#> 5         extension.none            0.220           0.295           0.475
#> 6           soil_test.no            0.156           0.448           0.475
#> 7       extension.public            0.096           0.341           0.475
#> 8        farm_size.large            0.070           0.463           0.475
#> 9            adoption.no            0.020           0.471           0.475
#> 10    irrigation.rainfed            0.007           0.375           0.475
#> 11          adoption.yes           -0.017           0.478           0.475
#> 12       region.Highland           -0.030           0.433           0.475
#> 13         soil_test.yes           -0.067           0.471           0.475
#> 14       region.Interior           -0.282           0.432           0.475
#> 15       farm_size.small           -0.186           0.438           0.475
#> 16       irrigation.drip           -0.522           0.498           0.475
#> 17     extension.private           -0.658           0.349           0.475
#>       cor
#> 1   0.460
#> 2   0.407
#> 3   0.398
#> 4   0.290
#> 5   0.235
#> 6   0.214
#> 7   0.152
#> 8   0.065
#> 9   0.039
#> 10  0.016
#> 11 -0.039
#> 12 -0.051
#> 13 -0.214
#> 14 -0.400
#> 15 -0.422
#> 16 -0.498
#> 17 -0.711
```

The backend used should be reported because implementation details can
differ.

## 15. Plot the category map only after diagnostics

``` r

autoplot_form(m_adj)
```

![](v07-mca_files/figure-html/category-map-1.png)

The map is a visual summary, not an independent source of evidence.

## 16. How to interpret category positions

Useful statements concern contrasts supported by contributions and
coordinates. Less defensible statements include:

- “these two categories are close, therefore one causes the other”;
- “the farthest point is the most important”;
- “all points shown on the first two dimensions are well represented”;
- “the first two axes explain only 40%, therefore MCA failed.”

MCA inertia behaves differently from PCA variance, and the substantive
value of a map depends on the coherence of its category contrasts ([Le
Roux and Rouanet 2010](#ref-lerouxRouanet2010)).

## 17. Supplementary variables preserve contextual information without defining the axes

Suppose region is useful context but the scientific target is management
behavior. Fit management variables actively and project region
supplementarily.

``` r

m_sup <- mca_fit(
  farmer_adoption,
  active = c(
    "farm_size", "extension", "adoption",
    "soil_test", "irrigation"
  ),
  supplementary = "region",
  method = "adjusted",
  nd = 2
)
m_sup
#> Multiple correspondence analysis
#> Method: adjusted | Engine: ca::mjca 
#>   Dimension       Value  Percent
#> 1         1 0.018893492 57.51086
#> 2         2 0.004628028 14.08749
#> 3         3 0.001684978  5.12899
```

Region can now help describe the established active geometry without
determining the dimensions.

## 18. Active versus supplementary is a scientific choice

A variable should be supplementary when it is contextual, explanatory
for interpretation, or otherwise not intended to define respondent
distance.

Do not reclassify a variable as supplementary after seeing an
inconvenient active result unless the scientific rationale is stated
independently.

## 19. Row weights in MCA

When row weights are scientifically justified,
`mca_fit(method = "specific")` accepts strictly positive finite row
weights. Other variants reject explicit weights. Weighted MCA changes
the respondent masses and therefore the geometry.

``` r

m_weighted <- mca_fit(
  survey_data,
  active = vars,
  method = "specific",
  row_weights = survey_data$analysis_weight,
  nd = 3
)
```

A generic row-weighted MCA should not automatically be interpreted as
full complex-survey inference. Clustering, stratification, and
uncertainty require additional design-specific methods. Weighting a
geometry and performing design-based inference are different problems.

## 20. Permutation inference

``` r

pm <- mca_permute(
  farmer_adoption,
  active = vars,
  method = "indicator",
  B = 99,
  seed = 81,
  nd = 2
)
pm
#> MCA permutation test
#>   axis    p
#> 1    1 0.01
#> 2    2 0.01
```

The implemented permutation scheme disrupts the joint association
structure under its null while preserving relevant marginal information.
The result asks whether observed dimensional structure is stronger than
expected under that randomization.

For final inferential work, increase `B` to obtain adequate Monte Carlo
resolution.

## 21. What permutation does not validate

A significant first dimension does not prove that every plotted category
is stable or well represented. The permutation result concerns the
dimension structure globally.

Coordinate robustness requires bootstrap analysis.

## 22. Bootstrap stability

``` r

st <- mca_stability(
  farmer_adoption,
  active = vars,
  method = "indicator",
  B = 49,
  seed = 81,
  backend = "native"
)
st
#> MCA bootstrap stability
#> Backend: native | B: 49 
#> Successful: 49
head(st$summary)
#>              category dimension         mean        se      lower     upper  n
#> 1 region:Coastal zone         1  0.005771834 0.4139145 -0.6726319 0.7885709 49
#> 2 region:Coastal zone         2 -0.485776065 0.3447901 -0.9976046 0.2051660 49
#> 3     region:Highland         1 -0.143237021 0.2788047 -0.6004421 0.4329686 49
#> 4     region:Highland         2 -0.003903902 0.3291355 -0.5632399 0.5124694 49
#> 5     region:Interior         1  0.179791250 0.3518302 -0.5901687 0.7611446 49
#> 6     region:Interior         2  0.438074655 0.3223572 -0.3382657 0.8453644 49
```

A category with a large bootstrap spread deserves cautious
interpretation, especially when its observed frequency is small.

## 23. Two-dimensional bootstrap regions

``` r

head(st$regions)
#>                 point  n      center1      center2     axis1     axis2
#> 1 region:Coastal zone 49  0.005771834 -0.485776065 1.0345387 0.8176092
#> 2     region:Highland 49 -0.143237021 -0.003903902 0.8061827 0.6818027
#> 3     region:Interior 49  0.179791250  0.438074655 0.8618939 0.7882811
#> 4     farm_size:small 49  0.263013453  0.329808251 0.6703033 0.5453580
#> 5    farm_size:medium 49  0.136740651 -0.515768376 0.9050550 0.6917545
#> 6     farm_size:large 49 -1.100283532 -0.186035532 1.4269290 0.9064957
#>        angle
#> 1  160.72500
#> 2   93.94068
#> 3  174.27010
#> 4  150.18840
#> 5 -160.07538
#> 6  105.53885
```

The native backend reports parameters describing the bootstrap cloud in
two dimensions, including center, ellipse semi-axes, and angle when
estimable.

These regions summarize coordinate uncertainty. They are not
automatically formal pairwise category-comparison tests.

## 24. Optional stability backends

The package can integrate established bootstrap geometry where
available:

``` r

mca_stability(
  farmer_adoption,
  active = vars,
  method = "specific",
  B = 999,
  seed = 81,
  backend = "GDAtools"
)

mca_stability(
  farmer_adoption,
  active = vars,
  method = "Burt",
  B = 999,
  seed = 81,
  backend = "cabootcrs"
)
```

Report the backend and resampling count. GDAtools requires a compatible
specific MCA fit with two axes and returns raw coordinates, not native
regions. The cabootcrs adapter explicitly selects Burt or adjusted MCA;
its experimental indicator procedure is not exposed. Weighted and
complex-design resampling remain blocked. Native total bootstrap
preserves the fitted variant and the passive or supplementary category
map, where supported by the original fit.

For native bootstrap, `nd` defaults to the fitted retained dimensions.
`type = "total"` refits the geometry, whereas `type = "partial"` for
indicator MCA estimates category centroids on fixed reference axes. The
latter excludes uncertainty in the estimation of axes.
`alignment = "procrustes"` for total bootstrap aligns the retained map
using active reference masses; it does not preserve the eigenaxis
interpretation of each draw. Inspect `replicate_log`, `successful`, and
`adequate`; rare categories that disappear cause a recorded failed draw,
not a change in the model. Intervals are conditional on success and
ellipses are approximate first-plane dispersion regions. `min_success`
defaults to 0.80. Permutation uses the ordered eigenvalues under global
independence with Holm adjustment, not sequential axis tests. P-values
are withheld when any permutation fails.

## 25. A practical axis-interpretation sequence

For each retained dimension:

1.  report the MCA variant;
2.  report the corresponding inertia/eigen summary;
3.  list the strongest variable/category contributors;
4.  retain only categories with adequate representation quality for the
    displayed plane;
5.  inspect
    [`mca_dimdesc()`](https://wep69.github.io/agriFormFlow/reference/mca_dimdesc.md)
    rankings;
6.  connect positive and negative category configurations to
    questionnaire meaning;
7.  verify that the interpretation persists under bootstrap resampling;
8.  avoid a causal or predictive interpretation unless another
    design/model supports it.

## 26. Example of a defensible narrative

A results paragraph might take this structure:

> The first MCA dimension was primarily defined by categories related to
> extension access, soil testing, and adoption, whereas the opposing
> side was characterized by absence of technical assistance and lower
> management adoption. The categories used to interpret the axis had
> above-average contributions and adequate cos2 on the displayed plane.
> Dimension-description statistics identified the same variables among
> the strongest differentiators of respondent scores. Bootstrap
> resampling indicated that the principal category positions were
> reasonably stable, while rarer categories showed greater coordinate
> uncertainty.

The exact categories must be taken from the fitted output. This is a
reporting template, not a substitute for reading the results.

## 27. Sensitivity to variable selection

MCA geometry depends on the active variable set. Adding many redundant
questions from one thematic block can cause that block to dominate the
solution.

Compare a focused set with the broader set:

``` r

focused_vars <- c(
  "extension", "adoption", "soil_test", "irrigation"
)

m_focused <- mca_fit(
  farmer_adoption,
  active = focused_vars,
  method = "indicator",
  nd = 2
)

mca_diagnostics(m_focused, axes = 1:2)
#> $method
#> [1] "indicator"
#> 
#> $inertia
#>   dimension     value   percent
#> 1         1 0.3577065 20.440373
#> 2         2 0.3058320 17.476113
#> 3         3 0.2646828 15.124729
#> 4         4 0.2346763 13.410076
#> 5         5 0.2315599 13.231995
#> 6         6 0.1931876 11.039289
#> 7         7 0.1623549  9.277425
#> 
#> $category_contrib
#>                              Dim1         Dim2
#> extension:cooperative 0.016804905 0.0139933919
#> extension:none        0.281579784 0.0057521667
#> extension:private     0.003143601 0.3801433848
#> extension:public      0.064312645 0.1006769224
#> adoption:no           0.088311934 0.0001685245
#> adoption:yes          0.074725482 0.0001425976
#> soil_test:no          0.303678497 0.0011314166
#> soil_test:yes         0.130147927 0.0004848928
#> irrigation:drip       0.013206377 0.3465173405
#> irrigation:rainfed    0.016325544 0.0026903347
#> irrigation:sprinkler  0.007763303 0.1482990275
#> 
#> $category_cos2
#>                              Dim1         Dim2
#> extension:cooperative 0.031025672 0.0220883965
#> extension:none        0.506251355 0.0088420351
#> extension:private     0.005681617 0.5874189777
#> extension:public      0.144345429 0.1931935562
#> adoption:no           0.233278190 0.0003806044
#> adoption:yes          0.233278190 0.0003806044
#> soil_test:no          0.620730168 0.0019772764
#> soil_test:yes         0.620730168 0.0019772764
#> irrigation:drip       0.022789181 0.5112414204
#> irrigation:rainfed    0.051432693 0.0072465944
#> irrigation:sprinkler  0.015499447 0.2531418752
#> 
#> $passive
#> character(0)
#> 
#> $categories
#>    dimension   variable    category                 label   role   n proportion
#> 1          1  extension cooperative extension:cooperative active  54  0.2250000
#> 2          1  extension        none        extension:none active  49  0.2041667
#> 3          1  extension     private     extension:private active  50  0.2083333
#> 4          1  extension      public      extension:public active  87  0.3625000
#> 5          1   adoption          no           adoption:no active 110  0.4583333
#> 6          1   adoption         yes          adoption:yes active 130  0.5416667
#> 7          1  soil_test          no          soil_test:no active  72  0.3000000
#> 8          1  soil_test         yes         soil_test:yes active 168  0.7000000
#> 9          1 irrigation        drip       irrigation:drip active  41  0.1708333
#> 10         1 irrigation     rainfed    irrigation:rainfed active 131  0.5458333
#> 11         1 irrigation   sprinkler  irrigation:sprinkler active  68  0.2833333
#> 12         2  extension cooperative extension:cooperative active  54  0.2250000
#> 13         2  extension        none        extension:none active  49  0.2041667
#> 14         2  extension     private     extension:private active  50  0.2083333
#> 15         2  extension      public      extension:public active  87  0.3625000
#> 16         2   adoption          no           adoption:no active 110  0.4583333
#> 17         2   adoption         yes          adoption:yes active 130  0.5416667
#> 18         2  soil_test          no          soil_test:no active  72  0.3000000
#> 19         2  soil_test         yes         soil_test:yes active 168  0.7000000
#> 20         2 irrigation        drip       irrigation:drip active  41  0.1708333
#> 21         2 irrigation     rainfed    irrigation:rainfed active 131  0.5458333
#> 22         2 irrigation   sprinkler  irrigation:sprinkler active  68  0.2833333
#>          mass  coordinate contribution         cos2 cos2_selected
#> 1  0.05625000 -0.32690397 0.0168049045 0.0310256722    0.05311407
#> 2  0.05104167  1.40475874 0.2815797842 0.5062513552    0.51509339
#> 3  0.05208333 -0.14693585 0.0031436011 0.0056816166    0.59310059
#> 4  0.09062500 -0.50383416 0.0643126451 0.1443454289    0.33753899
#> 5  0.11458333  0.52506419 0.0883119338 0.2332781899    0.23365879
#> 6  0.13541667 -0.44428509 0.0747254825 0.2332781899    0.23365879
#> 7  0.07500000  1.20348261 0.3036784966 0.6207301684    0.62270744
#> 8  0.17500000 -0.51577826 0.1301479271 0.6207301684    0.62270744
#> 9  0.04270833 -0.33258218 0.0132063774 0.0227891813    0.53403060
#> 10 0.13645833  0.20686987 0.0163255441 0.0514326926    0.05867929
#> 11 0.07083333 -0.19800122 0.0077633034 0.0154994472    0.26864132
#> 12 0.05625000  0.27583012 0.0139933919 0.0220883965    0.05311407
#> 13 0.05104167  0.18564992 0.0057521667 0.0088420351    0.51509339
#> 14 0.05208333 -1.49405225 0.3801433848 0.5874189777    0.59310059
#> 15 0.09062500  0.58288437 0.1006769224 0.1931935562    0.33753899
#> 16 0.11458333  0.02120861 0.0001685245 0.0003806044    0.23365879
#> 17 0.13541667 -0.01794575 0.0001425976 0.0003806044    0.23365879
#> 18 0.07500000 -0.06792382 0.0011314166 0.0019772764    0.62270744
#> 19 0.17500000  0.02911021 0.0004848928 0.0019772764    0.62270744
#> 20 0.04270833 -1.57524325 0.3465173405 0.5112414204    0.53403060
#> 21 0.13645833  0.07765056 0.0026903347 0.0072465944    0.05867929
#> 22 0.07083333  0.80018750 0.1482990275 0.2531418752    0.26864132
#>    distance2_full mean_coordinate      v_test sparse above_average
#> 1       3.4444444    -0.195516594  -2.7230747  FALSE         FALSE
#> 2       3.8979592     0.840166138  10.9997306  FALSE          TRUE
#> 3       3.8000000    -0.087880231  -1.1652924  FALSE         FALSE
#> 4       1.7586207    -0.301336013  -5.8735473  FALSE         FALSE
#> 5       1.1818182     0.314033394   7.4668258  FALSE         FALSE
#> 6       0.8461538    -0.265720564  -7.4668258  FALSE         FALSE
#> 7       2.3333333     0.719785759  12.1800866  FALSE          TRUE
#> 8       0.4285714    -0.308479611 -12.1800866  FALSE          TRUE
#> 9       4.8536585    -0.198912649  -2.3337983  FALSE         FALSE
#> 10      0.8320611     0.123725912   3.5060538  FALSE         FALSE
#> 11      2.5294118    -0.118421703  -1.9246734  FALSE         FALSE
#> 12      3.4444444     0.152539788   2.2976350  FALSE         FALSE
#> 13      3.8979592     0.102668263   1.4537009  FALSE         FALSE
#> 14      3.8000000    -0.826241941 -11.8487609  FALSE          TRUE
#> 15      1.7586207     0.322347168   6.7950909  FALSE          TRUE
#> 16      1.1818182     0.011728802   0.3016031  FALSE         FALSE
#> 17      0.8461538    -0.009924371  -0.3016031  FALSE         FALSE
#> 18      2.3333333    -0.037563283  -0.6874366  FALSE         FALSE
#> 19      0.4285714     0.016098550   0.6874366  FALSE         FALSE
#> 20      4.8536585    -0.871142251 -11.0538093  FALSE          TRUE
#> 21      0.8320611     0.042942372   1.3160304  FALSE         FALSE
#> 22      2.5294118     0.442520318   7.7782330  FALSE          TRUE
#> 
#> $variables
#>   dimension   variable   role active_categories contribution         eta2
#> 1         1  extension active                 4 0.3658409350 0.5234547569
#> 2         1   adoption active                 2 0.1630374163 0.2332781899
#> 3         1  soil_test active                 2 0.4338264238 0.6207301684
#> 4         1 irrigation active                 3 0.0372952250 0.0533629812
#> 5         2  extension active                 4 0.5005658658 0.6123562096
#> 6         2   adoption active                 2 0.0003111221 0.0003806044
#> 7         2  soil_test active                 2 0.0016163094 0.0019772764
#> 8         2 irrigation active                 3 0.4975067027 0.6086138499
#>   category_count_reference above_average
#> 1                0.3636364          TRUE
#> 2                0.1818182         FALSE
#> 3                0.1818182          TRUE
#> 4                0.2727273         FALSE
#> 5                0.3636364          TRUE
#> 6                0.1818182         FALSE
#> 7                0.1818182         FALSE
#> 8                0.2727273          TRUE
#> 
#> $individuals
#>     dimension individual        mass  coordinate contribution         cos2
#> 1           1          1 0.004166667  0.27235446 8.640341e-04 0.0494122215
#> 2           1          2 0.004166667  1.39619427 2.270668e-02 0.9456969504
#> 3           1          3 0.004166667 -0.62071727 4.487966e-03 0.2126153554
#> 4           1          4 0.004166667  0.82176977 7.866150e-03 0.2811764443
#> 5           1          5 0.004166667  0.34239722 1.365596e-03 0.0600320712
#> 6           1          6 0.004166667  0.57834926 3.896209e-03 0.1359076520
#> 7           1          7 0.004166667 -0.69467414 5.621137e-03 0.3470021070
#> 8           1          8 0.004166667 -0.69467414 5.621137e-03 0.3470021070
#> 9           1          9 0.004166667  0.09793426 1.117201e-04 0.0041913077
#> 10          1         10 0.004166667  0.45205163 2.380334e-03 0.0788845909
#> 11          1         11 0.004166667 -0.37625432 1.649016e-03 0.0958675681
#> 12          1         12 0.004166667 -0.75092902 6.568401e-03 0.2859865956
#> 13          1         13 0.004166667  1.39619427 2.270668e-02 0.9456969504
#> 14          1         14 0.004166667  0.67754274 5.347309e-03 0.2896116640
#> 15          1         15 0.004166667  0.02893396 9.751639e-06 0.0005364393
#> 16          1         16 0.004166667 -0.14030227 2.292933e-04 0.0099169873
#> 17          1         17 0.004166667 -0.62071727 4.487966e-03 0.2126153554
#> 18          1         18 0.004166667  1.39619427 2.270668e-02 0.9456969504
#> 19          1         19 0.004166667  0.45205163 2.380334e-03 0.0788845909
#> 20          1         20 0.004166667 -0.69467414 5.621137e-03 0.3470021070
#> 21          1         21 0.004166667 -0.69467414 5.621137e-03 0.3470021070
#> 22          1         22 0.004166667  0.02893396 9.751639e-06 0.0005364393
#> 23          1         23 0.004166667 -0.12024964 1.684339e-04 0.0137678929
#> 24          1         24 0.004166667  0.74758549 6.510040e-03 0.2743927761
#> 25          1         25 0.004166667  0.19321362 4.348479e-04 0.0258789679
#> 26          1         26 0.004166667  0.42916567 2.145418e-03 0.0944143678
#> 27          1         27 0.004166667 -0.60174542 4.217815e-03 0.1458837860
#> 28          1         28 0.004166667  1.39619427 2.270668e-02 0.9456969504
#> 29          1         29 0.004166667  0.99100600 1.143970e-02 0.4966645003
#> 30          1         30 0.004166667 -0.69467414 5.621137e-03 0.3470021070
#> 31          1         31 0.004166667 -0.21552900 5.410947e-04 0.0244996008
#> 32          1         32 0.004166667 -0.04629277 2.496251e-05 0.0014561294
#> 33          1         33 0.004166667 -0.69467414 5.621137e-03 0.3470021070
#> 34          1         34 0.004166667  0.99100600 1.143970e-02 0.4966645003
#> 35          1         35 0.004166667 -0.60174542 4.217815e-03 0.1458837860
#> 36          1         36 0.004166667 -0.69467414 5.621137e-03 0.3470021070
#> 37          1         37 0.004166667 -0.28948587 9.761502e-04 0.0568301598
#> 38          1         38 0.004166667  0.02893396 9.751639e-06 0.0005364393
#> 39          1         39 0.004166667 -0.69467414 5.621137e-03 0.3470021070
#> 40          1         40 0.004166667 -0.45148104 2.374329e-03 0.1468756312
#> 41          1         41 0.004166667 -0.69467414 5.621137e-03 0.3470021070
#> 42          1         42 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 43          1         43 0.004166667  0.50830651 3.009631e-03 0.1285808428
#> 44          1         44 0.004166667 -0.14030227 2.292933e-04 0.0099169873
#> 45          1         45 0.004166667 -0.19655715 4.500281e-04 0.0150563256
#> 46          1         46 0.004166667 -0.19655715 4.500281e-04 0.0150563256
#> 47          1         47 0.004166667 -0.37625432 1.649016e-03 0.0958675681
#> 48          1         48 0.004166667  1.39619427 2.270668e-02 0.9456969504
#> 49          1         49 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 50          1         50 0.004166667 -0.75092902 6.568401e-03 0.2859865956
#> 51          1         51 0.004166667 -0.12024964 1.684339e-04 0.0137678929
#> 52          1         52 0.004166667 -0.12024964 1.684339e-04 0.0137678929
#> 53          1         53 0.004166667  0.02893396 9.751639e-06 0.0005364393
#> 54          1         54 0.004166667  0.99100600 1.143970e-02 0.4966645003
#> 55          1         55 0.004166667  0.74758549 6.510040e-03 0.2743927761
#> 56          1         56 0.004166667  0.67754274 5.347309e-03 0.2896116640
#> 57          1         57 0.004166667 -0.12024964 1.684339e-04 0.0137678929
#> 58          1         58 0.004166667  0.99100600 1.143970e-02 0.4966645003
#> 59          1         59 0.004166667  0.10311823 1.238605e-04 0.0055223253
#> 60          1         60 0.004166667 -0.54549055 3.466062e-03 0.1565252886
#> 61          1         61 0.004166667 -0.19655715 4.500281e-04 0.0150563256
#> 62          1         62 0.004166667  0.37291079 1.619839e-03 0.0549250688
#> 63          1         63 0.004166667 -0.60174542 4.217815e-03 0.1458837860
#> 64          1         64 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 65          1         65 0.004166667  0.34239722 1.365596e-03 0.0600320712
#> 66          1         66 0.004166667 -0.69467414 5.621137e-03 0.3470021070
#> 67          1         67 0.004166667  0.02893396 9.751639e-06 0.0005364393
#> 68          1         68 0.004166667 -0.62071727 4.487966e-03 0.2126153554
#> 69          1         69 0.004166667 -0.45148104 2.374329e-03 0.1468756312
#> 70          1         70 0.004166667 -0.12024964 1.684339e-04 0.0137678929
#> 71          1         71 0.004166667 -0.45148104 2.374329e-03 0.1468756312
#> 72          1         72 0.004166667  1.39619427 2.270668e-02 0.9456969504
#> 73          1         73 0.004166667  0.67235877 5.265796e-03 0.2320771104
#> 74          1         74 0.004166667  0.19321362 4.348479e-04 0.0258789679
#> 75          1         75 0.004166667 -0.12024964 1.684339e-04 0.0137678929
#> 76          1         76 0.004166667 -0.12024964 1.684339e-04 0.0137678929
#> 77          1         77 0.004166667  0.67235877 5.265796e-03 0.2320771104
#> 78          1         78 0.004166667  0.57834926 3.896209e-03 0.1359076520
#> 79          1         79 0.004166667 -0.04629277 2.496251e-05 0.0014561294
#> 80          1         80 0.004166667 -0.28948587 9.761502e-04 0.0568301598
#> 81          1         81 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 82          1         82 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 83          1         83 0.004166667 -0.34574074 1.392397e-03 0.0581498122
#> 84          1         84 0.004166667 -0.21552900 5.410947e-04 0.0244996008
#> 85          1         85 0.004166667  1.39619427 2.270668e-02 0.9456969504
#> 86          1         86 0.004166667 -0.27178387 8.604176e-04 0.0298194600
#> 87          1         87 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 88          1         88 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 89          1         89 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 90          1         90 0.004166667  0.76551489 6.826046e-03 0.1964656429
#> 91          1         91 0.004166667 -0.69467414 5.621137e-03 0.3470021070
#> 92          1         92 0.004166667  1.17070317 1.596451e-02 0.4469134053
#> 93          1         93 0.004166667  0.50312254 2.948556e-03 0.1067054827
#> 94          1         94 0.004166667 -0.04629277 2.496251e-05 0.0014561294
#> 95          1         95 0.004166667 -0.04629277 2.496251e-05 0.0014561294
#> 96          1         96 0.004166667 -0.12024964 1.684339e-04 0.0137678929
#> 97          1         97 0.004166667 -0.69467414 5.621137e-03 0.3470021070
#> 98          1         98 0.004166667 -0.60174542 4.217815e-03 0.1458837860
#> 99          1         99 0.004166667 -0.75092902 6.568401e-03 0.2859865956
#> 100         1        100 0.004166667 -0.21552900 5.410947e-04 0.0244996008
#> 101         1        101 0.004166667  0.99100600 1.143970e-02 0.4966645003
#> 102         1        102 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 103         1        103 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 104         1        104 0.004166667  0.76551489 6.826046e-03 0.1964656429
#> 105         1        105 0.004166667  0.27235446 8.640341e-04 0.0494122215
#> 106         1        106 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 107         1        107 0.004166667  0.34239722 1.365596e-03 0.0600320712
#> 108         1        108 0.004166667 -0.62071727 4.487966e-03 0.2126153554
#> 109         1        109 0.004166667 -0.21552900 5.410947e-04 0.0244996008
#> 110         1        110 0.004166667 -0.27178387 8.604176e-04 0.0298194600
#> 111         1        111 0.004166667 -0.37625432 1.649016e-03 0.0958675681
#> 112         1        112 0.004166667 -0.75092902 6.568401e-03 0.2859865956
#> 113         1        113 0.004166667  0.37291079 1.619839e-03 0.0549250688
#> 114         1        114 0.004166667  0.50312254 2.948556e-03 0.1067054827
#> 115         1        115 0.004166667 -0.27178387 8.604176e-04 0.0298194600
#> 116         1        116 0.004166667  0.50312254 2.948556e-03 0.1067054827
#> 117         1        117 0.004166667  0.11690611 1.591975e-04 0.0046199173
#> 118         1        118 0.004166667  0.27235446 8.640341e-04 0.0494122215
#> 119         1        119 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 120         1        120 0.004166667  0.67754274 5.347309e-03 0.2896116640
#> 121         1        121 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 122         1        122 0.004166667 -0.12024964 1.684339e-04 0.0137678929
#> 123         1        123 0.004166667 -0.62071727 4.487966e-03 0.2126153554
#> 124         1        124 0.004166667  0.59840190 4.171073e-03 0.2345853975
#> 125         1        125 0.004166667 -0.62071727 4.487966e-03 0.2126153554
#> 126         1        126 0.004166667  0.82176977 7.866150e-03 0.2811764443
#> 127         1        127 0.004166667  0.44686766 2.326054e-03 0.0676158143
#> 128         1        128 0.004166667 -0.12024964 1.684339e-04 0.0137678929
#> 129         1        129 0.004166667 -0.45148104 2.374329e-03 0.1468756312
#> 130         1        130 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 131         1        131 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 132         1        132 0.004166667  0.82176977 7.866150e-03 0.2811764443
#> 133         1        133 0.004166667 -0.12024964 1.684339e-04 0.0137678929
#> 134         1        134 0.004166667  0.04167939 2.023506e-05 0.0006054132
#> 135         1        135 0.004166667  1.39619427 2.270668e-02 0.9456969504
#> 136         1        136 0.004166667 -0.69467414 5.621137e-03 0.3470021070
#> 137         1        137 0.004166667 -0.12024964 1.684339e-04 0.0137678929
#> 138         1        138 0.004166667 -0.67697215 5.338306e-03 0.1914967151
#> 139         1        139 0.004166667 -0.60174542 4.217815e-03 0.1458837860
#> 140         1        140 0.004166667 -0.28948587 9.761502e-04 0.0568301598
#> 141         1        141 0.004166667  0.82176977 7.866150e-03 0.2811764443
#> 142         1        142 0.004166667 -0.34574074 1.392397e-03 0.0581498122
#> 143         1        143 0.004166667  0.02397739 6.696777e-06 0.0003079552
#> 144         1        144 0.004166667 -0.45148104 2.374329e-03 0.1468756312
#> 145         1        145 0.004166667 -0.37625432 1.649016e-03 0.0958675681
#> 146         1        146 0.004166667  0.74758549 6.510040e-03 0.2743927761
#> 147         1        147 0.004166667 -0.45148104 2.374329e-03 0.1468756312
#> 148         1        148 0.004166667  0.02893396 9.751639e-06 0.0005364393
#> 149         1        149 0.004166667 -0.37625432 1.649016e-03 0.0958675681
#> 150         1        150 0.004166667 -0.37625432 1.649016e-03 0.0958675681
#> 151         1        151 0.004166667 -0.28948587 9.761502e-04 0.0568301598
#> 152         1        152 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 153         1        153 0.004166667  0.52209439 3.175119e-03 0.0896003953
#> 154         1        154 0.004166667 -0.54549055 3.466062e-03 0.1565252886
#> 155         1        155 0.004166667 -0.60174542 4.217815e-03 0.1458837860
#> 156         1        156 0.004166667 -0.54549055 3.466062e-03 0.1565252886
#> 157         1        157 0.004166667  0.02397739 6.696777e-06 0.0003079552
#> 158         1        158 0.004166667 -0.75092902 6.568401e-03 0.2859865956
#> 159         1        159 0.004166667  1.39619427 2.270668e-02 0.9456969504
#> 160         1        160 0.004166667 -0.45148104 2.374329e-03 0.1468756312
#> 161         1        161 0.004166667 -0.60174542 4.217815e-03 0.1458837860
#> 162         1        162 0.004166667  0.04686336 2.558166e-05 0.0008761616
#> 163         1        163 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 164         1        164 0.004166667 -0.45148104 2.374329e-03 0.1468756312
#> 165         1        165 0.004166667 -0.19655715 4.500281e-04 0.0150563256
#> 166         1        166 0.004166667  0.04167939 2.023506e-05 0.0006054132
#> 167         1        167 0.004166667  0.50830651 3.009631e-03 0.1285808428
#> 168         1        168 0.004166667 -0.28948587 9.761502e-04 0.0568301598
#> 169         1        169 0.004166667 -0.45148104 2.374329e-03 0.1468756312
#> 170         1        170 0.004166667  0.59840190 4.171073e-03 0.2345853975
#> 171         1        171 0.004166667 -0.60174542 4.217815e-03 0.1458837860
#> 172         1        172 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 173         1        173 0.004166667  0.67754274 5.347309e-03 0.2896116640
#> 174         1        174 0.004166667 -0.21552900 5.410947e-04 0.0244996008
#> 175         1        175 0.004166667 -0.45148104 2.374329e-03 0.1468756312
#> 176         1        176 0.004166667  0.10311823 1.238605e-04 0.0055223253
#> 177         1        177 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 178         1        178 0.004166667 -0.21552900 5.410947e-04 0.0244996008
#> 179         1        179 0.004166667 -0.62071727 4.487966e-03 0.2126153554
#> 180         1        180 0.004166667  1.22695804 1.753563e-02 0.6056515519
#> 181         1        181 0.004166667 -0.12024964 1.684339e-04 0.0137678929
#> 182         1        182 0.004166667 -0.45148104 2.374329e-03 0.1468756312
#> 183         1        183 0.004166667 -0.60174542 4.217815e-03 0.1458837860
#> 184         1        184 0.004166667  0.50830651 3.009631e-03 0.1285808428
#> 185         1        185 0.004166667 -0.45148104 2.374329e-03 0.1468756312
#> 186         1        186 0.004166667 -0.67697215 5.338306e-03 0.1914967151
#> 187         1        187 0.004166667  0.59840190 4.171073e-03 0.2345853975
#> 188         1        188 0.004166667  0.04167939 2.023506e-05 0.0006054132
#> 189         1        189 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 190         1        190 0.004166667  0.10311823 1.238605e-04 0.0055223253
#> 191         1        191 0.004166667 -0.12024964 1.684339e-04 0.0137678929
#> 192         1        192 0.004166667  0.26717049 8.314552e-04 0.0382940676
#> 193         1        193 0.004166667 -0.45148104 2.374329e-03 0.1468756312
#> 194         1        194 0.004166667 -0.04629277 2.496251e-05 0.0014561294
#> 195         1        195 0.004166667 -0.28948587 9.761502e-04 0.0568301598
#> 196         1        196 0.004166667  0.34239722 1.365596e-03 0.0600320712
#> 197         1        197 0.004166667  0.99100600 1.143970e-02 0.4966645003
#> 198         1        198 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 199         1        199 0.004166667  0.99100600 1.143970e-02 0.4966645003
#> 200         1        200 0.004166667 -0.14030227 2.292933e-04 0.0099169873
#> 201         1        201 0.004166667  0.27235446 8.640341e-04 0.0494122215
#> 202         1        202 0.004166667  0.59840190 4.171073e-03 0.2345853975
#> 203         1        203 0.004166667  0.74758549 6.510040e-03 0.2743927761
#> 204         1        204 0.004166667  1.39619427 2.270668e-02 0.9456969504
#> 205         1        205 0.004166667 -0.28948587 9.761502e-04 0.0568301598
#> 206         1        206 0.004166667 -0.12024964 1.684339e-04 0.0137678929
#> 207         1        207 0.004166667 -0.04629277 2.496251e-05 0.0014561294
#> 208         1        208 0.004166667 -0.45148104 2.374329e-03 0.1468756312
#> 209         1        209 0.004166667  0.42916567 2.145418e-03 0.0944143678
#> 210         1        210 0.004166667 -0.69467414 5.621137e-03 0.3470021070
#> 211         1        211 0.004166667 -0.12024964 1.684339e-04 0.0137678929
#> 212         1        212 0.004166667  0.50312254 2.948556e-03 0.1067054827
#> 213         1        213 0.004166667  0.74758549 6.510040e-03 0.2743927761
#> 214         1        214 0.004166667  0.27235446 8.640341e-04 0.0494122215
#> 215         1        215 0.004166667  0.34239722 1.365596e-03 0.0600320712
#> 216         1        216 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 217         1        217 0.004166667  0.59840190 4.171073e-03 0.2345853975
#> 218         1        218 0.004166667  0.67754274 5.347309e-03 0.2896116640
#> 219         1        219 0.004166667 -0.37625432 1.649016e-03 0.0958675681
#> 220         1        220 0.004166667 -0.45148104 2.374329e-03 0.1468756312
#> 221         1        221 0.004166667  0.27235446 8.640341e-04 0.0494122215
#> 222         1        222 0.004166667  1.22695804 1.753563e-02 0.6056515519
#> 223         1        223 0.004166667  1.22695804 1.753563e-02 0.6056515519
#> 224         1        224 0.004166667  1.39619427 2.270668e-02 0.9456969504
#> 225         1        225 0.004166667 -0.45148104 2.374329e-03 0.1468756312
#> 226         1        226 0.004166667  0.02397739 6.696777e-06 0.0003079552
#> 227         1        227 0.004166667 -0.69467414 5.621137e-03 0.3470021070
#> 228         1        228 0.004166667 -0.21552900 5.410947e-04 0.0244996008
#> 229         1        229 0.004166667 -0.60174542 4.217815e-03 0.1458837860
#> 230         1        230 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 231         1        231 0.004166667  1.39619427 2.270668e-02 0.9456969504
#> 232         1        232 0.004166667  0.67235877 5.265796e-03 0.2320771104
#> 233         1        233 0.004166667 -0.34574074 1.392397e-03 0.0581498122
#> 234         1        234 0.004166667  0.02893396 9.751639e-06 0.0005364393
#> 235         1        235 0.004166667  0.02893396 9.751639e-06 0.0005364393
#> 236         1        236 0.004166667 -0.52543791 3.215916e-03 0.2856982425
#> 237         1        237 0.004166667  0.59840190 4.171073e-03 0.2345853975
#> 238         1        238 0.004166667 -0.37625432 1.649016e-03 0.0958675681
#> 239         1        239 0.004166667  0.59840190 4.171073e-03 0.2345853975
#> 240         1        240 0.004166667 -0.69467414 5.621137e-03 0.3470021070
#> 241         2          1 0.004166667  0.12407533 2.097378e-04 0.0102550135
#> 242         2          2 0.004166667  0.09791009 1.306053e-04 0.0046506667
#> 243         2          3 0.004166667  0.49147433 3.290846e-03 0.1332934016
#> 244         2          4 0.004166667  0.40684179 2.255054e-03 0.0689175329
#> 245         2          5 0.004166667 -0.67912062 6.283472e-03 0.2361656334
#> 246         2          6 0.004166667 -0.33478848 1.527028e-03 0.0455412088
#> 247         2          7 0.004166667  0.63028207 5.412224e-03 0.2856536307
#> 248         2          8 0.004166667  0.63028207 5.412224e-03 0.2856536307
#> 249         2          9 0.004166667  0.44760888 2.729627e-03 0.0875543297
#> 250         2         10 0.004166667 -0.60543589 4.993927e-03 0.1414986891
#> 251         2         11 0.004166667 -0.63525516 5.497969e-03 0.2732782933
#> 252         2         12 0.004166667 -0.44356128 2.680483e-03 0.0997826778
#> 253         2         13 0.004166667  0.09791009 1.306053e-04 0.0046506667
#> 254         2         14 0.004166667  0.14177555 2.738473e-04 0.0126807609
#> 255         2         15 0.004166667 -0.61755494 5.195855e-03 0.2443746074
#> 256         2         16 0.004166667 -0.29092303 1.153087e-03 0.0426389557
#> 257         2         17 0.004166667  0.49147433 3.290846e-03 0.1332934016
#> 258         2         18 0.004166667  0.09791009 1.306053e-04 0.0046506667
#> 259         2         19 0.004166667 -0.60543589 4.993927e-03 0.1414986891
#> 260         2         20 0.004166667  0.63028207 5.412224e-03 0.2856536307
#> 261         2         21 0.004166667  0.63028207 5.412224e-03 0.2856536307
#> 262         2         22 0.004166667 -0.61755494 5.195855e-03 0.2443746074
#> 263         2         23 0.004166667  0.32135037 1.406901e-03 0.0983235507
#> 264         2         24 0.004166667 -0.66142040 5.960203e-03 0.2147860683
#> 265         2         25 0.004166667  0.25978470 9.194603e-04 0.0467841360
#> 266         2         26 0.004166667  0.60411684 4.972190e-03 0.1870811470
#> 267         2         27 0.004166667 -1.38246660 2.603845e-02 0.7700000028
#> 268         2         28 0.004166667  0.09791009 1.306053e-04 0.0046506667
#> 269         2         29 0.004166667  0.08020987 8.765194e-05 0.0032536155
#> 270         2         30 0.004166667  0.63028207 5.412224e-03 0.2856536307
#> 271         2         31 0.004166667  0.50917455 3.532151e-03 0.1367354024
#> 272         2         32 0.004166667  0.18254264 4.539777e-04 0.0226413516
#> 273         2         33 0.004166667  0.63028207 5.412224e-03 0.2856536307
#> 274         2         34 0.004166667  0.08020987 8.765194e-05 0.0032536155
#> 275         2         35 0.004166667 -1.38246660 2.603845e-02 0.7700000028
#> 276         2         36 0.004166667  0.63028207 5.412224e-03 0.2856536307
#> 277         2         37 0.004166667  0.64798229 5.720475e-03 0.2847412687
#> 278         2         38 0.004166667 -0.61755494 5.195855e-03 0.2443746074
#> 279         2         39 0.004166667  0.63028207 5.412224e-03 0.2856536307
#> 280         2         40 0.004166667  0.16484242 3.702063e-04 0.0195798191
#> 281         2         41 0.004166667  0.63028207 5.412224e-03 0.2856536307
#> 282         2         42 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 283         2         43 0.004166667  0.46840746 2.989190e-03 0.1091874017
#> 284         2         44 0.004166667 -0.29092303 1.153087e-03 0.0426389557
#> 285         2         45 0.004166667 -1.36476638 2.537596e-02 0.7258684825
#> 286         2         46 0.004166667 -1.36476638 2.537596e-02 0.7258684825
#> 287         2         47 0.004166667 -0.63525516 5.497969e-03 0.2732782933
#> 288         2         48 0.004166667  0.09791009 1.306053e-04 0.0046506667
#> 289         2         49 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 290         2         50 0.004166667 -0.44356128 2.680483e-03 0.0997826778
#> 291         2         51 0.004166667  0.32135037 1.406901e-03 0.0983235507
#> 292         2         52 0.004166667  0.32135037 1.406901e-03 0.0983235507
#> 293         2         53 0.004166667 -0.61755494 5.195855e-03 0.2443746074
#> 294         2         54 0.004166667  0.08020987 8.765194e-05 0.0032536155
#> 295         2         55 0.004166667 -0.66142040 5.960203e-03 0.2147860683
#> 296         2         56 0.004166667  0.14177555 2.738473e-04 0.0126807609
#> 297         2         57 0.004166667  0.32135037 1.406901e-03 0.0983235507
#> 298         2         58 0.004166667  0.08020987 8.765194e-05 0.0032536155
#> 299         2         59 0.004166667  0.45070724 2.767546e-03 0.1054970022
#> 300         2         60 0.004166667 -0.30862325 1.297667e-03 0.0501034161
#> 301         2         61 0.004166667 -1.36476638 2.537596e-02 0.7258684825
#> 302         2         62 0.004166667 -0.46972651 3.006049e-03 0.0871466810
#> 303         2         63 0.004166667 -1.38246660 2.603845e-02 0.7700000028
#> 304         2         64 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 305         2         65 0.004166667 -0.67912062 6.283472e-03 0.2361656334
#> 306         2         66 0.004166667  0.63028207 5.412224e-03 0.2856536307
#> 307         2         67 0.004166667 -0.61755494 5.195855e-03 0.2443746074
#> 308         2         68 0.004166667  0.49147433 3.290846e-03 0.1332934016
#> 309         2         69 0.004166667  0.16484242 3.702063e-04 0.0195798191
#> 310         2         70 0.004166667  0.32135037 1.406901e-03 0.0983235507
#> 311         2         71 0.004166667  0.16484242 3.702063e-04 0.0195798191
#> 312         2         72 0.004166667  0.09791009 1.306053e-04 0.0046506667
#> 313         2         73 0.004166667  0.13867719 2.620088e-04 0.0098727973
#> 314         2         74 0.004166667  0.25978470 9.194603e-04 0.0467841360
#> 315         2         75 0.004166667  0.32135037 1.406901e-03 0.0983235507
#> 316         2         76 0.004166667  0.32135037 1.406901e-03 0.0983235507
#> 317         2         77 0.004166667  0.13867719 2.620088e-04 0.0098727973
#> 318         2         78 0.004166667 -0.33478848 1.527028e-03 0.0455412088
#> 319         2         79 0.004166667  0.18254264 4.539777e-04 0.0226413516
#> 320         2         80 0.004166667  0.64798229 5.720475e-03 0.2847412687
#> 321         2         81 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 322         2         82 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 323         2         83 0.004166667 -0.42586106 2.470823e-03 0.0882232494
#> 324         2         84 0.004166667  0.50917455 3.532151e-03 0.1367354024
#> 325         2         85 0.004166667  0.09791009 1.306053e-04 0.0046506667
#> 326         2         86 0.004166667 -0.56466879 4.344036e-03 0.1287182051
#> 327         2         87 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 328         2         88 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 329         2         89 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 330         2         90 0.004166667 -0.66700156 6.061213e-03 0.1491533543
#> 331         2         91 0.004166667  0.63028207 5.412224e-03 0.2856536307
#> 332         2         92 0.004166667 -0.64930134 5.743789e-03 0.1374745772
#> 333         2         93 0.004166667  0.46530910 2.949775e-03 0.0912687887
#> 334         2         94 0.004166667  0.18254264 4.539777e-04 0.0226413516
#> 335         2         95 0.004166667  0.18254264 4.539777e-04 0.0226413516
#> 336         2         96 0.004166667  0.32135037 1.406901e-03 0.0983235507
#> 337         2         97 0.004166667  0.63028207 5.412224e-03 0.2856536307
#> 338         2         98 0.004166667 -1.38246660 2.603845e-02 0.7700000028
#> 339         2         99 0.004166667 -0.44356128 2.680483e-03 0.0997826778
#> 340         2        100 0.004166667  0.50917455 3.532151e-03 0.1367354024
#> 341         2        101 0.004166667  0.08020987 8.765194e-05 0.0032536155
#> 342         2        102 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 343         2        103 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 344         2        104 0.004166667 -0.66700156 6.061213e-03 0.1491533543
#> 345         2        105 0.004166667  0.12407533 2.097378e-04 0.0102550135
#> 346         2        106 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 347         2        107 0.004166667 -0.67912062 6.283472e-03 0.2361656334
#> 348         2        108 0.004166667  0.49147433 3.290846e-03 0.1332934016
#> 349         2        109 0.004166667  0.50917455 3.532151e-03 0.1367354024
#> 350         2        110 0.004166667 -0.56466879 4.344036e-03 0.1287182051
#> 351         2        111 0.004166667 -0.63525516 5.497969e-03 0.2732782933
#> 352         2        112 0.004166667 -0.44356128 2.680483e-03 0.0997826778
#> 353         2        113 0.004166667 -0.46972651 3.006049e-03 0.0871466810
#> 354         2        114 0.004166667  0.46530910 2.949775e-03 0.0912687887
#> 355         2        115 0.004166667 -0.56466879 4.344036e-03 0.1287182051
#> 356         2        116 0.004166667  0.46530910 2.949775e-03 0.0912687887
#> 357         2        117 0.004166667 -1.42633205 2.771706e-02 0.6877032231
#> 358         2        118 0.004166667  0.12407533 2.097378e-04 0.0102550135
#> 359         2        119 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 360         2        120 0.004166667  0.14177555 2.738473e-04 0.0126807609
#> 361         2        121 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 362         2        122 0.004166667  0.32135037 1.406901e-03 0.0983235507
#> 363         2        123 0.004166667  0.49147433 3.290846e-03 0.1332934016
#> 364         2        124 0.004166667  0.27748492 1.049022e-03 0.0504421782
#> 365         2        125 0.004166667  0.49147433 3.290846e-03 0.1332934016
#> 366         2        126 0.004166667  0.40684179 2.255054e-03 0.0689175329
#> 367         2        127 0.004166667 -0.60853424 5.045171e-03 0.1253892995
#> 368         2        128 0.004166667  0.32135037 1.406901e-03 0.0983235507
#> 369         2        129 0.004166667  0.16484242 3.702063e-04 0.0195798191
#> 370         2        130 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 371         2        131 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 372         2        132 0.004166667  0.40684179 2.255054e-03 0.0689175329
#> 373         2        133 0.004166667  0.32135037 1.406901e-03 0.0983235507
#> 374         2        134 0.004166667 -0.62623446 5.342934e-03 0.1366731513
#> 375         2        135 0.004166667  0.09791009 1.306053e-04 0.0046506667
#> 376         2        136 0.004166667  0.63028207 5.412224e-03 0.2856536307
#> 377         2        137 0.004166667  0.32135037 1.406901e-03 0.0983235507
#> 378         2        138 0.004166667 -0.58236901 4.620643e-03 0.1417151369
#> 379         2        139 0.004166667 -1.38246660 2.603845e-02 0.7700000028
#> 380         2        140 0.004166667  0.64798229 5.720475e-03 0.2847412687
#> 381         2        141 0.004166667  0.40684179 2.255054e-03 0.0689175329
#> 382         2        142 0.004166667 -0.42586106 2.470823e-03 0.0882232494
#> 383         2        143 0.004166667  0.58641662 4.685095e-03 0.1842027688
#> 384         2        144 0.004166667  0.16484242 3.702063e-04 0.0195798191
#> 385         2        145 0.004166667 -0.63525516 5.497969e-03 0.2732782933
#> 386         2        146 0.004166667 -0.66142040 5.960203e-03 0.2147860683
#> 387         2        147 0.004166667  0.16484242 3.702063e-04 0.0195798191
#> 388         2        148 0.004166667 -0.61755494 5.195855e-03 0.2443746074
#> 389         2        149 0.004166667 -0.63525516 5.497969e-03 0.2732782933
#> 390         2        150 0.004166667 -0.63525516 5.497969e-03 0.2732782933
#> 391         2        151 0.004166667  0.64798229 5.720475e-03 0.2847412687
#> 392         2        152 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 393         2        153 0.004166667 -1.40863183 2.703341e-02 0.6522391655
#> 394         2        154 0.004166667 -0.30862325 1.297667e-03 0.0501034161
#> 395         2        155 0.004166667 -1.38246660 2.603845e-02 0.7700000028
#> 396         2        156 0.004166667 -0.30862325 1.297667e-03 0.0501034161
#> 397         2        157 0.004166667  0.58641662 4.685095e-03 0.1842027688
#> 398         2        158 0.004166667 -0.44356128 2.680483e-03 0.0997826778
#> 399         2        159 0.004166667  0.09791009 1.306053e-04 0.0046506667
#> 400         2        160 0.004166667  0.16484242 3.702063e-04 0.0195798191
#> 401         2        161 0.004166667 -1.38246660 2.603845e-02 0.7700000028
#> 402         2        162 0.004166667 -0.62313611 5.290195e-03 0.1549113601
#> 403         2        163 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 404         2        164 0.004166667  0.16484242 3.702063e-04 0.0195798191
#> 405         2        165 0.004166667 -1.36476638 2.537596e-02 0.7258684825
#> 406         2        166 0.004166667 -0.62623446 5.342934e-03 0.1366731513
#> 407         2        167 0.004166667  0.46840746 2.989190e-03 0.1091874017
#> 408         2        168 0.004166667  0.64798229 5.720475e-03 0.2847412687
#> 409         2        169 0.004166667  0.16484242 3.702063e-04 0.0195798191
#> 410         2        170 0.004166667  0.27748492 1.049022e-03 0.0504421782
#> 411         2        171 0.004166667 -1.38246660 2.603845e-02 0.7700000028
#> 412         2        172 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 413         2        173 0.004166667  0.14177555 2.738473e-04 0.0126807609
#> 414         2        174 0.004166667  0.50917455 3.532151e-03 0.1367354024
#> 415         2        175 0.004166667  0.16484242 3.702063e-04 0.0195798191
#> 416         2        176 0.004166667  0.45070724 2.767546e-03 0.1054970022
#> 417         2        177 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 418         2        178 0.004166667  0.50917455 3.532151e-03 0.1367354024
#> 419         2        179 0.004166667  0.49147433 3.290846e-03 0.1332934016
#> 420         2        180 0.004166667  0.42454201 2.455541e-03 0.0725111426
#> 421         2        181 0.004166667  0.32135037 1.406901e-03 0.0983235507
#> 422         2        182 0.004166667  0.16484242 3.702063e-04 0.0195798191
#> 423         2        183 0.004166667 -1.38246660 2.603845e-02 0.7700000028
#> 424         2        184 0.004166667  0.46840746 2.989190e-03 0.1091874017
#> 425         2        185 0.004166667  0.16484242 3.702063e-04 0.0195798191
#> 426         2        186 0.004166667 -0.58236901 4.620643e-03 0.1417151369
#> 427         2        187 0.004166667  0.27748492 1.049022e-03 0.0504421782
#> 428         2        188 0.004166667 -0.62623446 5.342934e-03 0.1366731513
#> 429         2        189 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 430         2        190 0.004166667  0.45070724 2.767546e-03 0.1054970022
#> 431         2        191 0.004166667  0.32135037 1.406901e-03 0.0983235507
#> 432         2        192 0.004166667  0.12097697 1.993936e-04 0.0078516316
#> 433         2        193 0.004166667  0.16484242 3.702063e-04 0.0195798191
#> 434         2        194 0.004166667  0.18254264 4.539777e-04 0.0226413516
#> 435         2        195 0.004166667  0.64798229 5.720475e-03 0.2847412687
#> 436         2        196 0.004166667 -0.67912062 6.283472e-03 0.2361656334
#> 437         2        197 0.004166667  0.08020987 8.765194e-05 0.0032536155
#> 438         2        198 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 439         2        199 0.004166667  0.08020987 8.765194e-05 0.0032536155
#> 440         2        200 0.004166667 -0.29092303 1.153087e-03 0.0426389557
#> 441         2        201 0.004166667  0.12407533 2.097378e-04 0.0102550135
#> 442         2        202 0.004166667  0.27748492 1.049022e-03 0.0504421782
#> 443         2        203 0.004166667 -0.66142040 5.960203e-03 0.2147860683
#> 444         2        204 0.004166667  0.09791009 1.306053e-04 0.0046506667
#> 445         2        205 0.004166667  0.64798229 5.720475e-03 0.2847412687
#> 446         2        206 0.004166667  0.32135037 1.406901e-03 0.0983235507
#> 447         2        207 0.004166667  0.18254264 4.539777e-04 0.0226413516
#> 448         2        208 0.004166667  0.16484242 3.702063e-04 0.0195798191
#> 449         2        209 0.004166667  0.60411684 4.972190e-03 0.1870811470
#> 450         2        210 0.004166667  0.63028207 5.412224e-03 0.2856536307
#> 451         2        211 0.004166667  0.32135037 1.406901e-03 0.0983235507
#> 452         2        212 0.004166667  0.46530910 2.949775e-03 0.0912687887
#> 453         2        213 0.004166667 -0.66142040 5.960203e-03 0.2147860683
#> 454         2        214 0.004166667  0.12407533 2.097378e-04 0.0102550135
#> 455         2        215 0.004166667 -0.67912062 6.283472e-03 0.2361656334
#> 456         2        216 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 457         2        217 0.004166667  0.27748492 1.049022e-03 0.0504421782
#> 458         2        218 0.004166667  0.14177555 2.738473e-04 0.0126807609
#> 459         2        219 0.004166667 -0.63525516 5.497969e-03 0.2732782933
#> 460         2        220 0.004166667  0.16484242 3.702063e-04 0.0195798191
#> 461         2        221 0.004166667  0.12407533 2.097378e-04 0.0102550135
#> 462         2        222 0.004166667  0.42454201 2.455541e-03 0.0725111426
#> 463         2        223 0.004166667  0.42454201 2.455541e-03 0.0725111426
#> 464         2        224 0.004166667  0.09791009 1.306053e-04 0.0046506667
#> 465         2        225 0.004166667  0.16484242 3.702063e-04 0.0195798191
#> 466         2        226 0.004166667  0.58641662 4.685095e-03 0.1842027688
#> 467         2        227 0.004166667  0.63028207 5.412224e-03 0.2856536307
#> 468         2        228 0.004166667  0.50917455 3.532151e-03 0.1367354024
#> 469         2        229 0.004166667 -1.38246660 2.603845e-02 0.7700000028
#> 470         2        230 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 471         2        231 0.004166667  0.09791009 1.306053e-04 0.0046506667
#> 472         2        232 0.004166667  0.13867719 2.620088e-04 0.0098727973
#> 473         2        233 0.004166667 -0.42586106 2.470823e-03 0.0882232494
#> 474         2        234 0.004166667 -0.61755494 5.195855e-03 0.2443746074
#> 475         2        235 0.004166667 -0.61755494 5.195855e-03 0.2443746074
#> 476         2        236 0.004166667  0.30365016 1.256183e-03 0.0954139276
#> 477         2        237 0.004166667  0.27748492 1.049022e-03 0.0504421782
#> 478         2        238 0.004166667 -0.63525516 5.497969e-03 0.2732782933
#> 479         2        239 0.004166667  0.27748492 1.049022e-03 0.0504421782
#> 480         2        240 0.004166667  0.63028207 5.412224e-03 0.2856536307
#>     cos2_selected above_average distance2_full distance_selected atypical
#> 1      0.05966723         FALSE      1.5011864         0.2992852    FALSE
#> 2      0.95034762          TRUE      2.0612929         1.3996231    FALSE
#> 3      0.34590876          TRUE      1.8121454         0.7917304    FALSE
#> 4      0.35009398          TRUE      2.4017145         0.9169655    FALSE
#> 5      0.29619770         FALSE      1.9528871         0.7605529    FALSE
#> 6      0.18144886         FALSE      2.4611408         0.6682598    FALSE
#> 7      0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 8      0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 9      0.09174564         FALSE      2.2883358         0.4581974    FALSE
#> 10     0.22038328         FALSE      2.5905018         0.7555814    FALSE
#> 11     0.36914586         FALSE      1.4766966         0.7383200    FALSE
#> 12     0.38576927          TRUE      1.9717511         0.8721473    FALSE
#> 13     0.95034762          TRUE      2.0612929         1.3996231    FALSE
#> 14     0.30229242          TRUE      1.5851025         0.6922171    FALSE
#> 15     0.24491105         FALSE      1.5606127         0.6182324    FALSE
#> 16     0.05255594         FALSE      1.9849503         0.3229875    FALSE
#> 17     0.34590876          TRUE      1.8121454         0.7917304    FALSE
#> 18     0.95034762          TRUE      2.0612929         1.3996231    FALSE
#> 19     0.22038328         FALSE      2.5905018         0.7555814    FALSE
#> 20     0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 21     0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 22     0.24491105         FALSE      1.5606127         0.6182324    FALSE
#> 23     0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 24     0.48917884          TRUE      2.0368031         0.9981788    FALSE
#> 25     0.07266310         FALSE      1.4425422         0.3237585    FALSE
#> 26     0.28149551         FALSE      1.9507960         0.7410400    FALSE
#> 27     0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 28     0.95034762          TRUE      2.0612929         1.3996231    FALSE
#> 29     0.49991812          TRUE      1.9773769         0.9942467    FALSE
#> 30     0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 31     0.16123500         FALSE      1.8960615         0.5529118    FALSE
#> 32     0.02409748         FALSE      1.4717238         0.1883211    FALSE
#> 33     0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 34     0.49991812          TRUE      1.9773769         0.9942467    FALSE
#> 35     0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 36     0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 37     0.34157143         FALSE      1.4746055         0.7097064    FALSE
#> 38     0.24491105         FALSE      1.5606127         0.6182324    FALSE
#> 39     0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 40     0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 41     0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 42     0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 43     0.23776824         FALSE      2.0094401         0.6912171    FALSE
#> 44     0.05255594         FALSE      1.9849503         0.3229875    FALSE
#> 45     0.74092481         FALSE      2.5660120         1.3788481    FALSE
#> 46     0.74092481         FALSE      2.5660120         1.3788481    FALSE
#> 47     0.36914586         FALSE      1.4766966         0.7383200    FALSE
#> 48     0.95034762          TRUE      2.0612929         1.3996231    FALSE
#> 49     0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 50     0.38576927          TRUE      1.9717511         0.8721473    FALSE
#> 51     0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 52     0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 53     0.24491105         FALSE      1.5606127         0.6182324    FALSE
#> 54     0.49991812          TRUE      1.9773769         0.9942467    FALSE
#> 55     0.48917884          TRUE      2.0368031         0.9981788    FALSE
#> 56     0.30229242          TRUE      1.5851025         0.6922171    FALSE
#> 57     0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 58     0.49991812          TRUE      1.9773769         0.9942467    FALSE
#> 59     0.11101933         FALSE      1.9255241         0.4623531    FALSE
#> 60     0.20662870         FALSE      1.9010343         0.6267442    FALSE
#> 61     0.74092481         FALSE      2.5660120         1.3788481    FALSE
#> 62     0.14207175         FALSE      2.5318577         0.5997545    FALSE
#> 63     0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 64     0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 65     0.29619770         FALSE      1.9528871         0.7605529    FALSE
#> 66     0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 67     0.24491105         FALSE      1.5606127         0.6182324    FALSE
#> 68     0.34590876          TRUE      1.8121454         0.7917304    FALSE
#> 69     0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 70     0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 71     0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 72     0.95034762          TRUE      2.0612929         1.3996231    FALSE
#> 73     0.24194991          TRUE      1.9479143         0.6865112    FALSE
#> 74     0.07266310         FALSE      1.4425422         0.3237585    FALSE
#> 75     0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 76     0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 77     0.24194991          TRUE      1.9479143         0.6865112    FALSE
#> 78     0.18144886         FALSE      2.4611408         0.6682598    FALSE
#> 79     0.02409748         FALSE      1.4717238         0.1883211    FALSE
#> 80     0.34157143         FALSE      1.4746055         0.7097064    FALSE
#> 81     0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 82     0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 83     0.14637306         FALSE      2.0556672         0.5485383    FALSE
#> 84     0.16123500         FALSE      1.8960615         0.5529118    FALSE
#> 85     0.95034762          TRUE      2.0612929         1.3996231    FALSE
#> 86     0.15853767         FALSE      2.4771231         0.6266716    FALSE
#> 87     0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 88     0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 89     0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 90     0.34561900          TRUE      2.9827762         1.0153345    FALSE
#> 91     0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 92     0.58438798          TRUE      3.0666923         1.3387076    FALSE
#> 93     0.19797427         FALSE      2.3722519         0.6853064    FALSE
#> 94     0.02409748         FALSE      1.4717238         0.1883211    FALSE
#> 95     0.02409748         FALSE      1.4717238         0.1883211    FALSE
#> 96     0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 97     0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 98     0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 99     0.38576927          TRUE      1.9717511         0.8721473    FALSE
#> 100    0.16123500         FALSE      1.8960615         0.5529118    FALSE
#> 101    0.49991812          TRUE      1.9773769         0.9942467    FALSE
#> 102    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 103    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 104    0.34561900          TRUE      2.9827762         1.0153345    FALSE
#> 105    0.05966723         FALSE      1.5011864         0.2992852    FALSE
#> 106    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 107    0.29619770         FALSE      1.9528871         0.7605529    FALSE
#> 108    0.34590876          TRUE      1.8121454         0.7917304    FALSE
#> 109    0.16123500         FALSE      1.8960615         0.5529118    FALSE
#> 110    0.15853767         FALSE      2.4771231         0.6266716    FALSE
#> 111    0.36914586         FALSE      1.4766966         0.7383200    FALSE
#> 112    0.38576927          TRUE      1.9717511         0.8721473    FALSE
#> 113    0.14207175         FALSE      2.5318577         0.5997545    FALSE
#> 114    0.19797427         FALSE      2.3722519         0.6853064    FALSE
#> 115    0.15853767         FALSE      2.4771231         0.6266716    FALSE
#> 116    0.19797427         FALSE      2.3722519         0.6853064    FALSE
#> 117    0.69232314         FALSE      2.9582864         1.4311150    FALSE
#> 118    0.05966723         FALSE      1.5011864         0.2992852    FALSE
#> 119    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 120    0.30229242          TRUE      1.5851025         0.6922171    FALSE
#> 121    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 122    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 123    0.34590876          TRUE      1.8121454         0.7917304    FALSE
#> 124    0.28502758          TRUE      1.5264583         0.6596080    FALSE
#> 125    0.34590876          TRUE      1.8121454         0.7917304    FALSE
#> 126    0.35009398          TRUE      2.4017145         0.9169655    FALSE
#> 127    0.19300511         FALSE      2.9533136         0.7549865    FALSE
#> 128    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 129    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 130    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 131    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 132    0.35009398          TRUE      2.4017145         0.9169655    FALSE
#> 133    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 134    0.13727856         FALSE      2.8693975         0.6276199    FALSE
#> 135    0.95034762          TRUE      2.0612929         1.3996231    FALSE
#> 136    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 137    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 138    0.33321185          TRUE      2.3932071         0.8929977    FALSE
#> 139    0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 140    0.34157143         FALSE      1.4746055         0.7097064    FALSE
#> 141    0.35009398          TRUE      2.4017145         0.9169655    FALSE
#> 142    0.14637306         FALSE      2.0556672         0.5485383    FALSE
#> 143    0.18451072         FALSE      1.8668799         0.5869066    FALSE
#> 144    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 145    0.36914586         FALSE      1.4766966         0.7383200    FALSE
#> 146    0.48917884          TRUE      2.0368031         0.9981788    FALSE
#> 147    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 148    0.24491105         FALSE      1.5606127         0.6182324    FALSE
#> 149    0.36914586         FALSE      1.4766966         0.7383200    FALSE
#> 150    0.36914586         FALSE      1.4766966         0.7383200    FALSE
#> 151    0.34157143         FALSE      1.4746055         0.7097064    FALSE
#> 152    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 153    0.74183956         FALSE      3.0422025         1.5022737    FALSE
#> 154    0.20662870         FALSE      1.9010343         0.6267442    FALSE
#> 155    0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 156    0.20662870         FALSE      1.9010343         0.6267442    FALSE
#> 157    0.18451072         FALSE      1.8668799         0.5869066    FALSE
#> 158    0.38576927          TRUE      1.9717511         0.8721473    FALSE
#> 159    0.95034762          TRUE      2.0612929         1.3996231    FALSE
#> 160    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 161    0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 162    0.15578752         FALSE      2.5065857         0.6248958    FALSE
#> 163    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 164    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 165    0.74092481         FALSE      2.5660120         1.3788481    FALSE
#> 166    0.13727856         FALSE      2.8693975         0.6276199    FALSE
#> 167    0.23776824         FALSE      2.0094401         0.6912171    FALSE
#> 168    0.34157143         FALSE      1.4746055         0.7097064    FALSE
#> 169    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 170    0.28502758          TRUE      1.5264583         0.6596080    FALSE
#> 171    0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 172    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 173    0.30229242          TRUE      1.5851025         0.6922171    FALSE
#> 174    0.16123500         FALSE      1.8960615         0.5529118    FALSE
#> 175    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 176    0.11101933         FALSE      1.9255241         0.4623531    FALSE
#> 177    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 178    0.16123500         FALSE      1.8960615         0.5529118    FALSE
#> 179    0.34590876          TRUE      1.8121454         0.7917304    FALSE
#> 180    0.67816269          TRUE      2.4856306         1.2983304    FALSE
#> 181    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 182    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 183    0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 184    0.23776824         FALSE      2.0094401         0.6912171    FALSE
#> 185    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 186    0.33321185          TRUE      2.3932071         0.8929977    FALSE
#> 187    0.28502758          TRUE      1.5264583         0.6596080    FALSE
#> 188    0.13727856         FALSE      2.8693975         0.6276199    FALSE
#> 189    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 190    0.11101933         FALSE      1.9255241         0.4623531    FALSE
#> 191    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 192    0.04614570         FALSE      1.8639982         0.2932840    FALSE
#> 193    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 194    0.02409748         FALSE      1.4717238         0.1883211    FALSE
#> 195    0.34157143         FALSE      1.4746055         0.7097064    FALSE
#> 196    0.29619770         FALSE      1.9528871         0.7605529    FALSE
#> 197    0.49991812          TRUE      1.9773769         0.9942467    FALSE
#> 198    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 199    0.49991812          TRUE      1.9773769         0.9942467    FALSE
#> 200    0.05255594         FALSE      1.9849503         0.3229875    FALSE
#> 201    0.05966723         FALSE      1.5011864         0.2992852    FALSE
#> 202    0.28502758          TRUE      1.5264583         0.6596080    FALSE
#> 203    0.48917884          TRUE      2.0368031         0.9981788    FALSE
#> 204    0.95034762          TRUE      2.0612929         1.3996231    FALSE
#> 205    0.34157143         FALSE      1.4746055         0.7097064    FALSE
#> 206    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 207    0.02409748         FALSE      1.4717238         0.1883211    FALSE
#> 208    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 209    0.28149551         FALSE      1.9507960         0.7410400    FALSE
#> 210    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 211    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 212    0.19797427         FALSE      2.3722519         0.6853064    FALSE
#> 213    0.48917884          TRUE      2.0368031         0.9981788    FALSE
#> 214    0.05966723         FALSE      1.5011864         0.2992852    FALSE
#> 215    0.29619770         FALSE      1.9528871         0.7605529    FALSE
#> 216    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 217    0.28502758          TRUE      1.5264583         0.6596080    FALSE
#> 218    0.30229242          TRUE      1.5851025         0.6922171    FALSE
#> 219    0.36914586         FALSE      1.4766966         0.7383200    FALSE
#> 220    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 221    0.05966723         FALSE      1.5011864         0.2992852    FALSE
#> 222    0.67816269          TRUE      2.4856306         1.2983304    FALSE
#> 223    0.67816269          TRUE      2.4856306         1.2983304    FALSE
#> 224    0.95034762          TRUE      2.0612929         1.3996231    FALSE
#> 225    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 226    0.18451072         FALSE      1.8668799         0.5869066    FALSE
#> 227    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 228    0.16123500         FALSE      1.8960615         0.5529118    FALSE
#> 229    0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 230    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 231    0.95034762          TRUE      2.0612929         1.3996231    FALSE
#> 232    0.24194991          TRUE      1.9479143         0.6865112    FALSE
#> 233    0.14637306         FALSE      2.0556672         0.5485383    FALSE
#> 234    0.24491105         FALSE      1.5606127         0.6182324    FALSE
#> 235    0.24491105         FALSE      1.5606127         0.6182324    FALSE
#> 236    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 237    0.28502758          TRUE      1.5264583         0.6596080    FALSE
#> 238    0.36914586         FALSE      1.4766966         0.7383200    FALSE
#> 239    0.28502758          TRUE      1.5264583         0.6596080    FALSE
#> 240    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 241    0.05966723         FALSE      1.5011864         0.2992852    FALSE
#> 242    0.95034762         FALSE      2.0612929         1.3996231    FALSE
#> 243    0.34590876         FALSE      1.8121454         0.7917304    FALSE
#> 244    0.35009398         FALSE      2.4017145         0.9169655    FALSE
#> 245    0.29619770          TRUE      1.9528871         0.7605529    FALSE
#> 246    0.18144886         FALSE      2.4611408         0.6682598    FALSE
#> 247    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 248    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 249    0.09174564         FALSE      2.2883358         0.4581974    FALSE
#> 250    0.22038328          TRUE      2.5905018         0.7555814    FALSE
#> 251    0.36914586          TRUE      1.4766966         0.7383200    FALSE
#> 252    0.38576927         FALSE      1.9717511         0.8721473    FALSE
#> 253    0.95034762         FALSE      2.0612929         1.3996231    FALSE
#> 254    0.30229242         FALSE      1.5851025         0.6922171    FALSE
#> 255    0.24491105          TRUE      1.5606127         0.6182324    FALSE
#> 256    0.05255594         FALSE      1.9849503         0.3229875    FALSE
#> 257    0.34590876         FALSE      1.8121454         0.7917304    FALSE
#> 258    0.95034762         FALSE      2.0612929         1.3996231    FALSE
#> 259    0.22038328          TRUE      2.5905018         0.7555814    FALSE
#> 260    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 261    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 262    0.24491105          TRUE      1.5606127         0.6182324    FALSE
#> 263    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 264    0.48917884          TRUE      2.0368031         0.9981788    FALSE
#> 265    0.07266310         FALSE      1.4425422         0.3237585    FALSE
#> 266    0.28149551          TRUE      1.9507960         0.7410400    FALSE
#> 267    0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 268    0.95034762         FALSE      2.0612929         1.3996231    FALSE
#> 269    0.49991812         FALSE      1.9773769         0.9942467    FALSE
#> 270    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 271    0.16123500         FALSE      1.8960615         0.5529118    FALSE
#> 272    0.02409748         FALSE      1.4717238         0.1883211    FALSE
#> 273    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 274    0.49991812         FALSE      1.9773769         0.9942467    FALSE
#> 275    0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 276    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 277    0.34157143          TRUE      1.4746055         0.7097064    FALSE
#> 278    0.24491105          TRUE      1.5606127         0.6182324    FALSE
#> 279    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 280    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 281    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 282    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 283    0.23776824         FALSE      2.0094401         0.6912171    FALSE
#> 284    0.05255594         FALSE      1.9849503         0.3229875    FALSE
#> 285    0.74092481          TRUE      2.5660120         1.3788481    FALSE
#> 286    0.74092481          TRUE      2.5660120         1.3788481    FALSE
#> 287    0.36914586          TRUE      1.4766966         0.7383200    FALSE
#> 288    0.95034762         FALSE      2.0612929         1.3996231    FALSE
#> 289    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 290    0.38576927         FALSE      1.9717511         0.8721473    FALSE
#> 291    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 292    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 293    0.24491105          TRUE      1.5606127         0.6182324    FALSE
#> 294    0.49991812         FALSE      1.9773769         0.9942467    FALSE
#> 295    0.48917884          TRUE      2.0368031         0.9981788    FALSE
#> 296    0.30229242         FALSE      1.5851025         0.6922171    FALSE
#> 297    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 298    0.49991812         FALSE      1.9773769         0.9942467    FALSE
#> 299    0.11101933         FALSE      1.9255241         0.4623531    FALSE
#> 300    0.20662870         FALSE      1.9010343         0.6267442    FALSE
#> 301    0.74092481          TRUE      2.5660120         1.3788481    FALSE
#> 302    0.14207175         FALSE      2.5318577         0.5997545    FALSE
#> 303    0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 304    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 305    0.29619770          TRUE      1.9528871         0.7605529    FALSE
#> 306    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 307    0.24491105          TRUE      1.5606127         0.6182324    FALSE
#> 308    0.34590876         FALSE      1.8121454         0.7917304    FALSE
#> 309    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 310    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 311    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 312    0.95034762         FALSE      2.0612929         1.3996231    FALSE
#> 313    0.24194991         FALSE      1.9479143         0.6865112    FALSE
#> 314    0.07266310         FALSE      1.4425422         0.3237585    FALSE
#> 315    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 316    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 317    0.24194991         FALSE      1.9479143         0.6865112    FALSE
#> 318    0.18144886         FALSE      2.4611408         0.6682598    FALSE
#> 319    0.02409748         FALSE      1.4717238         0.1883211    FALSE
#> 320    0.34157143          TRUE      1.4746055         0.7097064    FALSE
#> 321    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 322    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 323    0.14637306         FALSE      2.0556672         0.5485383    FALSE
#> 324    0.16123500         FALSE      1.8960615         0.5529118    FALSE
#> 325    0.95034762         FALSE      2.0612929         1.3996231    FALSE
#> 326    0.15853767          TRUE      2.4771231         0.6266716    FALSE
#> 327    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 328    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 329    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 330    0.34561900          TRUE      2.9827762         1.0153345    FALSE
#> 331    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 332    0.58438798          TRUE      3.0666923         1.3387076    FALSE
#> 333    0.19797427         FALSE      2.3722519         0.6853064    FALSE
#> 334    0.02409748         FALSE      1.4717238         0.1883211    FALSE
#> 335    0.02409748         FALSE      1.4717238         0.1883211    FALSE
#> 336    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 337    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 338    0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 339    0.38576927         FALSE      1.9717511         0.8721473    FALSE
#> 340    0.16123500         FALSE      1.8960615         0.5529118    FALSE
#> 341    0.49991812         FALSE      1.9773769         0.9942467    FALSE
#> 342    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 343    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 344    0.34561900          TRUE      2.9827762         1.0153345    FALSE
#> 345    0.05966723         FALSE      1.5011864         0.2992852    FALSE
#> 346    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 347    0.29619770          TRUE      1.9528871         0.7605529    FALSE
#> 348    0.34590876         FALSE      1.8121454         0.7917304    FALSE
#> 349    0.16123500         FALSE      1.8960615         0.5529118    FALSE
#> 350    0.15853767          TRUE      2.4771231         0.6266716    FALSE
#> 351    0.36914586          TRUE      1.4766966         0.7383200    FALSE
#> 352    0.38576927         FALSE      1.9717511         0.8721473    FALSE
#> 353    0.14207175         FALSE      2.5318577         0.5997545    FALSE
#> 354    0.19797427         FALSE      2.3722519         0.6853064    FALSE
#> 355    0.15853767          TRUE      2.4771231         0.6266716    FALSE
#> 356    0.19797427         FALSE      2.3722519         0.6853064    FALSE
#> 357    0.69232314          TRUE      2.9582864         1.4311150    FALSE
#> 358    0.05966723         FALSE      1.5011864         0.2992852    FALSE
#> 359    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 360    0.30229242         FALSE      1.5851025         0.6922171    FALSE
#> 361    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 362    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 363    0.34590876         FALSE      1.8121454         0.7917304    FALSE
#> 364    0.28502758         FALSE      1.5264583         0.6596080    FALSE
#> 365    0.34590876         FALSE      1.8121454         0.7917304    FALSE
#> 366    0.35009398         FALSE      2.4017145         0.9169655    FALSE
#> 367    0.19300511          TRUE      2.9533136         0.7549865    FALSE
#> 368    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 369    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 370    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 371    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 372    0.35009398         FALSE      2.4017145         0.9169655    FALSE
#> 373    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 374    0.13727856          TRUE      2.8693975         0.6276199    FALSE
#> 375    0.95034762         FALSE      2.0612929         1.3996231    FALSE
#> 376    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 377    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 378    0.33321185          TRUE      2.3932071         0.8929977    FALSE
#> 379    0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 380    0.34157143          TRUE      1.4746055         0.7097064    FALSE
#> 381    0.35009398         FALSE      2.4017145         0.9169655    FALSE
#> 382    0.14637306         FALSE      2.0556672         0.5485383    FALSE
#> 383    0.18451072          TRUE      1.8668799         0.5869066    FALSE
#> 384    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 385    0.36914586          TRUE      1.4766966         0.7383200    FALSE
#> 386    0.48917884          TRUE      2.0368031         0.9981788    FALSE
#> 387    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 388    0.24491105          TRUE      1.5606127         0.6182324    FALSE
#> 389    0.36914586          TRUE      1.4766966         0.7383200    FALSE
#> 390    0.36914586          TRUE      1.4766966         0.7383200    FALSE
#> 391    0.34157143          TRUE      1.4746055         0.7097064    FALSE
#> 392    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 393    0.74183956          TRUE      3.0422025         1.5022737    FALSE
#> 394    0.20662870         FALSE      1.9010343         0.6267442    FALSE
#> 395    0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 396    0.20662870         FALSE      1.9010343         0.6267442    FALSE
#> 397    0.18451072          TRUE      1.8668799         0.5869066    FALSE
#> 398    0.38576927         FALSE      1.9717511         0.8721473    FALSE
#> 399    0.95034762         FALSE      2.0612929         1.3996231    FALSE
#> 400    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 401    0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 402    0.15578752          TRUE      2.5065857         0.6248958    FALSE
#> 403    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 404    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 405    0.74092481          TRUE      2.5660120         1.3788481    FALSE
#> 406    0.13727856          TRUE      2.8693975         0.6276199    FALSE
#> 407    0.23776824         FALSE      2.0094401         0.6912171    FALSE
#> 408    0.34157143          TRUE      1.4746055         0.7097064    FALSE
#> 409    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 410    0.28502758         FALSE      1.5264583         0.6596080    FALSE
#> 411    0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 412    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 413    0.30229242         FALSE      1.5851025         0.6922171    FALSE
#> 414    0.16123500         FALSE      1.8960615         0.5529118    FALSE
#> 415    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 416    0.11101933         FALSE      1.9255241         0.4623531    FALSE
#> 417    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 418    0.16123500         FALSE      1.8960615         0.5529118    FALSE
#> 419    0.34590876         FALSE      1.8121454         0.7917304    FALSE
#> 420    0.67816269         FALSE      2.4856306         1.2983304    FALSE
#> 421    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 422    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 423    0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 424    0.23776824         FALSE      2.0094401         0.6912171    FALSE
#> 425    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 426    0.33321185          TRUE      2.3932071         0.8929977    FALSE
#> 427    0.28502758         FALSE      1.5264583         0.6596080    FALSE
#> 428    0.13727856          TRUE      2.8693975         0.6276199    FALSE
#> 429    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 430    0.11101933         FALSE      1.9255241         0.4623531    FALSE
#> 431    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 432    0.04614570         FALSE      1.8639982         0.2932840    FALSE
#> 433    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 434    0.02409748         FALSE      1.4717238         0.1883211    FALSE
#> 435    0.34157143          TRUE      1.4746055         0.7097064    FALSE
#> 436    0.29619770          TRUE      1.9528871         0.7605529    FALSE
#> 437    0.49991812         FALSE      1.9773769         0.9942467    FALSE
#> 438    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 439    0.49991812         FALSE      1.9773769         0.9942467    FALSE
#> 440    0.05255594         FALSE      1.9849503         0.3229875    FALSE
#> 441    0.05966723         FALSE      1.5011864         0.2992852    FALSE
#> 442    0.28502758         FALSE      1.5264583         0.6596080    FALSE
#> 443    0.48917884          TRUE      2.0368031         0.9981788    FALSE
#> 444    0.95034762         FALSE      2.0612929         1.3996231    FALSE
#> 445    0.34157143          TRUE      1.4746055         0.7097064    FALSE
#> 446    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 447    0.02409748         FALSE      1.4717238         0.1883211    FALSE
#> 448    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 449    0.28149551          TRUE      1.9507960         0.7410400    FALSE
#> 450    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 451    0.11209144         FALSE      1.0502678         0.3431123    FALSE
#> 452    0.19797427         FALSE      2.3722519         0.6853064    FALSE
#> 453    0.48917884          TRUE      2.0368031         0.9981788    FALSE
#> 454    0.05966723         FALSE      1.5011864         0.2992852    FALSE
#> 455    0.29619770          TRUE      1.9528871         0.7605529    FALSE
#> 456    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 457    0.28502758         FALSE      1.5264583         0.6596080    FALSE
#> 458    0.30229242         FALSE      1.5851025         0.6922171    FALSE
#> 459    0.36914586          TRUE      1.4766966         0.7383200    FALSE
#> 460    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 461    0.05966723         FALSE      1.5011864         0.2992852    FALSE
#> 462    0.67816269         FALSE      2.4856306         1.2983304    FALSE
#> 463    0.67816269         FALSE      2.4856306         1.2983304    FALSE
#> 464    0.95034762         FALSE      2.0612929         1.3996231    FALSE
#> 465    0.16645545         FALSE      1.3878077         0.4806331    FALSE
#> 466    0.18451072          TRUE      1.8668799         0.5869066    FALSE
#> 467    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 468    0.16123500         FALSE      1.8960615         0.5529118    FALSE
#> 469    0.91588379          TRUE      2.4820960         1.5077505    FALSE
#> 470    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 471    0.95034762         FALSE      2.0612929         1.3996231    FALSE
#> 472    0.24194991         FALSE      1.9479143         0.6865112    FALSE
#> 473    0.14637306         FALSE      2.0556672         0.5485383    FALSE
#> 474    0.24491105          TRUE      1.5606127         0.6182324    FALSE
#> 475    0.24491105          TRUE      1.5606127         0.6182324    FALSE
#> 476    0.38111217         FALSE      0.9663518         0.6068677    FALSE
#> 477    0.28502758         FALSE      1.5264583         0.6596080    FALSE
#> 478    0.36914586          TRUE      1.4766966         0.7383200    FALSE
#> 479    0.28502758         FALSE      1.5264583         0.6596080    FALSE
#> 480    0.63265574          TRUE      1.3906894         0.9379913    FALSE
#> 
#> $variable_contrib
#>                  Dim1         Dim2
#> extension  0.36584093 0.5005658658
#> adoption   0.16303742 0.0003111221
#> soil_test  0.43382642 0.0016163094
#> irrigation 0.03729522 0.4975067027
#> 
#> $eta2
#>                  Dim1         Dim2
#> extension  0.52345476 0.6123562096
#> adoption   0.23327819 0.0003806044
#> soil_test  0.62073017 0.0019772764
#> irrigation 0.05336298 0.6086138499
#> 
#> $v_test
#>                             Dim1        Dim2
#> extension:cooperative  -2.723075   2.2976350
#> extension:none         10.999731   1.4537009
#> extension:private      -1.165292 -11.8487609
#> extension:public       -5.873547   6.7950909
#> adoption:no             7.466826   0.3016031
#> adoption:yes           -7.466826  -0.3016031
#> soil_test:no           12.180087  -0.6874366
#> soil_test:yes         -12.180087   0.6874366
#> irrigation:drip        -2.333798 -11.0538093
#> irrigation:rainfed      3.506054   1.3160304
#> irrigation:sprinkler   -1.924673   7.7782330
#> 
#> $individual_contrib
#>             Dim1         Dim2
#> 1   8.640341e-04 2.097378e-04
#> 2   2.270668e-02 1.306053e-04
#> 3   4.487966e-03 3.290846e-03
#> 4   7.866150e-03 2.255054e-03
#> 5   1.365596e-03 6.283472e-03
#> 6   3.896209e-03 1.527028e-03
#> 7   5.621137e-03 5.412224e-03
#> 8   5.621137e-03 5.412224e-03
#> 9   1.117201e-04 2.729627e-03
#> 10  2.380334e-03 4.993927e-03
#> 11  1.649016e-03 5.497969e-03
#> 12  6.568401e-03 2.680483e-03
#> 13  2.270668e-02 1.306053e-04
#> 14  5.347309e-03 2.738473e-04
#> 15  9.751639e-06 5.195855e-03
#> 16  2.292933e-04 1.153087e-03
#> 17  4.487966e-03 3.290846e-03
#> 18  2.270668e-02 1.306053e-04
#> 19  2.380334e-03 4.993927e-03
#> 20  5.621137e-03 5.412224e-03
#> 21  5.621137e-03 5.412224e-03
#> 22  9.751639e-06 5.195855e-03
#> 23  1.684339e-04 1.406901e-03
#> 24  6.510040e-03 5.960203e-03
#> 25  4.348479e-04 9.194603e-04
#> 26  2.145418e-03 4.972190e-03
#> 27  4.217815e-03 2.603845e-02
#> 28  2.270668e-02 1.306053e-04
#> 29  1.143970e-02 8.765194e-05
#> 30  5.621137e-03 5.412224e-03
#> 31  5.410947e-04 3.532151e-03
#> 32  2.496251e-05 4.539777e-04
#> 33  5.621137e-03 5.412224e-03
#> 34  1.143970e-02 8.765194e-05
#> 35  4.217815e-03 2.603845e-02
#> 36  5.621137e-03 5.412224e-03
#> 37  9.761502e-04 5.720475e-03
#> 38  9.751639e-06 5.195855e-03
#> 39  5.621137e-03 5.412224e-03
#> 40  2.374329e-03 3.702063e-04
#> 41  5.621137e-03 5.412224e-03
#> 42  3.215916e-03 1.256183e-03
#> 43  3.009631e-03 2.989190e-03
#> 44  2.292933e-04 1.153087e-03
#> 45  4.500281e-04 2.537596e-02
#> 46  4.500281e-04 2.537596e-02
#> 47  1.649016e-03 5.497969e-03
#> 48  2.270668e-02 1.306053e-04
#> 49  3.215916e-03 1.256183e-03
#> 50  6.568401e-03 2.680483e-03
#> 51  1.684339e-04 1.406901e-03
#> 52  1.684339e-04 1.406901e-03
#> 53  9.751639e-06 5.195855e-03
#> 54  1.143970e-02 8.765194e-05
#> 55  6.510040e-03 5.960203e-03
#> 56  5.347309e-03 2.738473e-04
#> 57  1.684339e-04 1.406901e-03
#> 58  1.143970e-02 8.765194e-05
#> 59  1.238605e-04 2.767546e-03
#> 60  3.466062e-03 1.297667e-03
#> 61  4.500281e-04 2.537596e-02
#> 62  1.619839e-03 3.006049e-03
#> 63  4.217815e-03 2.603845e-02
#> 64  3.215916e-03 1.256183e-03
#> 65  1.365596e-03 6.283472e-03
#> 66  5.621137e-03 5.412224e-03
#> 67  9.751639e-06 5.195855e-03
#> 68  4.487966e-03 3.290846e-03
#> 69  2.374329e-03 3.702063e-04
#> 70  1.684339e-04 1.406901e-03
#> 71  2.374329e-03 3.702063e-04
#> 72  2.270668e-02 1.306053e-04
#> 73  5.265796e-03 2.620088e-04
#> 74  4.348479e-04 9.194603e-04
#> 75  1.684339e-04 1.406901e-03
#> 76  1.684339e-04 1.406901e-03
#> 77  5.265796e-03 2.620088e-04
#> 78  3.896209e-03 1.527028e-03
#> 79  2.496251e-05 4.539777e-04
#> 80  9.761502e-04 5.720475e-03
#> 81  3.215916e-03 1.256183e-03
#> 82  3.215916e-03 1.256183e-03
#> 83  1.392397e-03 2.470823e-03
#> 84  5.410947e-04 3.532151e-03
#> 85  2.270668e-02 1.306053e-04
#> 86  8.604176e-04 4.344036e-03
#> 87  3.215916e-03 1.256183e-03
#> 88  3.215916e-03 1.256183e-03
#> 89  3.215916e-03 1.256183e-03
#> 90  6.826046e-03 6.061213e-03
#> 91  5.621137e-03 5.412224e-03
#> 92  1.596451e-02 5.743789e-03
#> 93  2.948556e-03 2.949775e-03
#> 94  2.496251e-05 4.539777e-04
#> 95  2.496251e-05 4.539777e-04
#> 96  1.684339e-04 1.406901e-03
#> 97  5.621137e-03 5.412224e-03
#> 98  4.217815e-03 2.603845e-02
#> 99  6.568401e-03 2.680483e-03
#> 100 5.410947e-04 3.532151e-03
#> 101 1.143970e-02 8.765194e-05
#> 102 3.215916e-03 1.256183e-03
#> 103 3.215916e-03 1.256183e-03
#> 104 6.826046e-03 6.061213e-03
#> 105 8.640341e-04 2.097378e-04
#> 106 3.215916e-03 1.256183e-03
#> 107 1.365596e-03 6.283472e-03
#> 108 4.487966e-03 3.290846e-03
#> 109 5.410947e-04 3.532151e-03
#> 110 8.604176e-04 4.344036e-03
#> 111 1.649016e-03 5.497969e-03
#> 112 6.568401e-03 2.680483e-03
#> 113 1.619839e-03 3.006049e-03
#> 114 2.948556e-03 2.949775e-03
#> 115 8.604176e-04 4.344036e-03
#> 116 2.948556e-03 2.949775e-03
#> 117 1.591975e-04 2.771706e-02
#> 118 8.640341e-04 2.097378e-04
#> 119 3.215916e-03 1.256183e-03
#> 120 5.347309e-03 2.738473e-04
#> 121 3.215916e-03 1.256183e-03
#> 122 1.684339e-04 1.406901e-03
#> 123 4.487966e-03 3.290846e-03
#> 124 4.171073e-03 1.049022e-03
#> 125 4.487966e-03 3.290846e-03
#> 126 7.866150e-03 2.255054e-03
#> 127 2.326054e-03 5.045171e-03
#> 128 1.684339e-04 1.406901e-03
#> 129 2.374329e-03 3.702063e-04
#> 130 3.215916e-03 1.256183e-03
#> 131 3.215916e-03 1.256183e-03
#> 132 7.866150e-03 2.255054e-03
#> 133 1.684339e-04 1.406901e-03
#> 134 2.023506e-05 5.342934e-03
#> 135 2.270668e-02 1.306053e-04
#> 136 5.621137e-03 5.412224e-03
#> 137 1.684339e-04 1.406901e-03
#> 138 5.338306e-03 4.620643e-03
#> 139 4.217815e-03 2.603845e-02
#> 140 9.761502e-04 5.720475e-03
#> 141 7.866150e-03 2.255054e-03
#> 142 1.392397e-03 2.470823e-03
#> 143 6.696777e-06 4.685095e-03
#> 144 2.374329e-03 3.702063e-04
#> 145 1.649016e-03 5.497969e-03
#> 146 6.510040e-03 5.960203e-03
#> 147 2.374329e-03 3.702063e-04
#> 148 9.751639e-06 5.195855e-03
#> 149 1.649016e-03 5.497969e-03
#> 150 1.649016e-03 5.497969e-03
#> 151 9.761502e-04 5.720475e-03
#> 152 3.215916e-03 1.256183e-03
#> 153 3.175119e-03 2.703341e-02
#> 154 3.466062e-03 1.297667e-03
#> 155 4.217815e-03 2.603845e-02
#> 156 3.466062e-03 1.297667e-03
#> 157 6.696777e-06 4.685095e-03
#> 158 6.568401e-03 2.680483e-03
#> 159 2.270668e-02 1.306053e-04
#> 160 2.374329e-03 3.702063e-04
#> 161 4.217815e-03 2.603845e-02
#> 162 2.558166e-05 5.290195e-03
#> 163 3.215916e-03 1.256183e-03
#> 164 2.374329e-03 3.702063e-04
#> 165 4.500281e-04 2.537596e-02
#> 166 2.023506e-05 5.342934e-03
#> 167 3.009631e-03 2.989190e-03
#> 168 9.761502e-04 5.720475e-03
#> 169 2.374329e-03 3.702063e-04
#> 170 4.171073e-03 1.049022e-03
#> 171 4.217815e-03 2.603845e-02
#> 172 3.215916e-03 1.256183e-03
#> 173 5.347309e-03 2.738473e-04
#> 174 5.410947e-04 3.532151e-03
#> 175 2.374329e-03 3.702063e-04
#> 176 1.238605e-04 2.767546e-03
#> 177 3.215916e-03 1.256183e-03
#> 178 5.410947e-04 3.532151e-03
#> 179 4.487966e-03 3.290846e-03
#> 180 1.753563e-02 2.455541e-03
#> 181 1.684339e-04 1.406901e-03
#> 182 2.374329e-03 3.702063e-04
#> 183 4.217815e-03 2.603845e-02
#> 184 3.009631e-03 2.989190e-03
#> 185 2.374329e-03 3.702063e-04
#> 186 5.338306e-03 4.620643e-03
#> 187 4.171073e-03 1.049022e-03
#> 188 2.023506e-05 5.342934e-03
#> 189 3.215916e-03 1.256183e-03
#> 190 1.238605e-04 2.767546e-03
#> 191 1.684339e-04 1.406901e-03
#> 192 8.314552e-04 1.993936e-04
#> 193 2.374329e-03 3.702063e-04
#> 194 2.496251e-05 4.539777e-04
#> 195 9.761502e-04 5.720475e-03
#> 196 1.365596e-03 6.283472e-03
#> 197 1.143970e-02 8.765194e-05
#> 198 3.215916e-03 1.256183e-03
#> 199 1.143970e-02 8.765194e-05
#> 200 2.292933e-04 1.153087e-03
#> 201 8.640341e-04 2.097378e-04
#> 202 4.171073e-03 1.049022e-03
#> 203 6.510040e-03 5.960203e-03
#> 204 2.270668e-02 1.306053e-04
#> 205 9.761502e-04 5.720475e-03
#> 206 1.684339e-04 1.406901e-03
#> 207 2.496251e-05 4.539777e-04
#> 208 2.374329e-03 3.702063e-04
#> 209 2.145418e-03 4.972190e-03
#> 210 5.621137e-03 5.412224e-03
#> 211 1.684339e-04 1.406901e-03
#> 212 2.948556e-03 2.949775e-03
#> 213 6.510040e-03 5.960203e-03
#> 214 8.640341e-04 2.097378e-04
#> 215 1.365596e-03 6.283472e-03
#> 216 3.215916e-03 1.256183e-03
#> 217 4.171073e-03 1.049022e-03
#> 218 5.347309e-03 2.738473e-04
#> 219 1.649016e-03 5.497969e-03
#> 220 2.374329e-03 3.702063e-04
#> 221 8.640341e-04 2.097378e-04
#> 222 1.753563e-02 2.455541e-03
#> 223 1.753563e-02 2.455541e-03
#> 224 2.270668e-02 1.306053e-04
#> 225 2.374329e-03 3.702063e-04
#> 226 6.696777e-06 4.685095e-03
#> 227 5.621137e-03 5.412224e-03
#> 228 5.410947e-04 3.532151e-03
#> 229 4.217815e-03 2.603845e-02
#> 230 3.215916e-03 1.256183e-03
#> 231 2.270668e-02 1.306053e-04
#> 232 5.265796e-03 2.620088e-04
#> 233 1.392397e-03 2.470823e-03
#> 234 9.751639e-06 5.195855e-03
#> 235 9.751639e-06 5.195855e-03
#> 236 3.215916e-03 1.256183e-03
#> 237 4.171073e-03 1.049022e-03
#> 238 1.649016e-03 5.497969e-03
#> 239 4.171073e-03 1.049022e-03
#> 240 5.621137e-03 5.412224e-03
#> 
#> $individual_cos2
#>             Dim1        Dim2
#> 1   0.0494122215 0.010255013
#> 2   0.9456969504 0.004650667
#> 3   0.2126153554 0.133293402
#> 4   0.2811764443 0.068917533
#> 5   0.0600320712 0.236165633
#> 6   0.1359076520 0.045541209
#> 7   0.3470021070 0.285653631
#> 8   0.3470021070 0.285653631
#> 9   0.0041913077 0.087554330
#> 10  0.0788845909 0.141498689
#> 11  0.0958675681 0.273278293
#> 12  0.2859865956 0.099782678
#> 13  0.9456969504 0.004650667
#> 14  0.2896116640 0.012680761
#> 15  0.0005364393 0.244374607
#> 16  0.0099169873 0.042638956
#> 17  0.2126153554 0.133293402
#> 18  0.9456969504 0.004650667
#> 19  0.0788845909 0.141498689
#> 20  0.3470021070 0.285653631
#> 21  0.3470021070 0.285653631
#> 22  0.0005364393 0.244374607
#> 23  0.0137678929 0.098323551
#> 24  0.2743927761 0.214786068
#> 25  0.0258789679 0.046784136
#> 26  0.0944143678 0.187081147
#> 27  0.1458837860 0.770000003
#> 28  0.9456969504 0.004650667
#> 29  0.4966645003 0.003253615
#> 30  0.3470021070 0.285653631
#> 31  0.0244996008 0.136735402
#> 32  0.0014561294 0.022641352
#> 33  0.3470021070 0.285653631
#> 34  0.4966645003 0.003253615
#> 35  0.1458837860 0.770000003
#> 36  0.3470021070 0.285653631
#> 37  0.0568301598 0.284741269
#> 38  0.0005364393 0.244374607
#> 39  0.3470021070 0.285653631
#> 40  0.1468756312 0.019579819
#> 41  0.3470021070 0.285653631
#> 42  0.2856982425 0.095413928
#> 43  0.1285808428 0.109187402
#> 44  0.0099169873 0.042638956
#> 45  0.0150563256 0.725868483
#> 46  0.0150563256 0.725868483
#> 47  0.0958675681 0.273278293
#> 48  0.9456969504 0.004650667
#> 49  0.2856982425 0.095413928
#> 50  0.2859865956 0.099782678
#> 51  0.0137678929 0.098323551
#> 52  0.0137678929 0.098323551
#> 53  0.0005364393 0.244374607
#> 54  0.4966645003 0.003253615
#> 55  0.2743927761 0.214786068
#> 56  0.2896116640 0.012680761
#> 57  0.0137678929 0.098323551
#> 58  0.4966645003 0.003253615
#> 59  0.0055223253 0.105497002
#> 60  0.1565252886 0.050103416
#> 61  0.0150563256 0.725868483
#> 62  0.0549250688 0.087146681
#> 63  0.1458837860 0.770000003
#> 64  0.2856982425 0.095413928
#> 65  0.0600320712 0.236165633
#> 66  0.3470021070 0.285653631
#> 67  0.0005364393 0.244374607
#> 68  0.2126153554 0.133293402
#> 69  0.1468756312 0.019579819
#> 70  0.0137678929 0.098323551
#> 71  0.1468756312 0.019579819
#> 72  0.9456969504 0.004650667
#> 73  0.2320771104 0.009872797
#> 74  0.0258789679 0.046784136
#> 75  0.0137678929 0.098323551
#> 76  0.0137678929 0.098323551
#> 77  0.2320771104 0.009872797
#> 78  0.1359076520 0.045541209
#> 79  0.0014561294 0.022641352
#> 80  0.0568301598 0.284741269
#> 81  0.2856982425 0.095413928
#> 82  0.2856982425 0.095413928
#> 83  0.0581498122 0.088223249
#> 84  0.0244996008 0.136735402
#> 85  0.9456969504 0.004650667
#> 86  0.0298194600 0.128718205
#> 87  0.2856982425 0.095413928
#> 88  0.2856982425 0.095413928
#> 89  0.2856982425 0.095413928
#> 90  0.1964656429 0.149153354
#> 91  0.3470021070 0.285653631
#> 92  0.4469134053 0.137474577
#> 93  0.1067054827 0.091268789
#> 94  0.0014561294 0.022641352
#> 95  0.0014561294 0.022641352
#> 96  0.0137678929 0.098323551
#> 97  0.3470021070 0.285653631
#> 98  0.1458837860 0.770000003
#> 99  0.2859865956 0.099782678
#> 100 0.0244996008 0.136735402
#> 101 0.4966645003 0.003253615
#> 102 0.2856982425 0.095413928
#> 103 0.2856982425 0.095413928
#> 104 0.1964656429 0.149153354
#> 105 0.0494122215 0.010255013
#> 106 0.2856982425 0.095413928
#> 107 0.0600320712 0.236165633
#> 108 0.2126153554 0.133293402
#> 109 0.0244996008 0.136735402
#> 110 0.0298194600 0.128718205
#> 111 0.0958675681 0.273278293
#> 112 0.2859865956 0.099782678
#> 113 0.0549250688 0.087146681
#> 114 0.1067054827 0.091268789
#> 115 0.0298194600 0.128718205
#> 116 0.1067054827 0.091268789
#> 117 0.0046199173 0.687703223
#> 118 0.0494122215 0.010255013
#> 119 0.2856982425 0.095413928
#> 120 0.2896116640 0.012680761
#> 121 0.2856982425 0.095413928
#> 122 0.0137678929 0.098323551
#> 123 0.2126153554 0.133293402
#> 124 0.2345853975 0.050442178
#> 125 0.2126153554 0.133293402
#> 126 0.2811764443 0.068917533
#> 127 0.0676158143 0.125389300
#> 128 0.0137678929 0.098323551
#> 129 0.1468756312 0.019579819
#> 130 0.2856982425 0.095413928
#> 131 0.2856982425 0.095413928
#> 132 0.2811764443 0.068917533
#> 133 0.0137678929 0.098323551
#> 134 0.0006054132 0.136673151
#> 135 0.9456969504 0.004650667
#> 136 0.3470021070 0.285653631
#> 137 0.0137678929 0.098323551
#> 138 0.1914967151 0.141715137
#> 139 0.1458837860 0.770000003
#> 140 0.0568301598 0.284741269
#> 141 0.2811764443 0.068917533
#> 142 0.0581498122 0.088223249
#> 143 0.0003079552 0.184202769
#> 144 0.1468756312 0.019579819
#> 145 0.0958675681 0.273278293
#> 146 0.2743927761 0.214786068
#> 147 0.1468756312 0.019579819
#> 148 0.0005364393 0.244374607
#> 149 0.0958675681 0.273278293
#> 150 0.0958675681 0.273278293
#> 151 0.0568301598 0.284741269
#> 152 0.2856982425 0.095413928
#> 153 0.0896003953 0.652239166
#> 154 0.1565252886 0.050103416
#> 155 0.1458837860 0.770000003
#> 156 0.1565252886 0.050103416
#> 157 0.0003079552 0.184202769
#> 158 0.2859865956 0.099782678
#> 159 0.9456969504 0.004650667
#> 160 0.1468756312 0.019579819
#> 161 0.1458837860 0.770000003
#> 162 0.0008761616 0.154911360
#> 163 0.2856982425 0.095413928
#> 164 0.1468756312 0.019579819
#> 165 0.0150563256 0.725868483
#> 166 0.0006054132 0.136673151
#> 167 0.1285808428 0.109187402
#> 168 0.0568301598 0.284741269
#> 169 0.1468756312 0.019579819
#> 170 0.2345853975 0.050442178
#> 171 0.1458837860 0.770000003
#> 172 0.2856982425 0.095413928
#> 173 0.2896116640 0.012680761
#> 174 0.0244996008 0.136735402
#> 175 0.1468756312 0.019579819
#> 176 0.0055223253 0.105497002
#> 177 0.2856982425 0.095413928
#> 178 0.0244996008 0.136735402
#> 179 0.2126153554 0.133293402
#> 180 0.6056515519 0.072511143
#> 181 0.0137678929 0.098323551
#> 182 0.1468756312 0.019579819
#> 183 0.1458837860 0.770000003
#> 184 0.1285808428 0.109187402
#> 185 0.1468756312 0.019579819
#> 186 0.1914967151 0.141715137
#> 187 0.2345853975 0.050442178
#> 188 0.0006054132 0.136673151
#> 189 0.2856982425 0.095413928
#> 190 0.0055223253 0.105497002
#> 191 0.0137678929 0.098323551
#> 192 0.0382940676 0.007851632
#> 193 0.1468756312 0.019579819
#> 194 0.0014561294 0.022641352
#> 195 0.0568301598 0.284741269
#> 196 0.0600320712 0.236165633
#> 197 0.4966645003 0.003253615
#> 198 0.2856982425 0.095413928
#> 199 0.4966645003 0.003253615
#> 200 0.0099169873 0.042638956
#> 201 0.0494122215 0.010255013
#> 202 0.2345853975 0.050442178
#> 203 0.2743927761 0.214786068
#> 204 0.9456969504 0.004650667
#> 205 0.0568301598 0.284741269
#> 206 0.0137678929 0.098323551
#> 207 0.0014561294 0.022641352
#> 208 0.1468756312 0.019579819
#> 209 0.0944143678 0.187081147
#> 210 0.3470021070 0.285653631
#> 211 0.0137678929 0.098323551
#> 212 0.1067054827 0.091268789
#> 213 0.2743927761 0.214786068
#> 214 0.0494122215 0.010255013
#> 215 0.0600320712 0.236165633
#> 216 0.2856982425 0.095413928
#> 217 0.2345853975 0.050442178
#> 218 0.2896116640 0.012680761
#> 219 0.0958675681 0.273278293
#> 220 0.1468756312 0.019579819
#> 221 0.0494122215 0.010255013
#> 222 0.6056515519 0.072511143
#> 223 0.6056515519 0.072511143
#> 224 0.9456969504 0.004650667
#> 225 0.1468756312 0.019579819
#> 226 0.0003079552 0.184202769
#> 227 0.3470021070 0.285653631
#> 228 0.0244996008 0.136735402
#> 229 0.1458837860 0.770000003
#> 230 0.2856982425 0.095413928
#> 231 0.9456969504 0.004650667
#> 232 0.2320771104 0.009872797
#> 233 0.0581498122 0.088223249
#> 234 0.0005364393 0.244374607
#> 235 0.0005364393 0.244374607
#> 236 0.2856982425 0.095413928
#> 237 0.2345853975 0.050442178
#> 238 0.0958675681 0.273278293
#> 239 0.2345853975 0.050442178
#> 240 0.3470021070 0.285653631
#> 
#> $rankings
#> $rankings$categories
#>    dimension   variable    category                 label   role   n proportion
#> 1          1  soil_test          no          soil_test:no active  72  0.3000000
#> 2          1  extension        none        extension:none active  49  0.2041667
#> 3          1  soil_test         yes         soil_test:yes active 168  0.7000000
#> 4          1   adoption          no           adoption:no active 110  0.4583333
#> 5          1   adoption         yes          adoption:yes active 130  0.5416667
#> 6          1  extension      public      extension:public active  87  0.3625000
#> 7          1  extension cooperative extension:cooperative active  54  0.2250000
#> 8          1 irrigation     rainfed    irrigation:rainfed active 131  0.5458333
#> 9          1 irrigation        drip       irrigation:drip active  41  0.1708333
#> 10         1 irrigation   sprinkler  irrigation:sprinkler active  68  0.2833333
#> 11         2  extension     private     extension:private active  50  0.2083333
#> 12         2 irrigation        drip       irrigation:drip active  41  0.1708333
#> 13         2 irrigation   sprinkler  irrigation:sprinkler active  68  0.2833333
#> 14         2  extension      public      extension:public active  87  0.3625000
#> 15         2  extension cooperative extension:cooperative active  54  0.2250000
#> 16         2  extension        none        extension:none active  49  0.2041667
#> 17         2 irrigation     rainfed    irrigation:rainfed active 131  0.5458333
#> 18         2  soil_test          no          soil_test:no active  72  0.3000000
#> 19         2  soil_test         yes         soil_test:yes active 168  0.7000000
#> 20         2   adoption          no           adoption:no active 110  0.4583333
#>          mass  coordinate contribution         cos2 cos2_selected
#> 1  0.07500000  1.20348261 0.3036784966 0.6207301684    0.62270744
#> 2  0.05104167  1.40475874 0.2815797842 0.5062513552    0.51509339
#> 3  0.17500000 -0.51577826 0.1301479271 0.6207301684    0.62270744
#> 4  0.11458333  0.52506419 0.0883119338 0.2332781899    0.23365879
#> 5  0.13541667 -0.44428509 0.0747254825 0.2332781899    0.23365879
#> 6  0.09062500 -0.50383416 0.0643126451 0.1443454289    0.33753899
#> 7  0.05625000 -0.32690397 0.0168049045 0.0310256722    0.05311407
#> 8  0.13645833  0.20686987 0.0163255441 0.0514326926    0.05867929
#> 9  0.04270833 -0.33258218 0.0132063774 0.0227891813    0.53403060
#> 10 0.07083333 -0.19800122 0.0077633034 0.0154994472    0.26864132
#> 11 0.05208333 -1.49405225 0.3801433848 0.5874189777    0.59310059
#> 12 0.04270833 -1.57524325 0.3465173405 0.5112414204    0.53403060
#> 13 0.07083333  0.80018750 0.1482990275 0.2531418752    0.26864132
#> 14 0.09062500  0.58288437 0.1006769224 0.1931935562    0.33753899
#> 15 0.05625000  0.27583012 0.0139933919 0.0220883965    0.05311407
#> 16 0.05104167  0.18564992 0.0057521667 0.0088420351    0.51509339
#> 17 0.13645833  0.07765056 0.0026903347 0.0072465944    0.05867929
#> 18 0.07500000 -0.06792382 0.0011314166 0.0019772764    0.62270744
#> 19 0.17500000  0.02911021 0.0004848928 0.0019772764    0.62270744
#> 20 0.11458333  0.02120861 0.0001685245 0.0003806044    0.23365879
#>    distance2_full mean_coordinate      v_test sparse above_average
#> 1       2.3333333      0.71978576  12.1800866  FALSE          TRUE
#> 2       3.8979592      0.84016614  10.9997306  FALSE          TRUE
#> 3       0.4285714     -0.30847961 -12.1800866  FALSE          TRUE
#> 4       1.1818182      0.31403339   7.4668258  FALSE         FALSE
#> 5       0.8461538     -0.26572056  -7.4668258  FALSE         FALSE
#> 6       1.7586207     -0.30133601  -5.8735473  FALSE         FALSE
#> 7       3.4444444     -0.19551659  -2.7230747  FALSE         FALSE
#> 8       0.8320611      0.12372591   3.5060538  FALSE         FALSE
#> 9       4.8536585     -0.19891265  -2.3337983  FALSE         FALSE
#> 10      2.5294118     -0.11842170  -1.9246734  FALSE         FALSE
#> 11      3.8000000     -0.82624194 -11.8487609  FALSE          TRUE
#> 12      4.8536585     -0.87114225 -11.0538093  FALSE          TRUE
#> 13      2.5294118      0.44252032   7.7782330  FALSE          TRUE
#> 14      1.7586207      0.32234717   6.7950909  FALSE          TRUE
#> 15      3.4444444      0.15253979   2.2976350  FALSE         FALSE
#> 16      3.8979592      0.10266826   1.4537009  FALSE         FALSE
#> 17      0.8320611      0.04294237   1.3160304  FALSE         FALSE
#> 18      2.3333333     -0.03756328  -0.6874366  FALSE         FALSE
#> 19      0.4285714      0.01609855   0.6874366  FALSE         FALSE
#> 20      1.1818182      0.01172880   0.3016031  FALSE         FALSE
#> 
#> $rankings$variables
#>   dimension   variable   role active_categories contribution         eta2
#> 1         1  soil_test active                 2 0.4338264238 0.6207301684
#> 2         1  extension active                 4 0.3658409350 0.5234547569
#> 3         1   adoption active                 2 0.1630374163 0.2332781899
#> 4         1 irrigation active                 3 0.0372952250 0.0533629812
#> 5         2  extension active                 4 0.5005658658 0.6123562096
#> 6         2 irrigation active                 3 0.4975067027 0.6086138499
#> 7         2  soil_test active                 2 0.0016163094 0.0019772764
#> 8         2   adoption active                 2 0.0003111221 0.0003806044
#>   category_count_reference above_average
#> 1                0.1818182          TRUE
#> 2                0.3636364          TRUE
#> 3                0.1818182         FALSE
#> 4                0.2727273         FALSE
#> 5                0.3636364          TRUE
#> 6                0.2727273          TRUE
#> 7                0.1818182         FALSE
#> 8                0.1818182         FALSE
#> 
#> $rankings$eta2
#>   dimension   variable   role active_categories contribution         eta2
#> 1         1  soil_test active                 2 0.4338264238 0.6207301684
#> 2         1  extension active                 4 0.3658409350 0.5234547569
#> 3         1   adoption active                 2 0.1630374163 0.2332781899
#> 4         1 irrigation active                 3 0.0372952250 0.0533629812
#> 5         2  extension active                 4 0.5005658658 0.6123562096
#> 6         2 irrigation active                 3 0.4975067027 0.6086138499
#> 7         2  soil_test active                 2 0.0016163094 0.0019772764
#> 8         2   adoption active                 2 0.0003111221 0.0003806044
#>   category_count_reference above_average
#> 1                0.1818182          TRUE
#> 2                0.3636364          TRUE
#> 3                0.1818182         FALSE
#> 4                0.2727273         FALSE
#> 5                0.3636364          TRUE
#> 6                0.2727273          TRUE
#> 7                0.1818182         FALSE
#> 8                0.1818182         FALSE
#> 
#> $rankings$v_test
#>    dimension   variable    category                 label   role   n proportion
#> 1          1  soil_test          no          soil_test:no active  72  0.3000000
#> 2          1  soil_test         yes         soil_test:yes active 168  0.7000000
#> 3          1  extension        none        extension:none active  49  0.2041667
#> 4          1   adoption          no           adoption:no active 110  0.4583333
#> 5          1   adoption         yes          adoption:yes active 130  0.5416667
#> 6          1  extension      public      extension:public active  87  0.3625000
#> 7          1 irrigation     rainfed    irrigation:rainfed active 131  0.5458333
#> 8          1  extension cooperative extension:cooperative active  54  0.2250000
#> 9          1 irrigation        drip       irrigation:drip active  41  0.1708333
#> 10         1 irrigation   sprinkler  irrigation:sprinkler active  68  0.2833333
#> 11         2  extension     private     extension:private active  50  0.2083333
#> 12         2 irrigation        drip       irrigation:drip active  41  0.1708333
#> 13         2 irrigation   sprinkler  irrigation:sprinkler active  68  0.2833333
#> 14         2  extension      public      extension:public active  87  0.3625000
#> 15         2  extension cooperative extension:cooperative active  54  0.2250000
#> 16         2  extension        none        extension:none active  49  0.2041667
#> 17         2 irrigation     rainfed    irrigation:rainfed active 131  0.5458333
#> 18         2  soil_test          no          soil_test:no active  72  0.3000000
#> 19         2  soil_test         yes         soil_test:yes active 168  0.7000000
#> 20         2   adoption         yes          adoption:yes active 130  0.5416667
#>          mass  coordinate contribution         cos2 cos2_selected
#> 1  0.07500000  1.20348261 0.3036784966 0.6207301684    0.62270744
#> 2  0.17500000 -0.51577826 0.1301479271 0.6207301684    0.62270744
#> 3  0.05104167  1.40475874 0.2815797842 0.5062513552    0.51509339
#> 4  0.11458333  0.52506419 0.0883119338 0.2332781899    0.23365879
#> 5  0.13541667 -0.44428509 0.0747254825 0.2332781899    0.23365879
#> 6  0.09062500 -0.50383416 0.0643126451 0.1443454289    0.33753899
#> 7  0.13645833  0.20686987 0.0163255441 0.0514326926    0.05867929
#> 8  0.05625000 -0.32690397 0.0168049045 0.0310256722    0.05311407
#> 9  0.04270833 -0.33258218 0.0132063774 0.0227891813    0.53403060
#> 10 0.07083333 -0.19800122 0.0077633034 0.0154994472    0.26864132
#> 11 0.05208333 -1.49405225 0.3801433848 0.5874189777    0.59310059
#> 12 0.04270833 -1.57524325 0.3465173405 0.5112414204    0.53403060
#> 13 0.07083333  0.80018750 0.1482990275 0.2531418752    0.26864132
#> 14 0.09062500  0.58288437 0.1006769224 0.1931935562    0.33753899
#> 15 0.05625000  0.27583012 0.0139933919 0.0220883965    0.05311407
#> 16 0.05104167  0.18564992 0.0057521667 0.0088420351    0.51509339
#> 17 0.13645833  0.07765056 0.0026903347 0.0072465944    0.05867929
#> 18 0.07500000 -0.06792382 0.0011314166 0.0019772764    0.62270744
#> 19 0.17500000  0.02911021 0.0004848928 0.0019772764    0.62270744
#> 20 0.13541667 -0.01794575 0.0001425976 0.0003806044    0.23365879
#>    distance2_full mean_coordinate      v_test sparse above_average
#> 1       2.3333333     0.719785759  12.1800866  FALSE          TRUE
#> 2       0.4285714    -0.308479611 -12.1800866  FALSE          TRUE
#> 3       3.8979592     0.840166138  10.9997306  FALSE          TRUE
#> 4       1.1818182     0.314033394   7.4668258  FALSE         FALSE
#> 5       0.8461538    -0.265720564  -7.4668258  FALSE         FALSE
#> 6       1.7586207    -0.301336013  -5.8735473  FALSE         FALSE
#> 7       0.8320611     0.123725912   3.5060538  FALSE         FALSE
#> 8       3.4444444    -0.195516594  -2.7230747  FALSE         FALSE
#> 9       4.8536585    -0.198912649  -2.3337983  FALSE         FALSE
#> 10      2.5294118    -0.118421703  -1.9246734  FALSE         FALSE
#> 11      3.8000000    -0.826241941 -11.8487609  FALSE          TRUE
#> 12      4.8536585    -0.871142251 -11.0538093  FALSE          TRUE
#> 13      2.5294118     0.442520318   7.7782330  FALSE          TRUE
#> 14      1.7586207     0.322347168   6.7950909  FALSE          TRUE
#> 15      3.4444444     0.152539788   2.2976350  FALSE         FALSE
#> 16      3.8979592     0.102668263   1.4537009  FALSE         FALSE
#> 17      0.8320611     0.042942372   1.3160304  FALSE         FALSE
#> 18      2.3333333    -0.037563283  -0.6874366  FALSE         FALSE
#> 19      0.4285714     0.016098550   0.6874366  FALSE         FALSE
#> 20      0.8461538    -0.009924371  -0.3016031  FALSE         FALSE
#> 
#> $rankings$individuals
#>    dimension individual        mass coordinate contribution      cos2
#> 1          1          2 0.004166667   1.396194   0.02270668 0.9456970
#> 2          1         13 0.004166667   1.396194   0.02270668 0.9456970
#> 3          1         18 0.004166667   1.396194   0.02270668 0.9456970
#> 4          1         28 0.004166667   1.396194   0.02270668 0.9456970
#> 5          1         48 0.004166667   1.396194   0.02270668 0.9456970
#> 6          1         72 0.004166667   1.396194   0.02270668 0.9456970
#> 7          1         85 0.004166667   1.396194   0.02270668 0.9456970
#> 8          1        135 0.004166667   1.396194   0.02270668 0.9456970
#> 9          1        159 0.004166667   1.396194   0.02270668 0.9456970
#> 10         1        204 0.004166667   1.396194   0.02270668 0.9456970
#> 11         2        117 0.004166667  -1.426332   0.02771706 0.6877032
#> 12         2        153 0.004166667  -1.408632   0.02703341 0.6522392
#> 13         2         27 0.004166667  -1.382467   0.02603845 0.7700000
#> 14         2         35 0.004166667  -1.382467   0.02603845 0.7700000
#> 15         2         63 0.004166667  -1.382467   0.02603845 0.7700000
#> 16         2         98 0.004166667  -1.382467   0.02603845 0.7700000
#> 17         2        139 0.004166667  -1.382467   0.02603845 0.7700000
#> 18         2        155 0.004166667  -1.382467   0.02603845 0.7700000
#> 19         2        161 0.004166667  -1.382467   0.02603845 0.7700000
#> 20         2        171 0.004166667  -1.382467   0.02603845 0.7700000
#>    cos2_selected above_average distance2_full distance_selected atypical
#> 1      0.9503476          TRUE       2.061293          1.399623    FALSE
#> 2      0.9503476          TRUE       2.061293          1.399623    FALSE
#> 3      0.9503476          TRUE       2.061293          1.399623    FALSE
#> 4      0.9503476          TRUE       2.061293          1.399623    FALSE
#> 5      0.9503476          TRUE       2.061293          1.399623    FALSE
#> 6      0.9503476          TRUE       2.061293          1.399623    FALSE
#> 7      0.9503476          TRUE       2.061293          1.399623    FALSE
#> 8      0.9503476          TRUE       2.061293          1.399623    FALSE
#> 9      0.9503476          TRUE       2.061293          1.399623    FALSE
#> 10     0.9503476          TRUE       2.061293          1.399623    FALSE
#> 11     0.6923231          TRUE       2.958286          1.431115    FALSE
#> 12     0.7418396          TRUE       3.042203          1.502274    FALSE
#> 13     0.9158838          TRUE       2.482096          1.507750    FALSE
#> 14     0.9158838          TRUE       2.482096          1.507750    FALSE
#> 15     0.9158838          TRUE       2.482096          1.507750    FALSE
#> 16     0.9158838          TRUE       2.482096          1.507750    FALSE
#> 17     0.9158838          TRUE       2.482096          1.507750    FALSE
#> 18     0.9158838          TRUE       2.482096          1.507750    FALSE
#> 19     0.9158838          TRUE       2.482096          1.507750    FALSE
#> 20     0.9158838          TRUE       2.482096          1.507750    FALSE
#> 
#> 
#> $metadata
#> $metadata$method
#> [1] "indicator"
#> 
#> $metadata$weight_type
#> [1] "equal"
#> 
#> $metadata$design_inference
#> [1] FALSE
#> 
#> $metadata$effective_n
#> [1] 240
#> 
#> $metadata$v_test_available
#> [1] TRUE
#> 
#> $metadata$v_test_definition
#> [1] "descriptive random-group standardized mean, not a calibrated p-value"
#> 
#> $metadata$category_cos2
#> [1] "full indicator/specific cloud"
#> 
#> $metadata$individual_contribution
#> [1] "ordinary MCA"
#> 
#> $metadata$eta2
#> [1] "weighted score variance explained by all levels, including passive levels"
#> 
#> $metadata$sparse_prop
#> [1] 0.01
#> 
#> $metadata$sparse_n
#> [1] 5
#> 
#> $metadata$outlier_prob
#> [1] 0.975
#> 
#> $metadata$outlier_cutoff
#> [1] 1.50775
#> 
#> $metadata$outlier_definition
#> [1] "unweighted empirical quantile of centered selected-axis distances; no automatic exclusion"
#> 
#> $metadata$engine
#> [1] "ca::mjca"
#> 
#> $metadata$axes
#> [1] 1 2
#> 
#> $metadata$top_n
#> [1] 10
#> 
#> $metadata$min_contribution
#> NULL
#> 
#> $metadata$min_cos2
#> NULL
#> 
#> $metadata$exclude_sparse
#> [1] FALSE
#> 
#> $metadata$design_present
#> [1] FALSE
#> 
#> $metadata$inertia_type
#> [1] "indicator"
#> 
#> 
#> attr(,"class")
#> [1] "agri_mca_diagnostics" "list"
```

If the substantive story changes radically when one reasonable variable
is removed, the original axis interpretation may be fragile.

## 28. Rare categories can dominate visually

A rare category has low mass. If its profile is unusual, it may lie far
from the origin and attract attention on the map.

Before interpreting it:

- inspect its frequency;
- inspect contribution;
- inspect cos2;
- inspect bootstrap stability;
- verify that the category is not a coding artifact.

Do not automatically collapse it. A rare irrigation technology may be
substantively important even if its coordinates are unstable.

## 29. MCA and typology are separate analytical steps

MCA creates a factor space.
[`form_typology()`](https://wep69.github.io/agriFormFlow/reference/form_typology.md)
can subsequently cluster respondents in selected dimensions. That does
not mean that MCA necessarily implies discrete farmer types.

Clustering adds new decisions: number of dimensions, number of clusters,
algorithm, and stability. These are developed in
`v10-farmer-typologies.Rmd`.

## 30. Complete MCA workflow

``` r

library(agriFormFlow)
data(farmer_adoption)

vars <- c(
  "region", "farm_size", "extension",
  "adoption", "soil_test", "irrigation"
)

# 1. Audit and plan.
form_audit(farmer_adoption)
form_plan(farmer_adoption, variables = vars, goal = "dimension")

# 2. Fit adjusted MCA.
m <- mca_fit(
  farmer_adoption,
  active = vars,
  method = "adjusted",
  nd = 3
)

# 3. Diagnose dimensions and categories.
diag <- mca_diagnostics(m, axes = 1:2)
desc <- mca_dimdesc(m, axes = 1:2, top = 8)

# 4. Plot only after diagnostics.
print(diag)
print(desc)
print(autoplot_form(m))

# 5. Assess structure and stability.
perm <- mca_permute(
  farmer_adoption,
  active = vars,
  method = "indicator",
  B = 999,
  seed = 260822
)

stab <- mca_stability(
  farmer_adoption,
  active = vars,
  method = "indicator",
  B = 999,
  seed = 260822
)

print(perm)
print(stab)
```

## 31. Common mistakes

### 31.1 Treating MCA as PCA on category codes

MCA uses indicator/categorical geometry. Arbitrary integer coding is not
equivalent.

### 31.2 Calling raw inertia “variance explained” without qualification

MCA coding changes the inertia baseline. State the variant and
method-specific summary.

### 31.3 Naming dimensions from one visually striking category

Use contributions, cos2, and
[`mca_dimdesc()`](https://wep69.github.io/agriFormFlow/reference/mca_dimdesc.md).

### 31.4 Interpreting all category proximity as direct association

Map scaling and geometric relationships matter.

### 31.5 Ignoring rare-category instability

Check frequency and bootstrap results.

### 31.6 Making a contextual variable active simply because it is available

Active variables define respondent distances. Variable selection is part
of the scientific model.

### 31.7 Treating a significant permutation result as validation of every coordinate

Global dimension evidence and local stability are separate.

### 31.8 Using a typology as if MCA automatically revealed natural classes

Clustering is a distinct modeling step.

## 32. Reporting checklist

For a reproducible MCA report, document:

active variables and category coding;

ordered variables and whether ordinary or ordered MCA was used;

missing/passive category strategy;

supplementary variables;

MCA variant (`indicator`, `adjusted`, etc.);

backend;

number of dimensions retained;

method-specific inertia/eigen summaries;

strongest contributors to interpreted axes;

cos2/representation criteria;

dimension-description procedure;

permutation count and seed, if used;

bootstrap count, seed, and backend, if used;

caveats for rare categories;

no causal language from geometric position alone.

## 33. Function-selection guide

| Need | Function | Role |
|----|----|----|
| fit standard MCA | [`mca_fit()`](https://wep69.github.io/agriFormFlow/reference/mca_fit.md) | indicator/adjusted/Burt/JCA/specific variants |
| diagnose categories | [`mca_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/mca_diagnostics.md) | contribution and cos2 |
| describe dimensions | [`mca_dimdesc()`](https://wep69.github.io/agriFormFlow/reference/mca_dimdesc.md) | auditable variable/category axis description |
| plot categories | [`autoplot_form()`](https://wep69.github.io/agriFormFlow/reference/autoplot_form.md) | map |
| project context | `mca_fit(..., supplementary=)` | supplementary variables |
| test dimension structure | [`mca_permute()`](https://wep69.github.io/agriFormFlow/reference/mca_permute.md) | permutation evidence |
| assess coordinate stability | [`mca_stability()`](https://wep69.github.io/agriFormFlow/reference/mca_stability.md) | bootstrap summary/regions |
| honor category order | [`mca_ordered()`](https://wep69.github.io/agriFormFlow/reference/mca_ordered.md) | ordered MCA |
| assess predefined groups | [`mca_between()`](https://wep69.github.io/agriFormFlow/reference/mca_between.md) | between-class MCA |
| build exploratory groups | [`form_typology()`](https://wep69.github.io/agriFormFlow/reference/form_typology.md) | clustering after factor-space construction |

## 34. Axis-labeling exercise

Suppose Dimension 1 has strong positive contributions from
`soil_test=yes`, `extension=public`, and `adoption=yes`, and strong
negative contributions from `soil_test=no`, `extension=none`, and
`adoption=no`. Three candidate labels are proposed:

1.  “Modern farmers”;
2.  “Technical-support and management-adoption gradient”;
3.  “Extension causes adoption.”

The second is the most defensible because it describes the observed
response configuration without adding an unmeasured value judgment or a
causal mechanism. The first introduces a broad normative concept that
was not measured. The third confuses geometric association with
causality.

A good MCA axis label is therefore **descriptive, compact, and traceable
to several high-contribution categories**.

## 35. Contribution baseline exercise

If an MCA contains 20 active categories, an equal-contribution benchmark
is roughly `1/20 = 0.05` on an axis. A category contributing 0.12 is
above that simple benchmark. This does not create a significance test,
but it helps readers understand why some categories are emphasized in
interpretation.

The number of categories matters: a fixed contribution threshold cannot
be transported mechanically from one MCA to another with very different
category counts.

## 36. Supplementary-variable interpretation exercise

If region is supplementary and the Coastal barycentre lies near the
positive side of a management axis, it is appropriate to say that
Coastal respondents are **projected toward** that response profile. It
is not appropriate to claim that region defined the dimension, because
supplementary variables did not contribute to the active geometry.

This wording distinction should appear in manuscripts: active variables
define the factor space; supplementary variables help describe it.

## 37. Stability decision exercise

Imagine a category has high contribution and high cos2 but a wide
bootstrap region. The category is important in the observed sample, but
its exact position is unstable under resampling. A cautious report can
retain the category as axis-defining while avoiding fine claims about
its exact proximity to other categories.

Conversely, a category with narrow bootstrap spread but low contribution
may be stably located without being central to the axis interpretation.
Contribution, representation quality, and stability answer different
questions and should not be collapsed into one “importance” label.

## 38. Variable-block imbalance exercise

Imagine an adoption questionnaire with eight nearly redundant
extension-access items but only one irrigation item and one market item.
Ordinary MCA gives every active variable a role in defining respondent
distance. The large extension block can therefore dominate the geometry
even if the scientific question intended balanced thematic
representation.

Possible responses include selecting a nonredundant subset, treating
some variables as supplementary, or using a block-oriented method such
as MFA when mixed or grouped structures justify it. The solution is not
to reinterpret a dominated MCA after the fact.

## 39. Reporting dimension retention

There is no universal rule that the first two MCA dimensions are
sufficient merely because they can be plotted. Retain dimensions
according to eigen/inertia structure, interpretability, stability, and
the downstream purpose. If a typology uses dimensions 1:4 while a figure
displays only 1:2, say so explicitly.

## 40. Final perspective

MCA is most informative when it is treated as a structured workflow
rather than a map-making procedure. The active variables define the
geometry; the chosen MCA variant defines the inertia convention;
contributions identify axis-defining categories; cos2 determines whether
those categories are adequately represented; dimension description makes
labels auditable; and resampling evaluates whether the story is stable.

The recommended sequence is:

**audit variables -\> choose active/supplementary roles -\> fit MCA -\>
inspect inertia -\> contribution -\> cos2 -\> dimension description -\>
map -\> permutation -\> bootstrap stability -\> substantive
interpretation.**

Continue to `v08-advanced-mca.Rmd` for JCA, specific MCA, passive
categories, subset CA, ordered MCA, and between-class MCA, methods that
solve specific questionnaire structures rather than merely adding
complexity.

### Metric uncertainty and declared resampling units

``` r

set.seed(42)
d <- data.frame(a=factor(sample(letters[1:3],200,TRUE)),
                b=factor(sample(c("m","n"),200,TRUE)),
                c=factor(sample(c("p","q","r"),200,TRUE)))
f <- mca_fit(d,method="indicator",nd=2)
b <- form_boot_metrics(f,B=999,seed=42,top_n=5)
subset(b$summary,metric %in% c("contribution","eta2","v_test"))
subset(b$summary,cloud=="spectrum")
```

For equal-weight independent clusters, pass `strata` and `psu` vectors
in exactly the stored fitted respondent order. The algorithm draws the
same number of units within each stratum, with replacement, preserving
complete clusters. This is not replicate-weight inference for a complex
survey. Weighted and attached survey designs are rejected. Use an
installed package and `workers=2` for optional PSOCK processing; each
replicate has its own RNG stream. Near-tied axes and low axis alignment
suppress signed v-test summaries, not ordered eigenvalue summaries.
Individual respondent identities are not ranked across row resamples.

**Em português.** O bootstrap por conglomerados sem pesos pressupõe
unidades independentes e reamostragem com reposição. Não substitui a
inferência com pesos replicados, correção para população finita ou
probabilidades desiguais. Consulte a proporção de réplicas válidas por
métrica, inclusive para os valores-teste.

### Publication graphics in English and Portuguese

The
[`form_plot_mca()`](https://wep69.github.io/agriFormFlow/reference/form_plot_mca.md)
interface uses stored MCA diagnostics and distinguishes category
coordinates, respondent scores and eta-squared associations. The scree
panel can show the full indicator and Burt spectra alongside the
Benzécri and Greenacre adjustments when the ordinary unweighted geometry
is available. The adjusted percentages do not change the coordinates and
Greenacre’s cumulative percentage is not forced to reach 100%. Use pair
panels to inspect more than two axes without projecting the geometry
onto a perspective display. Rare categories are identified rather than
removed.

``` r

set.seed(721)
d <- data.frame(manejo=factor(sample(c("A","B","C"),240,TRUE)),
                irrigacao=factor(sample(c("Sim","Nao"),240,TRUE)),
                assistencia=factor(sample(c("Alta","Media","Baixa"),240,TRUE)))
f <- mca_fit(d,method="indicator",nd=3)
form_plot_mca(f,"scree",inertia="all",language="pt-BR")
form_plot_mca(f,"variables",language="pt-BR")
p <- form_plot_mca(f,"pairs",axes=1:3,top_n=6,language="pt-BR")
attr(p,"form_3d_assessment")
form_export_figure(p,"mca_pairs.svg")
b <- form_boot_metrics(f,B=999,nd=2,seed=27)
form_plot_mca(b,"uncertainty",metric="contribution",top_n=10)
form_plot_mca(b,"ranking",top_n=10)
```

Respondent labels are disabled by default, and group ellipses summarize
covariance dispersion rather than confidence in group means. Bootstrap
intervals condition on valid draws and refer to ordered eigenaxes; the
coordinate regions from
[`mca_stability()`](https://wep69.github.io/agriFormFlow/reference/mca_stability.md)
use its stored alignment instead. These graphics are not evidence of
calibrated coverage or causal effects. The visual examples are pending
local execution and inspection.

**Em português.** Os painéis de pares conservam escalas físicas iguais.
A razão de correlação não deve ser interpretada como coordenada
fatorial. O gráfico de frequência Top N utiliza o limite definido na
reamostragem, não um novo limite inferencial. As elipses de grupos
descrevem dispersão, não intervalos de confiança. A exportação reutiliza
[`form_export_figure()`](https://wep69.github.io/agriFormFlow/reference/form_export_figure.md).

### Full spectrum memory control

For ordinary unweighted MCA,
`mca_inertia(fit, storage = "sparse", max_mb = 512)` uses Matrix
indicators and the smaller row or column Gram matrix to obtain the full
spectrum. The Gram matrix is dense; this is not an unlimited-memory or
truncated eigensolver. `storage = "dense"` retains the direct SVD route
and `storage = "auto"` selects the sparse route for large matrices when
available. The budget is an allocation estimate, not measured peak
memory. The original MCA fitting backend remains unchanged.

Le Roux, Brigitte, and Henry Rouanet. 2005. *Geometric Data Analysis:
From Correspondence Analysis to Structured Data Analysis*. Springer.
<https://doi.org/10.1007/1-4020-2236-0>.

Le Roux, Brigitte, and Henry Rouanet. 2010. *Multiple Correspondence
Analysis*. Vol. 163. Quantitative Applications in the Social Sciences.
SAGE Publications. <https://doi.org/10.4135/9781412993906>.

Lê, Sébastien, Julie Josse, and François Husson. 2008. “FactoMineR: An r
Package for Multivariate Analysis.” *Journal of Statistical Software* 25
(1): 1–18. <https://doi.org/10.18637/jss.v025.i01>.

Nenadić, Oleg, and Michael Greenacre. 2007. “Correspondence Analysis in
r, with Two- and Three-Dimensional Graphics: The Ca Package.” *Journal
of Statistical Software* 20 (3): 1–13.
<https://doi.org/10.18637/jss.v020.i03>.

Robette, Nicolas. 2026. *GDAtools: Geometric Data Analysis*.
<https://doi.org/10.32614/CRAN.package.GDAtools>.
