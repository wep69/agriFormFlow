# Data Audit, Semantic Missingness, Sparse Categories, and Analysis Planning

## 1. Why audit before inference

A questionnaire can be perfectly imported and still be analytically
unsafe. Rare categories may create unstable expected counts, special
nonresponse codes may be mixed with substantive answers, a field may
contain dozens of accidental labels caused by inconsistent
capitalization, a later survey wave may change a response scale, or the
sampling design may make ordinary standard errors inappropriate.

These are not cosmetic problems. They alter the population, estimand,
geometry, or reference distribution used by the statistical procedure.
In categorical analysis, the shape of the table and the scale of the
variables determine what procedures are defensible ([Agresti
2018](#ref-agresti2018)). In CA/MCA, rare categories and coding choices
can materially influence inertia and coordinates ([Greenacre
2017](#ref-greenacre2017); [Le Roux and Rouanet
2010](#ref-lerouxRouanet2010)). In probability surveys, the design
rather than the raw row count defines inferential precision ([Lumley
2010](#ref-lumley2010)).

[`form_audit()`](https://wep69.github.io/agriFormFlow/reference/form_audit.md)
and
[`form_plan()`](https://wep69.github.io/agriFormFlow/reference/form_plan.md)
are therefore positioned before inference. They do not automatically
“fix” the dataset. They make potential problems visible and help the
analyst decide which scientific question can be addressed with the
available information.

## 2. Learning objectives

After this vignette, the reader should be able to:

1.  distinguish a data-quality flag from an instruction to delete data;
2.  diagnose rare categories, high-cardinality variables, missingness,
    and structural irregularities;
3.  preserve the difference among “don’t know,” “refused,” “not
    applicable,” and ordinary missingness;
4.  use passive categories when nonresponse should remain visible but
    should not define MCA geometry;
5.  use
    [`form_plan()`](https://wep69.github.io/agriFormFlow/reference/form_plan.md)
    to connect a scientific goal with a plausible analysis path;
6.  understand why sparse expected counts concern the null table, not
    merely observed sample size;
7.  use
    [`form_sparse_categories()`](https://wep69.github.io/agriFormFlow/reference/form_sparse_categories.md)
    without automatic semantic loss;
8.  recognize when survey design changes the planned inferential method;
9.  compare questionnaire schemas across waves before pooling data;
10. create a reproducible audit checkpoint for a report or project
    archive.

## 3. The audit workflow in one map

| Audit question | Function | What it should trigger |
|----|----|----|
| Are there rare or unusual levels? | [`form_audit()`](https://wep69.github.io/agriFormFlow/reference/form_audit.md) | inspect coding and expected counts |
| Are categories too sparse for the intended method? | [`form_sparse_categories()`](https://wep69.github.io/agriFormFlow/reference/form_sparse_categories.md) | flag first; collapse only with a declared mapping |
| Do special codes have different meanings? | [`form_missing()`](https://wep69.github.io/agriFormFlow/reference/form_missing.md) | preserve semantic reason or passive status |
| Which analysis route matches the goal? | [`form_plan()`](https://wep69.github.io/agriFormFlow/reference/form_plan.md) | association, dimension reduction, typology, or exploration |
| Does sampling design matter? | [`form_design()`](https://wep69.github.io/agriFormFlow/reference/form_design.md) + [`form_plan()`](https://wep69.github.io/agriFormFlow/reference/form_plan.md) | design-aware summaries/tests |
| Did the questionnaire change between waves? | [`form_schema_diff()`](https://wep69.github.io/agriFormFlow/reference/form_schema_diff.md) | explicit harmonization decision |

A successful audit does not mean that every warning disappears. It means
that every consequential irregularity has been understood and either
retained, transformed, or excluded for a documented reason.

## 4. Audit a questionnaire with semantic nonresponse

The `missing_questionnaire` dataset deliberately contains codes such as
`DK`, `NAP`, and `REF`.

``` r

data(missing_questionnaire)
str(missing_questionnaire)
#> 'data.frame':    180 obs. of  5 variables:
#>  $ region         : Factor w/ 3 levels "A","B","C": 2 2 2 3 3 2 1 1 2 2 ...
#>  $ soil_advice    : chr  "yes" "yes" "yes" "REF" ...
#>  $ irrigation_need: chr  "high" "low" "low" "moderate" ...
#>  $ credit_access  : chr  "no" "yes" "yes" "yes" ...
#>  $ climate_concern: chr  "high" "high" "high" "high" ...
head(missing_questionnaire)
#>   region soil_advice irrigation_need credit_access climate_concern
#> 1      B         yes            high            no            high
#> 2      B         yes             low           yes            high
#> 3      B         yes             low           yes            high
#> 4      C         REF        moderate           yes            high
#> 5      C         yes        moderate           yes             low
#> 6      B         yes        moderate            no        moderate
```

The five fields represent region and four questionnaire items. Their
special codes mean different things conceptually:

- `DK`: respondent does not know;
- `NAP`: question is not applicable;
- `REF`: respondent refused to answer.

Run the audit before recoding them.

``` r

raw_audit <- form_audit(
  missing_questionnaire,
  rare_threshold = 0.08
)
raw_audit
#> agriFormFlow data audit
#>  Rows: 180 | Variables: 5 | Duplicate rows: 38
#>         variable    type n_nonmissing missing_n missing_pct unique_n
#>           region nominal          180         0           0        3
#>      soil_advice nominal          180         0           0        5
#>  irrigation_need nominal          180         0           0        5
#>    credit_access nominal          180         0           0        4
#>  climate_concern nominal          180         0           0        4
#>  protected_n unlabelled_na_n
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#> 
#> Rare categories:
#>         variable category proportion
#>      soil_advice      NAP 0.06666667
#>      soil_advice      REF 0.03333333
#>  irrigation_need      NAP 0.07777778
#>    credit_access       DK 0.07777778
#>    credit_access      REF 0.05555556
```

Inspect the variable-level summary:

``` r

raw_audit$variables
#>                        variable    type n_nonmissing missing_n missing_pct
#> region                   region nominal          180         0           0
#> soil_advice         soil_advice nominal          180         0           0
#> irrigation_need irrigation_need nominal          180         0           0
#> credit_access     credit_access nominal          180         0           0
#> climate_concern climate_concern nominal          180         0           0
#>                 unique_n protected_n unlabelled_na_n
#> region                 3           0               0
#> soil_advice            5           0               0
#> irrigation_need        5           0               0
#> credit_access          4           0               0
#> climate_concern        4           0               0
```

The output should be read diagnostically. A category appearing in fewer
than 8% of records may be rare relative to the chosen threshold, but
rarity is not evidence of error. In an agronomic survey, a rare
irrigation technology, niche production system, or emerging conservation
practice may be scientifically important precisely because it is
uncommon.

## 5. Semantic missingness: three blanks can mean three different things

Suppose three farmers have no recorded value for “credit access”:

1.  the first farmer refused to answer;
2.  the second was never asked because the questionnaire branch did not
    apply;
3.  the third response was accidentally left blank.

Treating all three as a single undifferentiated `NA` discards
information about the instrument and data-collection process.

Define the known code semantics explicitly:

``` r

rules <- list(
  soil_advice = list(
    dont_know = "DK",
    not_applicable = "NAP",
    refused = "REF"
  ),
  irrigation_need = list(
    dont_know = "DK",
    not_applicable = "NAP"
  ),
  credit_access = list(
    dont_know = "DK",
    refused = "REF"
  ),
  climate_concern = list(
    dont_know = "DK"
  )
)
```

Use the metadata strategy when the analytical values should become
missing but the reason should be retained in metadata.

``` r

f_meta <- form_missing(
  missing_questionnaire,
  rules,
  strategy = "metadata"
)

f_meta
#> $data
#>     region soil_advice irrigation_need credit_access climate_concern
#> 1        B         yes            high            no            high
#> 2        B         yes             low           yes            high
#> 3        B         yes             low           yes            high
#> 4        C        <NA>        moderate           yes            high
#> 5        C         yes        moderate           yes             low
#> 6        B         yes        moderate            no        moderate
#> 7        A         yes            high           yes        moderate
#> 8        A          no             low          <NA>        moderate
#> 9        B         yes        moderate           yes            high
#> 10       B          no             low            no        moderate
#> 11       A         yes             low            no        moderate
#> 12       B         yes            <NA>           yes             low
#> 13       C         yes        moderate           yes            <NA>
#> 14       A         yes            <NA>           yes        moderate
#> 15       B          no            high           yes            high
#> 16       C        <NA>        moderate           yes            high
#> 17       C        <NA>             low           yes            high
#> 18       C         yes             low            no        moderate
#> 19       A         yes            high            no             low
#> 20       B        <NA>            <NA>            no            high
#> 21       B        <NA>        moderate            no        moderate
#> 22       B         yes             low           yes            high
#> 23       C         yes            high            no            high
#> 24       C          no             low            no            high
#> 25       C          no        moderate           yes            high
#> 26       A         yes        moderate            no             low
#> 27       C          no            <NA>           yes            high
#> 28       C          no            high            no            high
#> 29       C        <NA>        moderate            no        moderate
#> 30       B         yes             low           yes        moderate
#> 31       B         yes        moderate           yes            high
#> 32       A         yes        moderate          <NA>             low
#> 33       A          no             low            no            high
#> 34       C          no            high            no            high
#> 35       C          no             low            no            high
#> 36       A         yes            high           yes             low
#> 37       C        <NA>        moderate          <NA>            <NA>
#> 38       C         yes        moderate           yes            high
#> 39       A         yes             low            no            high
#> 40       A          no            <NA>           yes        moderate
#> 41       B         yes            high            no            high
#> 42       B         yes            <NA>           yes            high
#> 43       B        <NA>             low          <NA>            high
#> 44       B         yes            high           yes             low
#> 45       C         yes            <NA>            no            high
#> 46       C         yes            <NA>           yes            <NA>
#> 47       B          no             low            no            high
#> 48       A         yes            high           yes        moderate
#> 49       A          no        moderate          <NA>        moderate
#> 50       B         yes        moderate          <NA>             low
#> 51       B        <NA>        moderate           yes             low
#> 52       C         yes        moderate            no            <NA>
#> 53       A         yes        moderate           yes            high
#> 54       A         yes             low            no            high
#> 55       C         yes        moderate            no            high
#> 56       C         yes            high           yes            high
#> 57       C         yes            high            no            <NA>
#> 58       A        <NA>        moderate            no            high
#> 59       B         yes        moderate           yes             low
#> 60       C         yes            high            no             low
#> 61       B         yes        moderate            no            <NA>
#> 62       C         yes            high           yes            high
#> 63       C          no             low           yes            high
#> 64       A          no            high            no            high
#> 65       C          no        moderate            no            high
#> 66       A          no            <NA>            no            high
#> 67       A          no             low          <NA>        moderate
#> 68       C        <NA>             low           yes        moderate
#> 69       A        <NA>             low           yes        moderate
#> 70       A         yes        moderate           yes            high
#> 71       C        <NA>            high            no        moderate
#> 72       C          no             low           yes            <NA>
#> 73       C          no        moderate           yes        moderate
#> 74       C         yes        moderate            no             low
#> 75       A         yes            high            no            high
#> 76       B          no        moderate          <NA>            <NA>
#> 77       B         yes        moderate            no            high
#> 78       B        <NA>        moderate           yes            <NA>
#> 79       B         yes            <NA>           yes            high
#> 80       B        <NA>            <NA>            no             low
#> 81       C         yes             low           yes            high
#> 82       C          no        moderate           yes            high
#> 83       C         yes        moderate            no        moderate
#> 84       A         yes            high           yes             low
#> 85       A        <NA>             low          <NA>            high
#> 86       A        <NA>        moderate           yes            high
#> 87       C          no            high            no        moderate
#> 88       B          no        moderate           yes        moderate
#> 89       A         yes             low            no        moderate
#> 90       A         yes             low            no            high
#> 91       B         yes             low           yes            high
#> 92       A        <NA>             low            no             low
#> 93       A          no            high            no            <NA>
#> 94       A         yes            high            no        moderate
#> 95       C         yes            high            no             low
#> 96       C         yes            high           yes            high
#> 97       C          no        moderate          <NA>        moderate
#> 98       B         yes            high           yes            high
#> 99       A        <NA>        moderate            no            <NA>
#> 100      B         yes        moderate           yes            high
#> 101      A         yes        moderate           yes        moderate
#> 102      A          no        moderate            no            high
#> 103      C         yes            <NA>           yes        moderate
#> 104      B         yes             low          <NA>        moderate
#> 105      A         yes        moderate            no            <NA>
#> 106      A        <NA>             low           yes            high
#> 107      A          no             low           yes             low
#> 108      B          no        moderate          <NA>             low
#> 109      A          no            <NA>            no            high
#> 110      A         yes        moderate           yes             low
#> 111      A          no        moderate            no             low
#> 112      A          no        moderate            no        moderate
#> 113      C        <NA>        moderate            no            high
#> 114      A         yes            high          <NA>            high
#> 115      A         yes        moderate            no             low
#> 116      C        <NA>            high            no        moderate
#> 117      A         yes            high            no             low
#> 118      A         yes            <NA>            no            high
#> 119      A        <NA>             low           yes        moderate
#> 120      A         yes        moderate          <NA>        moderate
#> 121      A         yes            high            no            high
#> 122      B          no            high           yes            high
#> 123      A         yes            high           yes            <NA>
#> 124      B         yes            high            no        moderate
#> 125      A         yes            high           yes            high
#> 126      C         yes            <NA>           yes            <NA>
#> 127      B          no            high           yes            high
#> 128      C          no            high           yes            <NA>
#> 129      C         yes        moderate            no            <NA>
#> 130      B         yes        moderate            no            high
#> 131      C         yes            <NA>            no             low
#> 132      B          no            <NA>          <NA>        moderate
#> 133      A        <NA>            high          <NA>        moderate
#> 134      B         yes            high           yes        moderate
#> 135      C        <NA>            high          <NA>            high
#> 136      B         yes             low           yes            high
#> 137      B          no            <NA>            no             low
#> 138      A        <NA>             low            no            high
#> 139      C         yes            high          <NA>            high
#> 140      B         yes        moderate           yes        moderate
#> 141      B          no        moderate            no            high
#> 142      C         yes            <NA>           yes        moderate
#> 143      A          no             low           yes        moderate
#> 144      A          no            high            no        moderate
#> 145      B         yes            <NA>            no             low
#> 146      C        <NA>             low           yes             low
#> 147      C         yes            <NA>           yes            high
#> 148      B          no            <NA>           yes        moderate
#> 149      C          no            high            no            high
#> 150      A          no            high            no            high
#> 151      A        <NA>        moderate           yes        moderate
#> 152      C         yes            <NA>            no        moderate
#> 153      C         yes        moderate            no             low
#> 154      A          no        moderate            no            <NA>
#> 155      C        <NA>            <NA>           yes            high
#> 156      C        <NA>            <NA>            no             low
#> 157      C          no             low          <NA>            <NA>
#> 158      C          no            <NA>           yes        moderate
#> 159      B        <NA>             low            no        moderate
#> 160      A        <NA>        moderate           yes            high
#> 161      A         yes            <NA>           yes             low
#> 162      C        <NA>        moderate          <NA>            high
#> 163      B          no            high            no            <NA>
#> 164      A          no            <NA>           yes             low
#> 165      A          no        moderate            no            high
#> 166      B         yes        moderate            no            <NA>
#> 167      B        <NA>            <NA>           yes        moderate
#> 168      A         yes            <NA>            no            <NA>
#> 169      C         yes            high           yes             low
#> 170      B          no             low           yes            high
#> 171      C         yes            <NA>           yes             low
#> 172      A          no             low            no        moderate
#> 173      C         yes            <NA>           yes             low
#> 174      A          no            <NA>            no            high
#> 175      C         yes             low           yes            high
#> 176      A         yes             low          <NA>        moderate
#> 177      B          no             low          <NA>             low
#> 178      C         yes            high           yes            high
#> 179      B         yes             low          <NA>        moderate
#> 180      C         yes            high          <NA>        moderate
#> 
#> $dictionary
#>          variable question    type n_levels block unit
#> 1          region     <NA> nominal        3  <NA> <NA>
#> 2     soil_advice     <NA>  binary        2  <NA> <NA>
#> 3 irrigation_need     <NA> nominal        3  <NA> <NA>
#> 4   credit_access     <NA>  binary        2  <NA> <NA>
#> 5 climate_concern     <NA> nominal        3  <NA> <NA>
#> 
#> $design
#> NULL
#> 
#> $missing_map
#>     region soil_advice      irrigation_need  credit_access climate_concern
#> 1   NA     NA               NA               NA            NA             
#> 2   NA     NA               NA               NA            NA             
#> 3   NA     NA               NA               NA            NA             
#> 4   NA     "refused"        NA               NA            NA             
#> 5   NA     NA               NA               NA            NA             
#> 6   NA     NA               NA               NA            NA             
#> 7   NA     NA               NA               NA            NA             
#> 8   NA     NA               NA               "dont_know"   NA             
#> 9   NA     NA               NA               NA            NA             
#> 10  NA     NA               NA               NA            NA             
#> 11  NA     NA               NA               NA            NA             
#> 12  NA     NA               "not_applicable" NA            NA             
#> 13  NA     NA               NA               NA            "dont_know"    
#> 14  NA     NA               "not_applicable" NA            NA             
#> 15  NA     NA               NA               NA            NA             
#> 16  NA     "dont_know"      NA               NA            NA             
#> 17  NA     "dont_know"      NA               NA            NA             
#> 18  NA     NA               NA               NA            NA             
#> 19  NA     NA               NA               NA            NA             
#> 20  NA     "not_applicable" "not_applicable" NA            NA             
#> 21  NA     "refused"        NA               NA            NA             
#> 22  NA     NA               NA               NA            NA             
#> 23  NA     NA               NA               NA            NA             
#> 24  NA     NA               NA               NA            NA             
#> 25  NA     NA               NA               NA            NA             
#> 26  NA     NA               NA               NA            NA             
#> 27  NA     NA               "not_applicable" NA            NA             
#> 28  NA     NA               NA               NA            NA             
#> 29  NA     "refused"        NA               NA            NA             
#> 30  NA     NA               NA               NA            NA             
#> 31  NA     NA               NA               NA            NA             
#> 32  NA     NA               NA               "dont_know"   NA             
#> 33  NA     NA               NA               NA            NA             
#> 34  NA     NA               NA               NA            NA             
#> 35  NA     NA               NA               NA            NA             
#> 36  NA     NA               NA               NA            NA             
#> 37  NA     "dont_know"      NA               "refused"     "dont_know"    
#> 38  NA     NA               NA               NA            NA             
#> 39  NA     NA               NA               NA            NA             
#> 40  NA     NA               "dont_know"      NA            NA             
#> 41  NA     NA               NA               NA            NA             
#> 42  NA     NA               "dont_know"      NA            NA             
#> 43  NA     "not_applicable" NA               "refused"     NA             
#> 44  NA     NA               NA               NA            NA             
#> 45  NA     NA               "not_applicable" NA            NA             
#> 46  NA     NA               "dont_know"      NA            "dont_know"    
#> 47  NA     NA               NA               NA            NA             
#> 48  NA     NA               NA               NA            NA             
#> 49  NA     NA               NA               "dont_know"   NA             
#> 50  NA     NA               NA               "refused"     NA             
#> 51  NA     "not_applicable" NA               NA            NA             
#> 52  NA     NA               NA               NA            "dont_know"    
#> 53  NA     NA               NA               NA            NA             
#> 54  NA     NA               NA               NA            NA             
#> 55  NA     NA               NA               NA            NA             
#> 56  NA     NA               NA               NA            NA             
#> 57  NA     NA               NA               NA            "dont_know"    
#> 58  NA     "dont_know"      NA               NA            NA             
#> 59  NA     NA               NA               NA            NA             
#> 60  NA     NA               NA               NA            NA             
#> 61  NA     NA               NA               NA            "dont_know"    
#> 62  NA     NA               NA               NA            NA             
#> 63  NA     NA               NA               NA            NA             
#> 64  NA     NA               NA               NA            NA             
#> 65  NA     NA               NA               NA            NA             
#> 66  NA     NA               "not_applicable" NA            NA             
#> 67  NA     NA               NA               "dont_know"   NA             
#> 68  NA     "not_applicable" NA               NA            NA             
#> 69  NA     "not_applicable" NA               NA            NA             
#> 70  NA     NA               NA               NA            NA             
#> 71  NA     "dont_know"      NA               NA            NA             
#> 72  NA     NA               NA               NA            "dont_know"    
#> 73  NA     NA               NA               NA            NA             
#> 74  NA     NA               NA               NA            NA             
#> 75  NA     NA               NA               NA            NA             
#> 76  NA     NA               NA               "dont_know"   "dont_know"    
#> 77  NA     NA               NA               NA            NA             
#> 78  NA     "not_applicable" NA               NA            "dont_know"    
#> 79  NA     NA               "not_applicable" NA            NA             
#> 80  NA     "dont_know"      "dont_know"      NA            NA             
#> 81  NA     NA               NA               NA            NA             
#> 82  NA     NA               NA               NA            NA             
#> 83  NA     NA               NA               NA            NA             
#> 84  NA     NA               NA               NA            NA             
#> 85  NA     "not_applicable" NA               "refused"     NA             
#> 86  NA     "not_applicable" NA               NA            NA             
#> 87  NA     NA               NA               NA            NA             
#> 88  NA     NA               NA               NA            NA             
#> 89  NA     NA               NA               NA            NA             
#> 90  NA     NA               NA               NA            NA             
#> 91  NA     NA               NA               NA            NA             
#> 92  NA     "dont_know"      NA               NA            NA             
#> 93  NA     NA               NA               NA            "dont_know"    
#> 94  NA     NA               NA               NA            NA             
#> 95  NA     NA               NA               NA            NA             
#> 96  NA     NA               NA               NA            NA             
#> 97  NA     NA               NA               "dont_know"   NA             
#> 98  NA     NA               NA               NA            NA             
#> 99  NA     "dont_know"      NA               NA            "dont_know"    
#> 100 NA     NA               NA               NA            NA             
#> 101 NA     NA               NA               NA            NA             
#> 102 NA     NA               NA               NA            NA             
#> 103 NA     NA               "dont_know"      NA            NA             
#> 104 NA     NA               NA               "dont_know"   NA             
#> 105 NA     NA               NA               NA            "dont_know"    
#> 106 NA     "not_applicable" NA               NA            NA             
#> 107 NA     NA               NA               NA            NA             
#> 108 NA     NA               NA               "refused"     NA             
#> 109 NA     NA               "not_applicable" NA            NA             
#> 110 NA     NA               NA               NA            NA             
#> 111 NA     NA               NA               NA            NA             
#> 112 NA     NA               NA               NA            NA             
#> 113 NA     "dont_know"      NA               NA            NA             
#> 114 NA     NA               NA               "dont_know"   NA             
#> 115 NA     NA               NA               NA            NA             
#> 116 NA     "not_applicable" NA               NA            NA             
#> 117 NA     NA               NA               NA            NA             
#> 118 NA     NA               "not_applicable" NA            NA             
#> 119 NA     "refused"        NA               NA            NA             
#> 120 NA     NA               NA               "dont_know"   NA             
#> 121 NA     NA               NA               NA            NA             
#> 122 NA     NA               NA               NA            NA             
#> 123 NA     NA               NA               NA            "dont_know"    
#> 124 NA     NA               NA               NA            NA             
#> 125 NA     NA               NA               NA            NA             
#> 126 NA     NA               "dont_know"      NA            "dont_know"    
#> 127 NA     NA               NA               NA            NA             
#> 128 NA     NA               NA               NA            "dont_know"    
#> 129 NA     NA               NA               NA            "dont_know"    
#> 130 NA     NA               NA               NA            NA             
#> 131 NA     NA               "dont_know"      NA            NA             
#> 132 NA     NA               "not_applicable" "dont_know"   NA             
#> 133 NA     "refused"        NA               "dont_know"   NA             
#> 134 NA     NA               NA               NA            NA             
#> 135 NA     "not_applicable" NA               "refused"     NA             
#> 136 NA     NA               NA               NA            NA             
#> 137 NA     NA               "dont_know"      NA            NA             
#> 138 NA     "dont_know"      NA               NA            NA             
#> 139 NA     NA               NA               "refused"     NA             
#> 140 NA     NA               NA               NA            NA             
#> 141 NA     NA               NA               NA            NA             
#> 142 NA     NA               "dont_know"      NA            NA             
#> 143 NA     NA               NA               NA            NA             
#> 144 NA     NA               NA               NA            NA             
#> 145 NA     NA               "dont_know"      NA            NA             
#> 146 NA     "dont_know"      NA               NA            NA             
#> 147 NA     NA               "not_applicable" NA            NA             
#> 148 NA     NA               "dont_know"      NA            NA             
#> 149 NA     NA               NA               NA            NA             
#> 150 NA     NA               NA               NA            NA             
#> 151 NA     "dont_know"      NA               NA            NA             
#> 152 NA     NA               "dont_know"      NA            NA             
#> 153 NA     NA               NA               NA            NA             
#> 154 NA     NA               NA               NA            "dont_know"    
#> 155 NA     "dont_know"      "dont_know"      NA            NA             
#> 156 NA     "dont_know"      "dont_know"      NA            NA             
#> 157 NA     NA               NA               "refused"     "dont_know"    
#> 158 NA     NA               "dont_know"      NA            NA             
#> 159 NA     "dont_know"      NA               NA            NA             
#> 160 NA     "dont_know"      NA               NA            NA             
#> 161 NA     NA               "dont_know"      NA            NA             
#> 162 NA     "refused"        NA               "dont_know"   NA             
#> 163 NA     NA               NA               NA            "dont_know"    
#> 164 NA     NA               "not_applicable" NA            NA             
#> 165 NA     NA               NA               NA            NA             
#> 166 NA     NA               NA               NA            "dont_know"    
#> 167 NA     "not_applicable" "not_applicable" NA            NA             
#> 168 NA     NA               "dont_know"      NA            "dont_know"    
#> 169 NA     NA               NA               NA            NA             
#> 170 NA     NA               NA               NA            NA             
#> 171 NA     NA               "not_applicable" NA            NA             
#> 172 NA     NA               NA               NA            NA             
#> 173 NA     NA               "dont_know"      NA            NA             
#> 174 NA     NA               "dont_know"      NA            NA             
#> 175 NA     NA               NA               NA            NA             
#> 176 NA     NA               NA               "refused"     NA             
#> 177 NA     NA               NA               "dont_know"   NA             
#> 178 NA     NA               NA               NA            NA             
#> 179 NA     NA               NA               "dont_know"   NA             
#> 180 NA     NA               NA               "refused"     NA             
#> 
#> $passive_categories
#> character(0)
#> 
#> $provenance
#> list()
#> 
#> $audit_log
#> $audit_log[[1]]
#> $audit_log[[1]]$time
#> [1] "2026-12-20 15:55:51 UTC"
#> 
#> $audit_log[[1]]$action
#> [1] "form_missing"
#> 
#> $audit_log[[1]]$strategy
#> [1] "metadata"
#> 
#> $audit_log[[1]]$structural_n
#> integer(0)
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_data"
form_audit(f_meta)$semantic_missing
#>           variable         reason Freq
#> 1  climate_concern      dont_know   21
#> 2    credit_access      dont_know   14
#> 3  irrigation_need      dont_know   19
#> 4      soil_advice      dont_know   16
#> 7  irrigation_need not_applicable   14
#> 8      soil_advice not_applicable   12
#> 10   credit_access        refused   10
#> 12     soil_advice        refused    6
```

### 5.1 Interpretation

The metadata strategy is appropriate when a statistical method should
operate on observed substantive responses, while the project still needs
to distinguish why values are absent.

Structural skips already stored as NA can be declared using
`form_missing(..., structural = list(question = mask))`, with a complete
logical vector aligned to respondents. Repeated calls retain prior
reasons. The audit reports `protected_n` and `unlabelled_na_n`
separately.

This does **not** imply that all missing mechanisms are ignorable. The
package does not infer MCAR, MAR, or MNAR status from questionnaire
codes. It preserves the recorded semantics so that the analyst can
decide what missing-data assumptions are defensible.

## 6. Passive categories: visible but not geometry-defining

In MCA, a category such as “don’t know” may be worth displaying because
it describes respondents, yet it may be undesirable for that category to
define the active geometry.

``` r

f_passive <- form_missing(
  missing_questionnaire,
  list(
    soil_advice = list(
      dont_know = "DK",
      not_applicable = "NAP"
    )
  ),
  strategy = "passive"
)

f_passive$passive_categories
#> [1] "soil_advice:[dont_know]"      "soil_advice:[not_applicable]"
```

This strategy is closely related to the principle of specific MCA:
selected categories can be excluded from the active distance calculation
without deleting the respondents themselves ([Le Roux and Rouanet
2010](#ref-lerouxRouanet2010)). The advanced MCA vignette develops the
geometry in detail.

### 6.1 When passive is preferable to deletion

Use a passive treatment when:

- the respondent should remain in the analysis;
- the category is meaningful context;
- the category should not determine inter-individual distance;
- deleting all records with that code would change the analyzed
  population unnecessarily.

Do not use passive coding merely to remove inconvenient categories from
a map.

## 7. Planning by scientific goal

Now move to the `farmer_adoption` dataset.

``` r

data(farmer_adoption)
form_summary(
  farmer_adoption,
  c("region", "farm_size", "extension", "soil_test", "adoption")
)
#> Categorical summary
#>   variable     category   n proportion  conf_low conf_high
#>     region Coastal zone  71  0.2958333 0.2380897 0.3535769
#>     region     Highland  94  0.3916667 0.3299117 0.4534216
#>     region     Interior  75  0.3125000 0.2538587 0.3711413
#>  farm_size        small 129  0.5375000 0.4744206 0.6005794
#>  farm_size       medium  72  0.3000000 0.2420235 0.3579765
#>  farm_size        large  39  0.1625000 0.1158274 0.2091726
#>  extension  cooperative  54  0.2250000 0.1721695 0.2778305
#>  extension         none  49  0.2041667 0.1531695 0.2551638
#>  extension      private  50  0.2083333 0.1569535 0.2597132
#>  extension       public  87  0.3625000 0.3016814 0.4233186
#>  soil_test           no  72  0.3000000 0.2420235 0.3579765
#>  soil_test          yes 168  0.7000000 0.6420235 0.7579765
#>   adoption           no 110  0.4583333 0.3952958 0.5213709
#>   adoption          yes 130  0.5416667 0.4786291 0.6047042
```

A focal association question:

``` r

p_assoc <- form_plan(
  farmer_adoption,
  variables = c("region", "extension", "soil_test", "adoption"),
  outcome = "adoption",
  goal = "association"
)
p_assoc
#> agriFormFlow analysis plan
#> Goal: association 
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

A multivariate dimensional question:

``` r

p_dim <- form_plan(
  farmer_adoption,
  variables = c(
    "region", "farm_size", "extension",
    "soil_test", "adoption"
  ),
  goal = "dimension"
)
p_dim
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

A typology question:

``` r

p_typ <- form_plan(
  farmer_adoption,
  variables = c(
    "region", "farm_size", "extension",
    "soil_test", "adoption", "irrigation"
  ),
  goal = "typology"
)
p_typ
#> agriFormFlow analysis plan
#> Goal: typology 
#> 
#>        stage                                                  method
#>      quality                                              form_audit
#>  association Pearson/exact/permutation selected by table diagnostics
#>    dimension                               MCA (adjusted by default)
#>     typology       MCA scores followed by stability-aware clustering
#>                                                                                                                                                   reason
#>                                 Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#>                               Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.
#>  Three or more categorical questionnaire variables are naturally represented by MCA; adjusted inertia is easier to interpret than raw indicator inertia.
#>                                                     Typologies should be built in a reduced categorical factor space and reported as exploratory groups.
```

These plans should not be treated as competing algorithms. They
correspond to different scientific questions.

## 8. Mixed qualitative and quantitative variables require a different path

The same dataset contains `area_ha` and `yield_t_ha`, which are
quantitative.

``` r

form_plan(
  farmer_adoption,
  variables = c("region", "farm_size", "area_ha", "yield_t_ha")
)
#> agriFormFlow analysis plan
#> Goal: explore 
#> 
#>        stage                                                  method
#>      quality                                              form_audit
#>  association Pearson/exact/permutation selected by table diagnostics
#>    dimension                                           FAMD / PCAmix
#>                                                                                                                      reason
#>    Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#>  Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.
#>                                                     The selected form contains both categorical and quantitative variables.
```

If the research question genuinely concerns all these variables jointly,
a mixed-data factorial method is more coherent than converting
categories to numbers and forcing ordinary PCA. The mixed-data vignette
discusses FAMD and PCAmix ([Lê et al. 2008](#ref-le2008); [Chavent et
al. 2022](#ref-chavent2022)).

## 9. Sparse-table diagnostics: distinguish observed rarity from expected counts

For a chi-squared independence test, the relevant asymptotic
approximation depends on expected counts under the null model. A rare
observed category often creates small expected counts, but the concepts
are not identical.

Inspect the sparse checks produced by the plan:

``` r

p_assoc$sparse_checks
#>            variable  outcome min_expected prop_expected_below_threshold
#> region       region adoption     32.54167                             0
#> extension extension adoption     22.45833                             0
#> soil_test soil_test adoption     33.00000                             0
```

A small expected frequency does not automatically imply one of the
following:

- delete the category;
- delete the respondent;
- combine unrelated categories;
- abandon the scientific question.

Instead, possible responses include:

- Fisher’s exact test for small 2 x 2 tables;
- Monte Carlo inference for larger sparse tables;
- a scientifically justified category aggregation;
- reporting descriptive evidence without overclaiming asymptotic
  inference;
- collecting more observations in a future survey.

The contingency-table vignette demonstrates automatic and explicit
method selection.

## 10. Flag rare categories explicitly

``` r

sparse1 <- form_sparse_categories(
  farmer_adoption,
  variables = c("region", "farm_size", "extension", "irrigation"),
  min_n = 15,
  min_prop = 0.05,
  action = "flag"
)
sparse1
#> Sparse-category audit | action: flag 
#> 0 flagged category rows
```

The default safe workflow is **flag -\> inspect -\> decide**.

## 11. Collapse only with a declared mapping

To demonstrate the mechanics without altering the package teaching data,
create a small example with substantively related rare labels.

``` r

practice_demo <- data.frame(
  residue_strategy = factor(c(
    rep("retain", 35),
    rep("remove", 28),
    rep("burn_after_harvest", 3),
    rep("burn_before_tillage", 2)
  ))
)

form_sparse_categories(
  practice_demo,
  variables = "residue_strategy",
  min_n = 5,
  action = "flag"
)
#> Sparse-category audit | action: flag 
#> 2 flagged category rows
#>          variable            category n proportion flag
#>  residue_strategy  burn_after_harvest 3 0.04411765 TRUE
#>  residue_strategy burn_before_tillage 2 0.02941176 TRUE
```

If the questionnaire and scientific purpose justify a single “burn”
category, make the mapping explicit:

``` r

collapsed <- form_sparse_categories(
  practice_demo,
  variables = "residue_strategy",
  min_n = 5,
  action = "collapse",
  mapping = list(
    residue_strategy = c(
      burn_after_harvest = "burn",
      burn_before_tillage = "burn"
    )
  )
)
collapsed
#> Sparse-category audit | action: collapse 
#> 2 flagged category rows
#>          variable            category n proportion flag
#>  residue_strategy  burn_after_harvest 3 0.04411765 TRUE
#>  residue_strategy burn_before_tillage 2 0.02941176 TRUE
```

The important property is that the recode is visible. A reviewer can
decide whether “burn after harvest” and “burn before tillage” are
scientifically similar enough to combine.

## 12. High-cardinality fields need interpretation, not automatic deletion

A high-cardinality field in a form may be:

- a legitimate respondent or farm identifier;
- a municipality or cultivar field with many valid levels;
- a free-text response mistakenly included in a categorical workflow;
- a coding problem in which capitalization or whitespace created
  duplicate labels.

[`form_audit()`](https://wep69.github.io/agriFormFlow/reference/form_audit.md)
flags the structure but does not infer which explanation is correct.

A farm identifier should usually be excluded from CA/MCA because it
defines one category per farm and contributes no useful shared
structure. A cultivar field with many levels may be scientifically
essential but may need a more focused analysis than a general
questionnaire MCA.

## 13. Complex survey planning changes the reference distribution

The `weighted_extension` dataset includes strata, PSUs, and unequal
weights.

``` r

data(weighted_extension)
head(weighted_extension)
#>       stratum            psu weight  region extension_contact soil_test
#> 1 smallholder  smallholder.1  1.630 Central               yes        no
#> 2      medium      medium.18  1.087    East               yes       yes
#> 3  commercial  commercial.10  0.600 Central               yes        no
#> 4 smallholder smallholder.10  1.674 Central               yes        no
#> 5 smallholder smallholder.16  1.648    West               yes       yes
#> 6 smallholder smallholder.10  1.479    West               yes       yes
#>   adoption area_ha
#> 1      yes     8.5
#> 2      yes    23.2
#> 3       no    61.2
#> 4      yes     3.7
#> 5      yes     3.7
#> 6      yes     4.1
```

Define the design:

``` r

des <- form_design(
  weighted_extension,
  weights = "weight",
  strata = "stratum",
  cluster = "psu"
)

des
#> agriFormFlow survey design
#> $weights
#> [1] "weight"
#> 
#> $strata
#> [1] "stratum"
#> 
#> $cluster
#> [1] "psu"
#> 
#> $fpc
#> NULL
#> 
#> $nest
#> [1] TRUE
#> 
#> survey.design object created.
```

Ask for an association plan:

``` r

form_plan(
  weighted_extension,
  variables = c("extension_contact", "soil_test", "adoption"),
  outcome = "adoption",
  design = des,
  goal = "association"
)
#> agriFormFlow analysis plan
#> Goal: association 
#> 
#>        stage                    method
#>      quality                form_audit
#>  association      Rao-Scott chi-square
#>    dimension MCA (adjusted by default)
#>                                                                                                                                                   reason
#>                                 Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#>                                                     Sampling weights/strata/clusters invalidate simple-random-sample chi-square reference distributions.
#>  Three or more categorical questionnaire variables are naturally represented by MCA; adjusted inertia is easier to interpret than raw indicator inertia.
#> 
#> Warnings:
#> - Complex survey design detected: use design-aware estimates and Rao-Scott/Wald inference.
```

The plan changes because a simple Pearson chi-squared reference
distribution is not generally appropriate for a weighted, stratified,
clustered sample. Rao-Scott procedures adjust categorical tests for
complex design ([Rao and Scott 1981](#ref-raoScott1981),
[1984](#ref-raoScott1984)).

This is a key audit principle: **the same rectangular data can represent
different inferential problems depending on how observations entered the
sample.**

## 14. Weight diagnostics belong to the audit stage

Before interpreting precise weighted percentages, inspect how variable
the weights are.

``` r

form_weight_diagnostics(des)
#> Survey-weight diagnostics
#>  raw_n sum_weights   min      q1 median     mean    q3   max cv_weights
#>    360     468.395 0.541 0.98175 1.3985 1.301097 1.623 2.006  0.3206287
#>  kish_ess ess_ratio kish_design_effect design_df
#>  326.5255 0.9070153           1.102517        51
```

Extreme or highly dispersed weights can reduce effective sample size and
increase variance. They can also reveal frame, nonresponse, or
calibration issues that deserve investigation. Weight trimming is a
sensitivity decision, not a default cleaning operation.

## 15. Audit repeated survey waves before pooling

Repeated extension or adoption surveys frequently evolve. A response
option may be added, a label may change, a numeric field may be exported
as text, or an entirely new question may appear.

Create two simplified waves:

``` r

wave1 <- data.frame(
  irrigation = factor(c("drip", "rainfed", "drip")),
  soil_test = factor(c("yes", "no", "yes")),
  area_ha = c(4, 12, 7)
)

wave2 <- data.frame(
  irrigation = factor(c("drip", "sprinkler", "rainfed")),
  soil_test = factor(c("yes", "no", "yes")),
  area_ha = as.character(c(5, 10, 8)),
  digital_record = factor(c("yes", "no", "yes"))
)
```

Compare schemas:

``` r

sd <- form_schema_diff(wave1, wave2)
sd
#> Questionnaire schema difference
#> Added variables: digital_record 
#> Removed variables: none 
#> Type changes: 2 | Level changes: 7 | Metadata changes: 0
sd$type_changes
#>              variable     old_type new_type
#> irrigation irrigation       binary  nominal
#> area_ha       area_ha quantitative  nominal
sd$level_changes
#>     variable        change     level
#> 1 irrigation   added_level sprinkler
#> 2    area_ha   added_level         5
#> 3    area_ha   added_level        10
#> 4    area_ha   added_level         8
#> 5    area_ha removed_level         4
#> 6    area_ha removed_level        12
#> 7    area_ha removed_level         7
```

The output identifies at least three analytically consequential changes:

- `digital_record` was added;
- `area_ha` changed type;
- `sprinkler` appears as an irrigation category in the second wave.

None of these should be silently harmonized.

## 16. Metadata-aware schema comparison

When `agri_form_data` objects contain questionnaire dictionaries,
[`form_schema_diff()`](https://wep69.github.io/agriFormFlow/reference/form_schema_diff.md)
can also detect metadata changes such as question text, thematic block,
or unit.

This matters because two fields with identical R classes and category
labels can still measure different constructs if the wording changed
substantially.

For repeated surveys, archive the schema comparison as part of the
analysis record before row-binding waves.

## 17. A decision tree for audit findings

| Finding | First question | Typical safe action |
|----|----|----|
| Rare level | Is it real and scientifically meaningful? | retain and assess method; collapse only if justified |
| Unexpected label | Is it a coding variant? | reconcile through explicit recode |
| High cardinality | Identifier, free text, or real factor? | exclude from unsuitable methods or redesign question |
| `DK`/`REF`/`NAP` | Do mechanisms differ? | preserve semantic metadata or passive status |
| Small expected counts | Is asymptotic inference reliable? | exact/Monte Carlo/alternative strategy |
| Extreme survey weight | Why is the unit heavily weighted? | inspect design; sensitivity, not automatic deletion |
| New level in wave 2 | New reality or new coding? | document harmonization decision |
| Type change | Storage artifact or construct change? | restore intended scale before pooling |
| Missing block | Skip logic or accidental loss? | inspect instrument and collection process |

## 18. Common mistakes

### 18.1 Treating every audit flag as an error

A flag means “inspect this.” It does not mean “delete this.”

### 18.2 Choosing a rare-category threshold after seeing the desired p-value

Thresholds should be analytical safeguards, not outcome-driven tuning
parameters.

### 18.3 Pooling waves first and auditing later

Once incompatible categories are combined, it can become difficult to
reconstruct which wave produced which coding.

### 18.4 Converting `NAP` to an ordinary missing value without checking skip logic

Not applicable can carry structural information. In MCA it may be better
represented passively; in descriptive reporting it may deserve its own
denominator logic.

### 18.5 Ignoring the sampling design during planning

A design-based question is not repaired by adding weights only at the
final table.

### 18.6 Using imputation to make warnings disappear

Imputation should represent a defensible missing-data model. It is not a
generic method for completing a tidy-looking dataset ([Josse and Husson
2016](#ref-josse2016)).

## 19. Reporting an audit

A concise scientific report should state enough information to
reconstruct the analytical population and coding decisions. For example:

> Questionnaire data were audited before inference for missingness, rare
> categories, high-cardinality fields, and inconsistent response
> structures. Special codes for “don’t know,” refusal, and
> non-applicability were retained as distinct metadata categories rather
> than pooled mechanically. Sparse expected counts were evaluated before
> selecting contingency-table tests. For probability-sample analyses,
> survey weights, strata, and primary sampling units were incorporated
> before inferential planning. Repeated survey waves were compared for
> variable-type and category-level changes before harmonization.

This paragraph communicates far more than “data were checked for
quality.”

## 20. Reproducible audit checkpoint

A practical project can save an audit object and schema comparison
alongside the prepared dataset.

``` r

library(agriFormFlow)

prepared <- readRDS("derived/prepared_form.rds")

aud <- form_audit(prepared, rare_threshold = 0.05)
saveRDS(aud, "derived/audit_before_analysis.rds")

plan <- form_plan(
  prepared,
  variables = c("extension", "adoption"),
  outcome = "adoption",
  goal = "association"
)
saveRDS(plan, "derived/analysis_plan.rds")
```

The saved object is useful if the analysis is revised months later or if
a reviewer asks how sparse categories were handled.

## 21. Minimum audit checklist

Before proceeding to inference, confirm:

raw export is preserved unchanged;

analytical variable types reflect the questionnaire, not only storage
classes;

special missing/nonresponse codes are documented;

rare categories were inspected rather than automatically removed;

high-cardinality variables have an identified role;

repeated or paired responses are recognized;

multiple-response questions are identified;

expected-count concerns have been considered for focal tables;

survey design information has been attached before design-based
analysis;

repeated waves have been compared with
[`form_schema_diff()`](https://wep69.github.io/agriFormFlow/reference/form_schema_diff.md);

all consequential recodes and exclusions are reproducible;

the intended scientific goal is stated before method selection.

## 22. Starter audit script

``` r

library(agriFormFlow)

# Prepared data from v01 workflow.
d <- readRDS("derived/prepared_form.rds")

# 1. General audit.
aud <- form_audit(d, rare_threshold = 0.05)
print(aud)

# 2. Flag sparse categories in analytical variables.
sparse <- form_sparse_categories(
  d,
  variables = c("region", "farm_size", "extension", "adoption"),
  min_n = 10,
  min_prop = 0.02,
  action = "flag"
)
print(sparse)

# 3. Declare the scientific goal.
plan <- form_plan(
  d,
  variables = c("extension", "adoption"),
  outcome = "adoption",
  goal = "association"
)
print(plan)

# 4. If this is a new survey wave, compare before pooling.
# form_schema_diff(previous_wave, d)
```

## 23. Worked audit exercise: when a warning should remain unresolved

Imagine a 600-farm survey with an irrigation variable containing
`rainfed`, `sprinkler`, `drip`, and `subsurface_drip`. Only seven farms
use subsurface drip. The audit flags that level as rare.

There are at least three possible scientific interpretations:

1.  **Coding error:** the seven records are actually ordinary drip
    systems entered under a different label. In this case the categories
    should be reconciled using source documentation.
2.  **Real but analytically peripheral technology:** the systems are
    genuinely subsurface drip but the focal analysis concerns broad
    irrigated versus rainfed management. A prespecified aggregation may
    be defensible.
3.  **Real and scientifically important emerging technology:** the study
    explicitly investigates adoption of advanced irrigation. The rare
    category should remain separate even if asymptotic table inference
    becomes difficult.

[`form_audit()`](https://wep69.github.io/agriFormFlow/reference/form_audit.md)
cannot choose among these explanations. Its role is to force the
question into the open. A high-quality audit report can therefore
contain unresolved flags. The goal is not a warning-free dataset; the
goal is a dataset whose remaining warnings are understood.

## 24. Audit exercise for longitudinal questionnaires

For repeated surveys, create the schema comparison **before**
harmonization and preserve it. A useful review table contains:

| Change | Potential consequence | Required decision |
|----|----|----|
| question wording changed | construct may have shifted | determine comparability |
| new response category | distribution not directly comparable | harmonize or analyze separately |
| ordered level removed | scale support changed | redefine longitudinal estimand |
| numeric unit changed | apparent trend can be artificial | convert units explicitly |
| skip logic changed | missingness pattern changed | compare denominators/eligibility |
| weight definition changed | population estimator changed | document survey methodology |

A longitudinal analysis is only as valid as its cross-wave measurement
equivalence.
[`form_schema_diff()`](https://wep69.github.io/agriFormFlow/reference/form_schema_diff.md)
detects structural clues; it cannot certify conceptual equivalence.

## 25. Audit output as a peer-review artifact

A useful supplement can include a compact audit table rather than every
internal object. For each analytical variable, report its role, missing
fraction, rare levels, and any recoding decision. For example:

``` text
Variable       Role       Issue                    Decision
soil_test      nominal    none                     retained
farm_size      ordered    2% missing               complete-case for focal table
irrigation     nominal    rare subsurface_drip     retained; exact/MC if needed
credit         nominal    REF/DK codes              metadata missing categories
```

This makes data preparation reviewable without requiring a reviewer to
reverse-engineer the R script.

## 26. Audit decision log

For a real project, keep a short decision log in addition to the
automated audit. Each entry should record the date, variable, issue,
evidence consulted, decision, and analyst. For example, a rare
`subsurface_drip` category may be retained after checking field
photographs and the questionnaire codebook; an unexpected `central`
level may be merged with `Central` after confirming that the difference
is whitespace only.

This log is especially useful when several analysts prepare the same
survey or when a manuscript is revised months later. The audit object
shows what the data looked like; the decision log explains **why** the
team acted or deliberately did not act on each important flag.

A reproducible workflow therefore separates three concepts: automated
detection, scientific adjudication, and scripted transformation.

## 27. Final perspective

An audit is not a hurdle to clear before the “real statistics.” It is
part of the statistical reasoning. The audit defines which records
belong to the analytical population, which categories retain substantive
meaning, whether the sampling design changes uncertainty, and whether
two nominally similar survey waves are genuinely comparable.

The safest progression is:

**prepare -\> audit -\> preserve semantic missingness -\> inspect
sparsity -\> declare the scientific goal -\> attach survey design if
required -\> compare schemas across waves -\> only then fit inferential
or geometric models.**

Continue to `v03-contingency-tables.Rmd` for two-way, ordinal, paired,
stratified, and multiway categorical inference. The effect-size and
residual diagnostics that complement those tests are developed in
`v04-effect-sizes.Rmd`.

## Response quality screening

For a common-anchor questionnaire block, preserve the original
presentation order and raw response direction. Declare all legitimate
response levels, including unused levels. Longstring counts the longest
consecutive identical observed run; missing cells interrupt runs.
Intra-individual response variability is the sample standard deviation
of equally spaced response codes, not a latent-trait estimate. No
universal threshold identifies careless responding.

``` r

qdata <- data.frame(q1=c(1,2,3,NA), q2=c(1,3,2,NA),
                    q3=c(1,2,3,NA), duration=c(8,40,55,NA))
quality <- form_response_quality(qdata,
  blocks=list(attitude=c("q1","q2","q3")), levels=list(attitude=1:5),
  agreement=list(attitude=4:5), duration="duration",
  thresholds=list(longstring_prop=1, min_seconds=10))
quality$summary
#>              indicator assessed flagged not_assessed flag_rate
#> 1 attitude::longstring        3       1            1 0.3333333
#> 2         global::fast        3       1            1 0.3333333
quality$items
#>      block item observed missing floor_n ceiling_n floor_prop ceiling_prop
#> 1 attitude   q1        3       1       1         0  0.3333333            0
#> 2 attitude   q2        3       1       1         0  0.3333333            0
#> 3 attitude   q3        3       1       1         0  0.3333333            0
form_response_style(qdata, blocks=list(attitude=c("q1","q2","q3")),
  levels=list(attitude=1:5), agreement=list(attitude=4:5))$metrics
#>   row_index    block observed missing longstring longstring_prop       irv
#> 1         1 attitude        3       0          3       1.0000000 0.0000000
#> 2         2 attitude        3       0          1       0.3333333 0.5773503
#> 3         3 attitude        3       0          1       0.3333333 0.5773503
#> 4         4 attitude        0       3         NA              NA        NA
#>   irv_normalized extreme_prop agreement_prop
#> 1      0.0000000            1              0
#> 2      0.1443376            0              0
#> 3      0.1443376            0              0
#> 4             NA           NA             NA
report_text(quality,language="pt-BR")
#> [1] "De 4 respostas, 1 apresentaram ao menos um sinal de revisão configurado; 1 não tiveram sinais avaliados. Os sinais podem ser correlacionados e refletir respostas genuínas. Não justificam exclusão automática nem inferência de desatenção."
```

The example thresholds are illustrative, not recommended defaults.
Extreme response and raw agreement proportions may reflect genuine
attitudes. Item floor and ceiling rates use observed denominators. No
respondents are removed, and unassessed signals remain unavailable
rather than passed. For logic checks, explicitly return `NA` when the
rule cannot be evaluated.

``` r

farm <- data.frame(total_area=c(4,1,NA), irrigated_area=c(2,3,1))
form_consistency(farm,list(area=function(d) d$irrigated_area>d$total_area))$summary
#>   rule assessed flagged not_assessed flag_rate
#> 1 area        2       1            1       0.5
```

Only after documented adjudication may a separate sensitivity analysis
be requested. The full analysis remains available, and the original
input is unchanged. Survey-design subsetting requires its own estimand
and variance procedure and is not supported here.

``` r

form_quality_sensitivity(farm,c(FALSE,TRUE,FALSE),
  function(d) mean(d$irrigated_area),"Illustrative review of inconsistent area")
#> $full
#> [1] 2
#> 
#> $sensitivity
#> [1] 1.5
#> 
#> $n_full
#> [1] 3
#> 
#> $n_sensitivity
#> [1] 2
#> 
#> $excluded
#> [1] 2
#> 
#> $reason
#> [1] "Illustrative review of inconsistent area"
```

For recommended practices on response quality, see Ward and Meade
([2023](#ref-ward2023)).

Agresti, Alan. 2018. *An Introduction to Categorical Data Analysis*. 3rd
ed. Wiley Series in Probability and Statistics. John Wiley & Sons.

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

Le Roux, Brigitte, and Henry Rouanet. 2010. *Multiple Correspondence
Analysis*. Vol. 163. Quantitative Applications in the Social Sciences.
SAGE Publications. <https://doi.org/10.4135/9781412993906>.

Lê, Sébastien, Julie Josse, and François Husson. 2008. “FactoMineR: An r
Package for Multivariate Analysis.” *Journal of Statistical Software* 25
(1): 1–18. <https://doi.org/10.18637/jss.v025.i01>.

Lumley, Thomas. 2010. *Complex Surveys: A Guide to Analysis Using r*.
John Wiley & Sons. <https://doi.org/10.1002/9780470580066>.

Rao, J. N. K., and A. J. Scott. 1981. “The Analysis of Categorical Data
from Complex Sample Surveys: Chi-Squared Tests for Goodness of Fit and
Independence in Two-Way Tables.” *Journal of the American Statistical
Association* 76 (374): 221–30.
<https://doi.org/10.1080/01621459.1981.10477633>.

Rao, J. N. K., and A. J. Scott. 1984. “On Chi-Squared Tests for Multiway
Contingency Tables with Cell Proportions Estimated from Survey Data.”
*The Annals of Statistics* 12 (1): 46–60.
<https://doi.org/10.1214/aos/1176346391>.

Ward, M. K., and Adam W. Meade. 2023. “Dealing with Careless Responding
in Survey Data: Prevention, Identification, and Recommended Best
Practices.” *Annual Review of Psychology*, ahead of print.
<https://doi.org/10.1146/annurev-psych-040422-045007>.
