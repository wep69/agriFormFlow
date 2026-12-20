# Semantic Missingness, Multiple-Response Questions, Sparse Categories, and Likert Blocks

## 1. Why special questionnaire structures need special treatment

Questionnaires contain structures that ordinary rectangular-data
workflows can easily misinterpret. A blank may mean “not applicable,” a
checkbox question allows one respondent to contribute several
selections, an ordered response matrix preserves rank but not
necessarily equal interval spacing, and a small category can be either a
coding problem or a scientifically important rare practice.

These distinctions affect denominators, independence assumptions,
geometry, and interpretation. Multiple-response inference is especially
important because several selections from one respondent are dependent.
Methods implemented in the `MRCV` framework explicitly address this
dependence rather than treating checkbox indicators as if they came from
separate people ([Bilder and Loughin 2004](#ref-bilderLoughin2004);
[Koziol and Bilder 2014](#ref-koziolBilder2014)). Missing-data
reconstruction with MCA similarly requires a model and should not be
confused with recoding structural non-applicability ([Josse and Husson
2016](#ref-josse2016)).

## 2. Learning objectives

After this vignette, the reader should be able to:

1.  preserve differences among refusal, don’t-know, not-applicable, and
    accidental missingness;
2.  choose between metadata, passive-category, and ordinary missing
    strategies;
3.  recognize when MCA imputation is scientifically plausible and when
    it is not;
4.  reshape delimited and checkbox multiple-response questions;
5.  distinguish respondent percentages from selection percentages;
6.  inspect co-occurrence and Jaccard similarity descriptively;
7.  perform multiple-response inference using
    [`form_multiselect_assoc()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect_assoc.md);
8.  flag and, when justified, collapse sparse categories with an
    explicit mapping;
9.  summarize ordered Likert items and matrix blocks without pretending
    they are interval measurements;
10. use
    [`form_scale()`](https://wep69.github.io/agriFormFlow/reference/form_scale.md)
    only for an a priori scale and interpret alpha as a consistency
    diagnostic rather than proof of validity.

## 3. Semantic missingness begins with the questionnaire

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

The teaching data use:

- `DK` = don’t know;
- `NAP` = not applicable;
- `REF` = refused.

A fourth possibility, an ordinary `NA`, can represent an accidental
omission or unknown data loss.

These mechanisms should not be pooled automatically.

## 4. Declare code semantics explicitly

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
rules
#> $soil_advice
#> $soil_advice$dont_know
#> [1] "DK"
#> 
#> $soil_advice$not_applicable
#> [1] "NAP"
#> 
#> $soil_advice$refused
#> [1] "REF"
#> 
#> 
#> $irrigation_need
#> $irrigation_need$dont_know
#> [1] "DK"
#> 
#> $irrigation_need$not_applicable
#> [1] "NAP"
#> 
#> 
#> $credit_access
#> $credit_access$dont_know
#> [1] "DK"
#> 
#> $credit_access$refused
#> [1] "REF"
#> 
#> 
#> $climate_concern
#> $climate_concern$dont_know
#> [1] "DK"
```

The mapping comes from the instrument/codebook. It should not be guessed
after looking at response frequencies.

## 5. Metadata strategy

Use the metadata strategy when the analysis should treat special codes
as missing values while retaining the reason separately.

``` r

f <- form_missing(
  missing_questionnaire,
  rules,
  strategy = "metadata"
)
f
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
#> [1] "2026-12-20 15:56:41 UTC"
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
form_audit(f)$semantic_missing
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

This makes the analytical table cleaner without erasing the difference
between a refusal and a non-applicable item.

## 6. Why “not applicable” deserves special care

Suppose irrigation need is not applicable because a respondent does not
cultivate irrigated crops. That response contains structural information
about the farm. Replacing it with a predicted “moderate irrigation need”
through imputation would manufacture a response to a question the farmer
did not meaningfully receive.

A defensible workflow may:

- report `NAP` separately descriptively;
- preserve it as passive information in MCA;
- analyze only the applicable subpopulation for a focused question;
- model skip logic explicitly in a specialized workflow.

The correct choice depends on the instrument and estimand.

## 7. Passive-category strategy for MCA

``` r

f_passive <- form_missing(
  missing_questionnaire,
  rules,
  strategy = "passive"
)
f_passive$passive_categories
#> [1] "soil_advice:[dont_know]"          "soil_advice:[not_applicable]"    
#> [3] "soil_advice:[refused]"            "irrigation_need:[dont_know]"     
#> [5] "irrigation_need:[not_applicable]" "credit_access:[dont_know]"       
#> [7] "credit_access:[refused]"          "climate_concern:[dont_know]"
```

These categories can be passed into specific MCA so they remain
associated with respondents but do not define active distances ([Le Roux
and Rouanet 2010](#ref-lerouxRouanet2010)).

This is often preferable to deleting every respondent with at least one
nonresponse code.

## 8. Ordinary missing strategy

When a special code should become NA without preserving passive
geometry, use the corresponding strategy deliberately. The missing
strategy retains generic protection for semantic codes and retains
recognized structural reasons. It does not make these cells eligible for
MCA imputation.

``` r

f_na <- form_missing(
  missing_questionnaire,
  rules,
  strategy = "missing"
)
f_na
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
#>     region soil_advice        irrigation_need    credit_access     
#> 1   NA     NA                 NA                 NA                
#> 2   NA     NA                 NA                 NA                
#> 3   NA     NA                 NA                 NA                
#> 4   NA     "semantic_missing" NA                 NA                
#> 5   NA     NA                 NA                 NA                
#> 6   NA     NA                 NA                 NA                
#> 7   NA     NA                 NA                 NA                
#> 8   NA     NA                 NA                 "semantic_missing"
#> 9   NA     NA                 NA                 NA                
#> 10  NA     NA                 NA                 NA                
#> 11  NA     NA                 NA                 NA                
#> 12  NA     NA                 "not_applicable"   NA                
#> 13  NA     NA                 NA                 NA                
#> 14  NA     NA                 "not_applicable"   NA                
#> 15  NA     NA                 NA                 NA                
#> 16  NA     "semantic_missing" NA                 NA                
#> 17  NA     "semantic_missing" NA                 NA                
#> 18  NA     NA                 NA                 NA                
#> 19  NA     NA                 NA                 NA                
#> 20  NA     "not_applicable"   "not_applicable"   NA                
#> 21  NA     "semantic_missing" NA                 NA                
#> 22  NA     NA                 NA                 NA                
#> 23  NA     NA                 NA                 NA                
#> 24  NA     NA                 NA                 NA                
#> 25  NA     NA                 NA                 NA                
#> 26  NA     NA                 NA                 NA                
#> 27  NA     NA                 "not_applicable"   NA                
#> 28  NA     NA                 NA                 NA                
#> 29  NA     "semantic_missing" NA                 NA                
#> 30  NA     NA                 NA                 NA                
#> 31  NA     NA                 NA                 NA                
#> 32  NA     NA                 NA                 "semantic_missing"
#> 33  NA     NA                 NA                 NA                
#> 34  NA     NA                 NA                 NA                
#> 35  NA     NA                 NA                 NA                
#> 36  NA     NA                 NA                 NA                
#> 37  NA     "semantic_missing" NA                 "semantic_missing"
#> 38  NA     NA                 NA                 NA                
#> 39  NA     NA                 NA                 NA                
#> 40  NA     NA                 "semantic_missing" NA                
#> 41  NA     NA                 NA                 NA                
#> 42  NA     NA                 "semantic_missing" NA                
#> 43  NA     "not_applicable"   NA                 "semantic_missing"
#> 44  NA     NA                 NA                 NA                
#> 45  NA     NA                 "not_applicable"   NA                
#> 46  NA     NA                 "semantic_missing" NA                
#> 47  NA     NA                 NA                 NA                
#> 48  NA     NA                 NA                 NA                
#> 49  NA     NA                 NA                 "semantic_missing"
#> 50  NA     NA                 NA                 "semantic_missing"
#> 51  NA     "not_applicable"   NA                 NA                
#> 52  NA     NA                 NA                 NA                
#> 53  NA     NA                 NA                 NA                
#> 54  NA     NA                 NA                 NA                
#> 55  NA     NA                 NA                 NA                
#> 56  NA     NA                 NA                 NA                
#> 57  NA     NA                 NA                 NA                
#> 58  NA     "semantic_missing" NA                 NA                
#> 59  NA     NA                 NA                 NA                
#> 60  NA     NA                 NA                 NA                
#> 61  NA     NA                 NA                 NA                
#> 62  NA     NA                 NA                 NA                
#> 63  NA     NA                 NA                 NA                
#> 64  NA     NA                 NA                 NA                
#> 65  NA     NA                 NA                 NA                
#> 66  NA     NA                 "not_applicable"   NA                
#> 67  NA     NA                 NA                 "semantic_missing"
#> 68  NA     "not_applicable"   NA                 NA                
#> 69  NA     "not_applicable"   NA                 NA                
#> 70  NA     NA                 NA                 NA                
#> 71  NA     "semantic_missing" NA                 NA                
#> 72  NA     NA                 NA                 NA                
#> 73  NA     NA                 NA                 NA                
#> 74  NA     NA                 NA                 NA                
#> 75  NA     NA                 NA                 NA                
#> 76  NA     NA                 NA                 "semantic_missing"
#> 77  NA     NA                 NA                 NA                
#> 78  NA     "not_applicable"   NA                 NA                
#> 79  NA     NA                 "not_applicable"   NA                
#> 80  NA     "semantic_missing" "semantic_missing" NA                
#> 81  NA     NA                 NA                 NA                
#> 82  NA     NA                 NA                 NA                
#> 83  NA     NA                 NA                 NA                
#> 84  NA     NA                 NA                 NA                
#> 85  NA     "not_applicable"   NA                 "semantic_missing"
#> 86  NA     "not_applicable"   NA                 NA                
#> 87  NA     NA                 NA                 NA                
#> 88  NA     NA                 NA                 NA                
#> 89  NA     NA                 NA                 NA                
#> 90  NA     NA                 NA                 NA                
#> 91  NA     NA                 NA                 NA                
#> 92  NA     "semantic_missing" NA                 NA                
#> 93  NA     NA                 NA                 NA                
#> 94  NA     NA                 NA                 NA                
#> 95  NA     NA                 NA                 NA                
#> 96  NA     NA                 NA                 NA                
#> 97  NA     NA                 NA                 "semantic_missing"
#> 98  NA     NA                 NA                 NA                
#> 99  NA     "semantic_missing" NA                 NA                
#> 100 NA     NA                 NA                 NA                
#> 101 NA     NA                 NA                 NA                
#> 102 NA     NA                 NA                 NA                
#> 103 NA     NA                 "semantic_missing" NA                
#> 104 NA     NA                 NA                 "semantic_missing"
#> 105 NA     NA                 NA                 NA                
#> 106 NA     "not_applicable"   NA                 NA                
#> 107 NA     NA                 NA                 NA                
#> 108 NA     NA                 NA                 "semantic_missing"
#> 109 NA     NA                 "not_applicable"   NA                
#> 110 NA     NA                 NA                 NA                
#> 111 NA     NA                 NA                 NA                
#> 112 NA     NA                 NA                 NA                
#> 113 NA     "semantic_missing" NA                 NA                
#> 114 NA     NA                 NA                 "semantic_missing"
#> 115 NA     NA                 NA                 NA                
#> 116 NA     "not_applicable"   NA                 NA                
#> 117 NA     NA                 NA                 NA                
#> 118 NA     NA                 "not_applicable"   NA                
#> 119 NA     "semantic_missing" NA                 NA                
#> 120 NA     NA                 NA                 "semantic_missing"
#> 121 NA     NA                 NA                 NA                
#> 122 NA     NA                 NA                 NA                
#> 123 NA     NA                 NA                 NA                
#> 124 NA     NA                 NA                 NA                
#> 125 NA     NA                 NA                 NA                
#> 126 NA     NA                 "semantic_missing" NA                
#> 127 NA     NA                 NA                 NA                
#> 128 NA     NA                 NA                 NA                
#> 129 NA     NA                 NA                 NA                
#> 130 NA     NA                 NA                 NA                
#> 131 NA     NA                 "semantic_missing" NA                
#> 132 NA     NA                 "not_applicable"   "semantic_missing"
#> 133 NA     "semantic_missing" NA                 "semantic_missing"
#> 134 NA     NA                 NA                 NA                
#> 135 NA     "not_applicable"   NA                 "semantic_missing"
#> 136 NA     NA                 NA                 NA                
#> 137 NA     NA                 "semantic_missing" NA                
#> 138 NA     "semantic_missing" NA                 NA                
#> 139 NA     NA                 NA                 "semantic_missing"
#> 140 NA     NA                 NA                 NA                
#> 141 NA     NA                 NA                 NA                
#> 142 NA     NA                 "semantic_missing" NA                
#> 143 NA     NA                 NA                 NA                
#> 144 NA     NA                 NA                 NA                
#> 145 NA     NA                 "semantic_missing" NA                
#> 146 NA     "semantic_missing" NA                 NA                
#> 147 NA     NA                 "not_applicable"   NA                
#> 148 NA     NA                 "semantic_missing" NA                
#> 149 NA     NA                 NA                 NA                
#> 150 NA     NA                 NA                 NA                
#> 151 NA     "semantic_missing" NA                 NA                
#> 152 NA     NA                 "semantic_missing" NA                
#> 153 NA     NA                 NA                 NA                
#> 154 NA     NA                 NA                 NA                
#> 155 NA     "semantic_missing" "semantic_missing" NA                
#> 156 NA     "semantic_missing" "semantic_missing" NA                
#> 157 NA     NA                 NA                 "semantic_missing"
#> 158 NA     NA                 "semantic_missing" NA                
#> 159 NA     "semantic_missing" NA                 NA                
#> 160 NA     "semantic_missing" NA                 NA                
#> 161 NA     NA                 "semantic_missing" NA                
#> 162 NA     "semantic_missing" NA                 "semantic_missing"
#> 163 NA     NA                 NA                 NA                
#> 164 NA     NA                 "not_applicable"   NA                
#> 165 NA     NA                 NA                 NA                
#> 166 NA     NA                 NA                 NA                
#> 167 NA     "not_applicable"   "not_applicable"   NA                
#> 168 NA     NA                 "semantic_missing" NA                
#> 169 NA     NA                 NA                 NA                
#> 170 NA     NA                 NA                 NA                
#> 171 NA     NA                 "not_applicable"   NA                
#> 172 NA     NA                 NA                 NA                
#> 173 NA     NA                 "semantic_missing" NA                
#> 174 NA     NA                 "semantic_missing" NA                
#> 175 NA     NA                 NA                 NA                
#> 176 NA     NA                 NA                 "semantic_missing"
#> 177 NA     NA                 NA                 "semantic_missing"
#> 178 NA     NA                 NA                 NA                
#> 179 NA     NA                 NA                 "semantic_missing"
#> 180 NA     NA                 NA                 "semantic_missing"
#>     climate_concern   
#> 1   NA                
#> 2   NA                
#> 3   NA                
#> 4   NA                
#> 5   NA                
#> 6   NA                
#> 7   NA                
#> 8   NA                
#> 9   NA                
#> 10  NA                
#> 11  NA                
#> 12  NA                
#> 13  "semantic_missing"
#> 14  NA                
#> 15  NA                
#> 16  NA                
#> 17  NA                
#> 18  NA                
#> 19  NA                
#> 20  NA                
#> 21  NA                
#> 22  NA                
#> 23  NA                
#> 24  NA                
#> 25  NA                
#> 26  NA                
#> 27  NA                
#> 28  NA                
#> 29  NA                
#> 30  NA                
#> 31  NA                
#> 32  NA                
#> 33  NA                
#> 34  NA                
#> 35  NA                
#> 36  NA                
#> 37  "semantic_missing"
#> 38  NA                
#> 39  NA                
#> 40  NA                
#> 41  NA                
#> 42  NA                
#> 43  NA                
#> 44  NA                
#> 45  NA                
#> 46  "semantic_missing"
#> 47  NA                
#> 48  NA                
#> 49  NA                
#> 50  NA                
#> 51  NA                
#> 52  "semantic_missing"
#> 53  NA                
#> 54  NA                
#> 55  NA                
#> 56  NA                
#> 57  "semantic_missing"
#> 58  NA                
#> 59  NA                
#> 60  NA                
#> 61  "semantic_missing"
#> 62  NA                
#> 63  NA                
#> 64  NA                
#> 65  NA                
#> 66  NA                
#> 67  NA                
#> 68  NA                
#> 69  NA                
#> 70  NA                
#> 71  NA                
#> 72  "semantic_missing"
#> 73  NA                
#> 74  NA                
#> 75  NA                
#> 76  "semantic_missing"
#> 77  NA                
#> 78  "semantic_missing"
#> 79  NA                
#> 80  NA                
#> 81  NA                
#> 82  NA                
#> 83  NA                
#> 84  NA                
#> 85  NA                
#> 86  NA                
#> 87  NA                
#> 88  NA                
#> 89  NA                
#> 90  NA                
#> 91  NA                
#> 92  NA                
#> 93  "semantic_missing"
#> 94  NA                
#> 95  NA                
#> 96  NA                
#> 97  NA                
#> 98  NA                
#> 99  "semantic_missing"
#> 100 NA                
#> 101 NA                
#> 102 NA                
#> 103 NA                
#> 104 NA                
#> 105 "semantic_missing"
#> 106 NA                
#> 107 NA                
#> 108 NA                
#> 109 NA                
#> 110 NA                
#> 111 NA                
#> 112 NA                
#> 113 NA                
#> 114 NA                
#> 115 NA                
#> 116 NA                
#> 117 NA                
#> 118 NA                
#> 119 NA                
#> 120 NA                
#> 121 NA                
#> 122 NA                
#> 123 "semantic_missing"
#> 124 NA                
#> 125 NA                
#> 126 "semantic_missing"
#> 127 NA                
#> 128 "semantic_missing"
#> 129 "semantic_missing"
#> 130 NA                
#> 131 NA                
#> 132 NA                
#> 133 NA                
#> 134 NA                
#> 135 NA                
#> 136 NA                
#> 137 NA                
#> 138 NA                
#> 139 NA                
#> 140 NA                
#> 141 NA                
#> 142 NA                
#> 143 NA                
#> 144 NA                
#> 145 NA                
#> 146 NA                
#> 147 NA                
#> 148 NA                
#> 149 NA                
#> 150 NA                
#> 151 NA                
#> 152 NA                
#> 153 NA                
#> 154 "semantic_missing"
#> 155 NA                
#> 156 NA                
#> 157 "semantic_missing"
#> 158 NA                
#> 159 NA                
#> 160 NA                
#> 161 NA                
#> 162 NA                
#> 163 "semantic_missing"
#> 164 NA                
#> 165 NA                
#> 166 "semantic_missing"
#> 167 NA                
#> 168 "semantic_missing"
#> 169 NA                
#> 170 NA                
#> 171 NA                
#> 172 NA                
#> 173 NA                
#> 174 NA                
#> 175 NA                
#> 176 NA                
#> 177 NA                
#> 178 NA                
#> 179 NA                
#> 180 NA                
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
#> [1] "2026-12-20 15:56:41 UTC"
#> 
#> $audit_log[[1]]$action
#> [1] "form_missing"
#> 
#> $audit_log[[1]]$strategy
#> [1] "missing"
#> 
#> $audit_log[[1]]$structural_n
#> integer(0)
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_data"
```

The choice between metadata and ordinary missingness concerns
auditability and downstream handling. It does not establish a
missing-data mechanism such as MCAR or MAR.

### 8.1 Structural skips already coded as NA

Declare eligibility from the actual questionnaire routing, not from the
observed NA pattern alone.

``` r

skip_data <- data.frame(irrigates = c("no", "yes", "yes"),
                        method = c(NA, "drip", NA))
skip_form <- form_missing(skip_data,
  structural = list(method = skip_data$irrigates == "no"))
skip_form$missing_map
#>   irrigates method           
#> 1 NA        "structural_skip"
#> 2 NA        NA               
#> 3 NA        NA
form_audit(skip_form)$variables
#>            variable    type n_nonmissing missing_n missing_pct unique_n
#> irrigates irrigates  binary            3         0     0.00000        2
#> method       method nominal            1         2    66.66667        1
#>           protected_n unlabelled_na_n
#> irrigates           0               0
#> method              1               1
```

The first missing method is structural; the third is an unlabelled
missing response. A mask that conflicts with an observed answer is
rejected. Repeated calls accumulate reasons. A selected imputation block
with any protected cell is rejected before calling missMDA, rather than
temporarily reconstructing inapplicable responses. Use a substantively
eligible block or an explicitly defined applicable population; inference
for complex samples or multiple imputation requires a different method.

## 9. MCA imputation: reconstruction, not data cleaning

For incomplete substantive categorical variables, regularized MCA
reconstruction can be useful when the missingness assumptions are
scientifically defensible. `missMDA` implements methods for incomplete
multivariate data using iterative factorial reconstruction ([Josse and
Husson 2016](#ref-josse2016)).

Create a small substantive example:

``` r

d <- data.frame(
  soil = factor(c(
    "high", "medium", NA, "low",
    "medium", "high", NA, "low",
    "medium", "high", "low", "medium"
  )),
  irrigation = factor(c(
    "drip", "rainfed", "rainfed", NA,
    "drip", "drip", "rainfed", "rainfed",
    "drip", "rainfed", "drip", "rainfed"
  )),
  extension = factor(c(
    "public", "none", "public", "none",
    NA, "private", "public", "none",
    "private", "public", "private", "none"
  ))
)
d
#>      soil irrigation extension
#> 1    high       drip    public
#> 2  medium    rainfed      none
#> 3    <NA>    rainfed    public
#> 4     low       <NA>      none
#> 5  medium       drip      <NA>
#> 6    high       drip   private
#> 7    <NA>    rainfed    public
#> 8     low    rainfed      none
#> 9  medium       drip   private
#> 10   high    rainfed    public
#> 11    low       drip   private
#> 12 medium    rainfed      none
```

``` r

imp <- form_impute_mca(
  d,
  ncp = 1,
  method = "Regularized"
)
imp$data
#>      soil irrigation extension
#> 1    high       drip    public
#> 2  medium    rainfed      none
#> 3  medium    rainfed    public
#> 4     low    rainfed      none
#> 5  medium       drip   private
#> 6    high       drip   private
#> 7  medium    rainfed    public
#> 8     low    rainfed      none
#> 9  medium       drip   private
#> 10   high    rainfed    public
#> 11    low       drip   private
#> 12 medium    rainfed      none
imp$provenance$imputation
#> $engine
#> [1] "missMDA::imputeMCA"
#> 
#> $engine_version
#> [1] "1.23"
#> 
#> $ncp
#> [1] 1
#> 
#> $method
#> [1] "Regularized"
#> 
#> $time
#> [1] "2026-12-20 15:56:41 UTC"
#> 
#> $variables
#> [1] "soil"       "irrigation" "extension" 
#> 
#> $n_imputed
#> [1] 4
#> 
#> $cells
#>   row   variable
#> 1   3       soil
#> 2   7       soil
#> 3   4 irrigation
#> 4   5  extension
#> 
#> $inference
#> [1] "single reconstruction; does not propagate imputation uncertainty"
```

## 10. What imputation assumes conceptually

The imputation uses the association structure among observed categorical
variables to reconstruct missing entries. It is therefore most
defensible when:

- the variables belong to a coherent multivariate block;
- missing entries are genuine missing values rather than structural
  skips;
- the observed response patterns contain useful information about the
  missing item;
- sensitivity to complete-case or alternative handling can be assessed.

Imputation should not be used merely to maximize `n`.

## 11. Number of MCA dimensions in imputation

The argument `ncp` controls the number of dimensions retained in the
reconstruction model.

Too few dimensions can oversmooth the data; too many can reconstruct
noise. In a full missing-data workflow, choose `ncp` through an
appropriate validation procedure rather than an arbitrary default and
document the choice ([Josse and Husson 2016](#ref-josse2016)).

## 12. Multiple-response questions: one farmer can contribute several answers

A common extension question is:

> Which technical information sources do you use? Select all that apply.

One respondent might select both public extension and a cooperative.
Therefore the total number of selections can exceed the number of
respondents.

Create a delimited field:

``` r

sources <- data.frame(
  source = c(
    "extension;cooperative",
    "cooperative",
    "internet;extension",
    "private consultant;internet",
    "extension;private consultant",
    "cooperative;internet",
    "extension"
  )
)
sources
#>                         source
#> 1        extension;cooperative
#> 2                  cooperative
#> 3           internet;extension
#> 4  private consultant;internet
#> 5 extension;private consultant
#> 6         cooperative;internet
#> 7                    extension
```

Parse it:

``` r

ms <- form_multiselect(
  sources,
  variable = "source",
  sep = ";"
)
ms
#> Multiple-response item
#> Respondents: 7 | Selections: 12 
#>        cooperative          extension           internet private consultant 
#>                  3                  4                  3                  2
ms$matrix
#>   cooperative extension internet private consultant
#> 1           1         1        0                  0
#> 2           1         0        0                  0
#> 3           0         1        1                  0
#> 4           0         0        1                  1
#> 5           0         1        0                  1
#> 6           1         0        1                  0
#> 7           0         1        0                  0
```

## 13. Respondent frequency and selection frequency have different denominators

If 4 of 7 respondents select extension, the respondent percentage is
`4/7`.

If there are 12 total selections across all options and 4 are extension,
the selection percentage is `4/12`.

Both can be useful, but they answer different questions.

A report should state explicitly whether percentages refer to
respondents or selections.

## 14. Co-occurrence matrix

``` r

ms$cooccurrence
#>                    cooperative extension internet private consultant
#> cooperative                  3         1        1                  0
#> extension                    1         4        1                  1
#> internet                     1         1        3                  1
#> private consultant           0         1        1                  2
```

A co-occurrence count shows how often two options are selected by the
same respondent. It is useful for exploratory interpretation, for
example whether farmers frequently use extension and cooperatives
together.

The count naturally depends on marginal prevalence. A common option will
tend to co-occur frequently with many others.

## 15. Jaccard similarity

``` r

round(ms$jaccard, 2)
#>                    cooperative extension internet private consultant
#> cooperative               1.00      0.17     0.20               0.00
#> extension                 0.17      1.00     0.17               0.20
#> internet                  0.20      0.17     1.00               0.25
#> private consultant        0.00      0.20     0.25               1.00
```

Jaccard similarity scales overlap by the size of the union of
respondents selecting the two options. It is a descriptive similarity
coefficient, not a significance test.

## 16. Pre-existing checkbox columns

An explicit empty delimited response means no selections; NA means
unknown. For binary checkbox columns, use 0/1 or logical values.
Protected cells are treated as unknown. `n_observed` gives per-option
denominators, `pair_n` gives pairwise denominators, and `n_answered`
counts respondents with at least one observed checkbox (or a known
delimited response).

Many data exports already create one binary column per option.

``` r

check <- data.frame(
  extension = c(1,0,1,1,0,1),
  cooperative = c(1,1,0,0,1,1),
  internet = c(0,1,1,0,1,0),
  consultant = c(0,0,0,1,0,1)
)

form_multiselect(
  check,
  columns = names(check)
)
#> Multiple-response item
#> Respondents: 6 | Selections: 13 
#>   extension cooperative    internet  consultant 
#>           4           4           3           2
```

The binary columns still belong to the same respondents and remain
dependent as a response battery.

## 17. Why four ordinary chi-squared tests are not a full multiple-response analysis

Suppose four checkbox options are compared across regions. Running four
separate tests treats each option as a separate binary outcome and
ignores the fact that one respondent can select several options. It also
creates multiplicity and can miss dependence among selections.

The multiple-response categorical-variable literature develops tests
that retain within-respondent dependence ([Bilder and Loughin
2004](#ref-bilderLoughin2004)). The `MRCV` package makes those methods
available in R ([Koziol and Bilder 2014](#ref-koziolBilder2014)).

## 18. Multiple-response inference by group

Create an agronomic practice battery:

``` r

set.seed(72)
practices <- data.frame(
  region = factor(
    sample(c("Coast", "Plateau", "Valley"), 120, TRUE)
  ),
  mulching = rbinom(120, 1, .55),
  cover_crop = rbinom(120, 1, .38),
  compost = rbinom(120, 1, .42),
  minimum_tillage = rbinom(120, 1, .28)
)
head(practices)
#>    region mulching cover_crop compost minimum_tillage
#> 1   Coast        1          0       1               0
#> 2   Coast        0          1       1               0
#> 3  Valley        1          0       0               0
#> 4  Valley        1          0       1               0
#> 5   Coast        1          0       0               0
#> 6 Plateau        0          0       0               1
```

Analyze the whole multiple-response block across regions:

``` r

mi <- form_multiselect_assoc(
  practices,
  responses = c(
    "mulching", "cover_crop",
    "compost", "minimum_tillage"
  ),
  group = "region",
  B = 99
)
mi
#> Multiple-response association | single_vs_multiple 
#> Rao-Scott adjusted chi-square = 7.554, df = 7.87, p = 0.465
cat(paste(interpret(mi), collapse = "\n"))
#> Multiple-response inference retained within-respondent dependence using the MRCV backend (single_vs_multiple).
#> The second-order Rao-Scott adjusted test has chi-square 7.554, df 7.87, p = 0.465.
```

The workflow tests the multiple-response structure without pretending
that the four options were observed on independent samples.

## 19. Bootstrap option in multiple-response inference

For settings where bootstrap inference is requested, the resampling unit
remains the respondent rather than each checkbox independently.

``` r

form_multiselect_assoc(
  practices,
  responses = c(
    "mulching", "cover_crop",
    "compost", "minimum_tillage"
  ),
  group = "region",
  type = "boot",
  B = 99
)
#> Multiple-response association | single_vs_multiple
```

Use larger `B` for final analysis.

## 20. Dependence between two multiple-response batteries

A second use case compares two select-all blocks, for example
conservation practices and information sources.

``` r

form_multiselect_assoc(
  survey,
  responses = c("mulching", "cover_crop", "compost"),
  responses2 = c("extension", "cooperative", "internet"),
  type = "all",
  B = 1999
)
```

This question is different from comparing one response block across a
grouping variable. State the inferential target clearly.

## 21. Sparse categories: flag before collapsing

Create an irrigation example:

``` r

rare <- data.frame(
  irrigation = factor(c(
    rep("drip", 35),
    rep("rainfed", 30),
    rep("sprinkler", 14),
    rep("other_pressurized", 1)
  )),
  region = factor(rep(c("North", "South"), length.out = 80))
)
```

Flag rare levels:

``` r

sp <- form_sparse_categories(
  rare,
  min_n = 5,
  min_prop = .03,
  action = "flag"
)
sp$flagged
#>     variable          category n proportion flag
#> 2 irrigation other_pressurized 1     0.0125 TRUE
cat(paste(interpret(sp), collapse = "\n"))
#> 1 category rows were flagged using n < 5 or proportion < 0.030.
#> No category was collapsed automatically.
```

Rarity is a diagnostic, not a deletion rule.

## 22. Collapse only when the mapping is substantively defensible

The synthetic level `other_pressurized` might, in a real questionnaire,
represent a small collection of minor pressurized irrigation
technologies. If the original codebook supports combining it with a
broader “pressurized other” category, make that mapping explicit.

For demonstration, create two related rare labels:

``` r

rare2 <- data.frame(
  irrigation = factor(c(
    rep("drip", 35),
    rep("rainfed", 30),
    rep("sprinkler", 10),
    rep("micro_sprinkler", 3),
    rep("other_pressurized", 2)
  ))
)
```

``` r

sp2 <- form_sparse_categories(
  rare2,
  variables = "irrigation",
  action = "collapse",
  mapping = list(
    irrigation = c(
      micro_sprinkler = "other_pressurized",
      other_pressurized = "other_pressurized"
    )
  ),
  min_n = 5
)

table(sp2$data$data$irrigation)
#> 
#>              drip other_pressurized           rainfed         sprinkler 
#>                35                 5                30                10
sp2$mapping
#>     variable               old               new
#> 1 irrigation   micro_sprinkler other_pressurized
#> 2 irrigation other_pressurized other_pressurized
```

The package records the mapping so the semantic change can be audited.

## 23. Likert items are ordered, not automatically interval-scaled

Create a five-point attitude scale:

``` r

set.seed(71)
lev <- c(
  "strongly disagree",
  "disagree",
  "neutral",
  "agree",
  "strongly agree"
)

att <- data.frame(
  q1 = ordered(sample(lev, 80, TRUE), levels = lev),
  q2 = ordered(sample(lev, 80, TRUE), levels = lev),
  q3 = ordered(sample(lev, 80, TRUE), levels = lev)
)
str(att)
#> 'data.frame':    80 obs. of  3 variables:
#>  $ q1: Ord.factor w/ 5 levels "strongly disagree"<..: 3 4 1 2 4 2 5 5 2 3 ...
#>  $ q2: Ord.factor w/ 5 levels "strongly disagree"<..: 3 4 4 1 4 4 3 5 2 4 ...
#>  $ q3: Ord.factor w/ 5 levels "strongly disagree"<..: 4 1 1 1 4 4 1 2 5 5 ...
```

Summarize:

``` r

lk <- form_likert(
  att,
  c("q1", "q2", "q3")
)
lk
#> Ordinal/Likert block
#> Items: q1, q2, q3 
#>  item  n median_category median_score IQR
#>    q1 80         neutral            3   2
#>    q2 80         neutral            3   2
#>    q3 80         neutral            3   3
head(lk$distribution)
#>      item          category  n proportion   conf_low conf_high
#> q1.1   q1 strongly disagree 17     0.2125 0.12285876 0.3021412
#> q1.2   q1          disagree 21     0.2625 0.16608408 0.3589159
#> q1.3   q1           neutral 14     0.1750 0.09173757 0.2582624
#> q1.4   q1             agree 14     0.1750 0.09173757 0.2582624
#> q1.5   q1    strongly agree 14     0.1750 0.09173757 0.2582624
#> q2.1   q2 strongly disagree 14     0.1750 0.09173757 0.2582624
```

The default summary preserves category order and distribution. It does
not assume that the psychological distance between `disagree` and
`neutral` equals the distance between `agree` and `strongly agree`.

## 24. Why ordered distributions should be shown

A mean score can hide asymmetric or polarized distributions. Two groups
can have the same average coded score while one is concentrated at
“neutral” and the other is split between extremes.

For reporting Likert items, category proportions often provide the
clearest primary description.

## 25. Matrix-style Likert blocks

Many form systems present several related items in a matrix.
[`form_likert()`](https://wep69.github.io/agriFormFlow/reference/form_likert.md)
accepts a named list of blocks.

``` r

att$water1 <- ordered(sample(lev, 80, TRUE), levels = lev)
att$water2 <- ordered(sample(lev, 80, TRUE), levels = lev)
```

``` r

mat_lk <- form_likert(
  att,
  list(
    Soil_management = c("q1", "q2", "q3"),
    Water_management = c("water1", "water2")
  )
)

mat_lk$block_summary
#>              block n_items respondents_with_any mean_item_score
#> 1  Soil_management       3                   80        3.020833
#> 2 Water_management       2                   80        3.075000
#>   median_item_score      IQR
#> 1                 3 1.333333
#> 2                 3 1.000000
head(mat_lk$block_distribution)
#>              block          category  n proportion
#> 1  Soil_management             agree 47  0.1958333
#> 2  Soil_management          disagree 54  0.2250000
#> 3  Soil_management           neutral 43  0.1791667
#> 4  Soil_management    strongly agree 51  0.2125000
#> 5  Soil_management strongly disagree 45  0.1875000
#> 6 Water_management             agree 37  0.2312500
```

Block-level coded summaries are descriptive. They do not prove that the
items form one latent construct.

## 26. Reliability belongs to a planned scale

If `q1`, `q2`, and `q3` were designed a priori as indicators of one
construct, inspect internal consistency:

``` r

sc <- form_scale(
  att,
  c("q1", "q2", "q3")
)
sc
#> Scale reliability diagnostics (psych::alpha)
#> Raw alpha: 0.128 | Standardized alpha: 0.131
#> Reliability does not by itself establish unidimensionality or construct validity.
```

Coefficient alpha was introduced as a measure related to internal
consistency ([Cronbach 1951](#ref-cronbach1951)). It is frequently
overinterpreted.

## 27. What alpha does not prove

A high alpha does not establish:

- unidimensionality;
- construct validity;
- causal coherence;
- test-retest reliability;
- absence of redundant items;
- equal interval spacing of Likert categories.

A very high alpha can even reflect repetitive items rather than a better
instrument.

Use
[`form_scale()`](https://wep69.github.io/agriFormFlow/reference/form_scale.md)
only when the questionnaire design already provides a substantive
rationale for combining the items.

## 28. Do not maximize alpha by deleting items opportunistically

A common poor workflow is to delete whichever item increases alpha until
a target threshold is reached. This turns reliability analysis into
outcome-driven scale construction.

Item removal should be based on content validity, prespecified
measurement theory, and ideally independent validation, not only on the
coefficient in the current sample.

## 29. Likert items and ordered MCA

If several Likert-type variables are the active multivariate target,
[`mca_ordered()`](https://wep69.github.io/agriFormFlow/reference/mca_ordered.md)
may be preferable to ordinary nominal MCA when all items meet its
validated assumptions.

This is different from computing a scale score. Ordered MCA explores
response-pattern geometry; a scale score attempts to summarize items as
one construct.

## 30. An integrated questionnaire-special-structures workflow

``` r

library(agriFormFlow)

# A. Preserve semantic missing codes.
data(missing_questionnaire)
rules <- list(
  soil_advice = list(dont_know = "DK", not_applicable = "NAP", refused = "REF"),
  irrigation_need = list(dont_know = "DK", not_applicable = "NAP"),
  credit_access = list(dont_know = "DK", refused = "REF"),
  climate_concern = list(dont_know = "DK")
)

meta <- form_missing(missing_questionnaire, rules, strategy = "metadata")
passive <- form_missing(missing_questionnaire, rules, strategy = "passive")

# B. Audit sparse substantive categories.
form_audit(meta)
#> agriFormFlow data audit
#>  Rows: 180 | Variables: 5 | Duplicate rows: 45
#>         variable    type n_nonmissing missing_n missing_pct unique_n
#>           region nominal          180         0     0.00000        3
#>      soil_advice  binary          146        34    18.88889        2
#>  irrigation_need nominal          147        33    18.33333        3
#>    credit_access  binary          156        24    13.33333        2
#>  climate_concern nominal          159        21    11.66667        3
#>  protected_n unlabelled_na_n
#>            0               0
#>           34               0
#>           33               0
#>           24               0
#>           21               0

# C. Parse multiple-response fields if present.
# ms <- form_multiselect(mydata, variable = "sources", sep = ";")

# D. For inferential checkbox comparisons, use respondent-level MRCV methods.
# form_multiselect_assoc(mydata, responses = checkbox_columns, group = "region")

# E. Summarize ordered matrix items.
# form_likert(mydata, list(Soil = soil_items, Water = water_items))

# F. Evaluate reliability only for a prespecified scale.
# form_scale(mydata, planned_scale_items)
```

## 31. Common mistakes

### 31.1 Treating `NAP`, `DK`, and `REF` as the same blank

They can represent different questionnaire processes.

### 31.2 Imputing structural non-applicability

A respondent cannot have a meaningful predicted answer to a question
that did not apply.

### 31.3 Reporting multiple-response selection percentages as percentages of farmers

State the denominator explicitly.

### 31.4 Running independent tests for every checkbox and ignoring within-person dependence

Use multiple-response methods when the whole battery is the target.

### 31.5 Collapsing rare categories automatically

Rarity can be scientifically important. Flag first.

### 31.6 Averaging Likert responses without showing category distributions

Means can hide ordinal distributional structure.

### 31.7 Treating alpha as proof of validity

Internal consistency is only one measurement property.

### 31.8 Deleting items solely to maximize alpha

That is data-driven instrument redesign and needs independent
validation.

## 32. Reporting checklist

For these special questionnaire structures, document:

every nonresponse code and its meaning;

whether codes were metadata, passive categories, or missing values;

whether imputation excluded structural non-applicability;

imputation method and retained dimensions when used;

multiple-response denominator (respondents or selections);

checkbox options included in inference;

multiple-response inferential method and bootstrap count if applicable;

sparse-category thresholds and any explicit collapse mapping;

ordered level sequence for Likert items;

whether block means are merely descriptive coded summaries;

scale items defined a priori;

reliability coefficient interpreted as consistency, not validity.

## 33. Function-selection guide

| Structure | Function | Main purpose |
|----|----|----|
| semantic nonresponse codes | [`form_missing()`](https://wep69.github.io/agriFormFlow/reference/form_missing.md) | preserve missingness meaning |
| passive nonresponse for MCA | `form_missing(strategy="passive")` | exclude categories from active geometry |
| incomplete substantive categorical block | [`form_impute_mca()`](https://wep69.github.io/agriFormFlow/reference/form_impute_mca.md) | regularized MCA reconstruction |
| delimited select-all response | [`form_multiselect()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect.md) | respondent x option matrix and summaries |
| checkbox columns | [`form_multiselect()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect.md) | same multiple-response representation |
| inferential checkbox comparison | [`form_multiselect_assoc()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect_assoc.md) | MRCV-based dependent multiple-response inference |
| rare categories | [`form_sparse_categories()`](https://wep69.github.io/agriFormFlow/reference/form_sparse_categories.md) | flag or explicit collapse |
| ordered item summary | [`form_likert()`](https://wep69.github.io/agriFormFlow/reference/form_likert.md) | category distributions and block summaries |
| planned multi-item scale | [`form_scale()`](https://wep69.github.io/agriFormFlow/reference/form_scale.md) | internal consistency diagnostic |
| ordered multivariate response block | [`mca_ordered()`](https://wep69.github.io/agriFormFlow/reference/mca_ordered.md) | exploit genuine category order |

## 34. Denominator exercise for multiple responses

Suppose 100 farmers make 180 total selections in a
sources-of-information question. Sixty select extension, 50 select
cooperatives, 40 select internet, and 30 select consultants.

Two correct statements are:

- 60% of respondents selected extension (`60/100`);
- 33.3% of all selections were extension (`60/180`).

These percentages answer different questions. Reporting “extension =
33.3%” without the denominator would seriously understate the respondent
prevalence.

## 35. Multiple-response dependence exercise

If extension and cooperative sources are frequently selected together,
the checkbox indicators are positively dependent within respondents.
Four separate ordinary tests by region can still be useful as
item-specific exploratory summaries, but they are not equivalent to a
joint multiple-response test.
[`form_multiselect_assoc()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect_assoc.md)
addresses the battery structure through `MRCV` rather than pretending
each checkbox came from an independent sample ([Koziol and Bilder
2014](#ref-koziolBilder2014)).

## 36. Likert reporting exercise

Imagine two groups both have a coded mean of 3 on a five-level scale.
Group A is concentrated at `neutral`; Group B is split evenly between
`strongly disagree` and `strongly agree`. The same mean hides very
different response structures.

For that reason,
[`form_likert()`](https://wep69.github.io/agriFormFlow/reference/form_likert.md)
emphasizes ordered category distributions. If a coded mean is reported,
retain the distribution alongside it and avoid presenting the mean as if
it were a directly measured continuous quantity.

## 37. Missingness sensitivity exercise

For a substantive categorical block with modest ordinary missingness,
compare a complete-case MCA with an MCA after a defensible `missMDA`
reconstruction. If the major dimensions and category interpretations
differ substantially, missing-data handling is part of the substantive
uncertainty and should be reported.

Do not perform this comparison for structural `NAP` responses by
imputing fictitious answers. Structural applicability is a different
problem from missing substantive information.

## 38. Questionnaire-design feedback loop

Analysis can reveal instrument problems that should inform the next
survey wave. If `DK` dominates a technical question, wording may be
unclear or knowledge genuinely limited. If almost every respondent
selects every checkbox option, the multiple-response item may lack
discrimination. If a five-point Likert item uses only two categories,
the response scale may be unnecessarily fine.

These findings should not be “fixed” retrospectively in the current
dataset. Instead, document them as evidence for instrument revision and
use
[`form_schema_diff()`](https://wep69.github.io/agriFormFlow/reference/form_schema_diff.md)
to track changes in the next wave.

## 39. Reporting a multiple-response result

A useful result distinguishes item prevalence from the joint test. For
example: “Extension was selected by X% of respondents and cooperatives
by Y%; because respondents could select more than one source, a
multiple-response categorical test was used for the overall regional
comparison.” This sentence makes both the denominator and dependence
structure clear.

## 40. Final perspective

Special questionnaire structures become manageable once their semantics
are made explicit.

The recommended logic is:

**identify questionnaire mechanism -\> preserve semantic missingness -\>
impute only genuine missing values under a defensible model -\>
distinguish respondents from selections -\> use dependence-aware
multiple-response inference -\> flag rare categories before recoding -\>
preserve Likert order -\> assess reliability only for a planned scale.**

The next vignette integrates these principles with association analysis,
MCA, survey design, and mixed-data methods in a series of realistic
agronomic case studies.

## Advanced psychometric and text-analysis extensions

### Reliability with explicit scoring

For a prespecified scale,
[`form_reliability()`](https://wep69.github.io/agriFormFlow/reference/form_reliability.md)
masks semantic absences and uses complete respondents. Declare response
order and reverse keys rather than inferring direction from item
correlations. Raw and standardized alpha refer to scored responses;
ordinal alpha and one-factor ordinal omega refer to latent standardized
responses, not the observed sum. No universal alpha or sample-size
threshold establishes validity. For the reliability of the observed
ordinal composite from a fitted CFA, use
[`form_composite_reliability()`](https://wep69.github.io/agriFormFlow/reference/form_composite_reliability.md)
with `ordinal_scale = TRUE`.

``` r

set.seed(32)
trait <- rnorm(100)
items <- as.data.frame(lapply(1:4, function(i) trait + rnorm(100)))
names(items) <- paste0("q", 1:4)
sc <- form_reliability(items, names(items), B = 19, seed = 32)
sc$coefficients
#>               metric  estimate  conf_low conf_high successful adequate
#> 1          alpha_raw 0.7689519 0.6617878 0.8398345         19     TRUE
#> 2 alpha_standardized 0.7684683 0.6599484 0.8397580         19     TRUE
sc$item_stats
#>   item item_total_corrected negative_item_total alpha_drop
#> 1   q1            0.5910770               FALSE  0.7027497
#> 2   q2            0.6151351               FALSE  0.6894435
#> 3   q3            0.5775182               FALSE  0.7096481
#> 4   q4            0.4988227               FALSE  0.7491163
#>   alpha_standardized_drop missing reverse_key
#> 1               0.7033950       0       FALSE
#> 2               0.6893960       0       FALSE
#> 3               0.7092635       0       FALSE
#> 4               0.7490338       0       FALSE
```

``` r

# Uses sc from the preceding example; requires ggplot2.
form_plot_reliability(sc, "items", language="pt-BR")
```

![](v11-missing-multiselect-likert_files/figure-html/reliability-plot-11a-1.png)

Use more bootstrap replicates in substantive analyses and examine
failure rates and category frequencies. The bootstrap assumes
independent respondents and complete-case sampling; it does not correct
selection bias or establish coverage. With `correlation = "polychoric"`
or `"tetrachoric"`, install `psych` and supply explicit ordered levels
(or ordered factors). Non-positive definite matrices are rejected by
default; `npd = "smooth"` requires justification and returns both
original and repaired matrices. Use sensitivity analysis rather than
deleting items automatically.

#### Confiabilidade de escalas

A função
[`form_reliability()`](https://wep69.github.io/agriFormFlow/reference/form_reliability.md)
exige codificação explícita para itens ordinais e registra o número de
respondentes completos, as chaves de inversão e as frequências. Alfa
ordinal e ômega ordinal referem-se às respostas latentes padronizadas. A
confiabilidade da soma observada pode ser estimada a partir de uma AFC
apropriada com
[`form_composite_reliability()`](https://wep69.github.io/agriFormFlow/reference/form_composite_reliability.md).
Nenhum coeficiente isolado comprova validade ou unidimensionalidade. A
reamostragem supõe independência e não corrige viés de seleção por
ausência de dados. Não há exclusão automática de itens.

### Exploratory and confirmatory ordinal factor analysis

Use
[`form_efa()`](https://wep69.github.io/agriFormFlow/reference/form_efa.md)
for a prespecified exploratory item block and
[`form_cfa()`](https://wep69.github.io/agriFormFlow/reference/form_cfa.md)
(using lavaan ([Rosseel 2012](#ref-rosseel2012))) for a theory-based,
simple measurement structure. WLSMV and DWLS differ in uncertainty and
fit tests; do not substitute one silently. A permutation parallel
analysis based on the reduced correlation matrix uses squared multiple
correlations and retains the marginal category frequencies. Its
suggested factor count does not override the requested extraction. No
fit index threshold establishes validity or measurement invariance.

``` r

# Illustrative independent respondents, not observed agricultural data.
set.seed(98)
n <- 600
knowledge <- rnorm(n)
practice <- 0.4 * knowledge + sqrt(1 - 0.4^2) * rnorm(n)
items <- as.data.frame(setNames(lapply(1:6, function(j) {
  v <- (if (j <= 3) knowledge else practice) + rnorm(n, sd = 0.65)
  cut(v, c(-Inf, -0.9, 0, 0.9, Inf), ordered_result = TRUE)
}), paste0("q", 1:6)))
constructs <- list(Knowledge = paste0("q", 1:3), Practice = paste0("q", 4:6))
efa <- form_efa(items, names(items), nfactors = 2, parallel_B = 199)
cfa <- form_cfa(items, constructs)
form_table(cfa, language = "pt-BR")
# Only after inspecting convergence, admissibility and the measurement model:
form_composite_reliability(cfa$fit, ordinal_scale=TRUE)
form_plot_factor(cfa, "diagram", language = "pt-BR")
items$region <- rep(c("A", "B"), length.out = n)
mi <- form_invariance(items, constructs, "region")
mi$comparisons
```

The illustration needs optional `psych`, `GPArotation`, `lavaan`,
`semTools` and `ggplot2`. Use independent data for confirmatory
validation in real studies. The example reuses simulated data only to
demonstrate the API. Ordinal invariance uses Wu and Estabrook
identification, with cumulative threshold, loading and intercept
constraints. For binary items, additional identification considerations
apply; this interface does not fit their invariance sequence. The
optional residual stage is not required automatically. Do not compare
means without substantive evidence and appropriate measurement
equivalence.

#### Análise fatorial e invariância

A AFE utiliza MINRES ou ULS, com rotação ortogonal ou oblíqua. A AFC
ordinal utiliza WLSMV ou DWLS e apresenta separadamente os índices de
ajuste convencionais, escalonados e corrigidos. AVE e HTMT2 são
diagnósticos descritivos, não provas de validade. A análise paralela
preserva as frequências marginais por permutação independente dos itens.
A invariância ordinal utiliza a identificação de Wu e Estabrook. Não há
seleção automática de itens, número de fatores ou invariância parcial. A
ausência de categorias em algum grupo impede o ajuste. Para amostras
pequenas, avaliar esparsidade, convergência, precisão e planejamento por
simulação, sem tamanho mínimo universal.

### Item response theory and differential item functioning

The optional `mirt` engine ([Chalmers 2012](#ref-chalmers2012)) supports
binary Rasch, 1PL, 2PL and 3PL, ordinal GRM, PCM and GPCM. The Rasch
parameterization fixes slopes and estimates the latent variance; the 1PL
specification is retained separately. The complete-case adapter requires
explicitly ordered levels and every declared category observed. It does
not silently collapse categories. Multidimensional 2PL, GRM and GPCM are
exploratory; their orientation requires separate substantive
interpretation. Small samples, sparse categories and complex models
warrant simulation and sensitivity analysis, not a universal sample-size
rule.

``` r

# Simulated agricultural knowledge responses, not field observations.
set.seed(103)
n <- 600
trait <- rnorm(n)
items <- as.data.frame(setNames(lapply(seq(-1.5, 1.5, length.out=6),
  function(b) ordered(rbinom(n, 1, plogis(trait-b)), levels=0:1)),
  paste0("q", 1:6)))
fit <- form_rasch(items, names(items))
fit$metadata
#> $model
#> [1] "Rasch"
#> 
#> $itemtype
#> [1] "Rasch"
#> 
#> $dimensions
#> [1] 1
#> 
#> $method
#> [1] "EM"
#> 
#> $n_total
#> [1] 600
#> 
#> $n_complete
#> [1] 600
#> 
#> $n_items
#> [1] 6
#> 
#> $items
#> [1] "q1" "q2" "q3" "q4" "q5" "q6"
#> 
#> $cycles
#> [1] 1000
#> 
#> $SE
#> [1] FALSE
#> 
#> $seed
#> [1] 123
#> 
#> $converged
#> [1] TRUE
#> 
#> $admissible
#> [1] TRUE
#> 
#> $sparse_categories
#> [1] 0
#> 
#> $engine_version
#> [1] "1.49"
form_table(fit, language="pt-BR")
#> $raw
#> $raw$irt_parameters
#>    group item class name parnum      value lbound ubound   est const nconst
#> 1    all   q1  dich   a1      1  1.0000000   -Inf    Inf FALSE  none   none
#> 2    all   q1  dich    d      2  1.5032538   -Inf    Inf  TRUE  none   none
#> 3    all   q1  dich    g      3  0.0000000      0      1 FALSE  none   none
#> 4    all   q1  dich    u      4  1.0000000      0      1 FALSE  none   none
#> 5    all   q2  dich   a1      5  1.0000000   -Inf    Inf FALSE  none   none
#> 6    all   q2  dich    d      6  0.8788965   -Inf    Inf  TRUE  none   none
#> 7    all   q2  dich    g      7  0.0000000      0      1 FALSE  none   none
#> 8    all   q2  dich    u      8  1.0000000      0      1 FALSE  none   none
#> 9    all   q3  dich   a1      9  1.0000000   -Inf    Inf FALSE  none   none
#> 10   all   q3  dich    d     10  0.2409744   -Inf    Inf  TRUE  none   none
#> 11   all   q3  dich    g     11  0.0000000      0      1 FALSE  none   none
#> 12   all   q3  dich    u     12  1.0000000      0      1 FALSE  none   none
#> 13   all   q4  dich   a1     13  1.0000000   -Inf    Inf FALSE  none   none
#> 14   all   q4  dich    d     14 -0.3758092   -Inf    Inf  TRUE  none   none
#> 15   all   q4  dich    g     15  0.0000000      0      1 FALSE  none   none
#> 16   all   q4  dich    u     16  1.0000000      0      1 FALSE  none   none
#> 17   all   q5  dich   a1     17  1.0000000   -Inf    Inf FALSE  none   none
#> 18   all   q5  dich    d     18 -0.8680796   -Inf    Inf  TRUE  none   none
#> 19   all   q5  dich    g     19  0.0000000      0      1 FALSE  none   none
#> 20   all   q5  dich    u     20  1.0000000      0      1 FALSE  none   none
#> 21   all   q6  dich   a1     21  1.0000000   -Inf    Inf FALSE  none   none
#> 22   all   q6  dich    d     22 -1.4255244   -Inf    Inf  TRUE  none   none
#> 23   all   q6  dich    g     23  0.0000000      0      1 FALSE  none   none
#> 24   all   q6  dich    u     24  1.0000000      0      1 FALSE  none   none
#>    prior.type prior_1 prior_2
#> 1        none     NaN     NaN
#> 2        none     NaN     NaN
#> 3        none     NaN     NaN
#> 4        none     NaN     NaN
#> 5        none     NaN     NaN
#> 6        none     NaN     NaN
#> 7        none     NaN     NaN
#> 8        none     NaN     NaN
#> 9        none     NaN     NaN
#> 10       none     NaN     NaN
#> 11       none     NaN     NaN
#> 12       none     NaN     NaN
#> 13       none     NaN     NaN
#> 14       none     NaN     NaN
#> 15       none     NaN     NaN
#> 16       none     NaN     NaN
#> 17       none     NaN     NaN
#> 18       none     NaN     NaN
#> 19       none     NaN     NaN
#> 20       none     NaN     NaN
#> 21       none     NaN     NaN
#> 22       none     NaN     NaN
#> 23       none     NaN     NaN
#> 24       none     NaN     NaN
#> 
#> $raw$irt_latent_parameters
#>    group  item     class   name parnum     value lbound ubound   est const
#> 25   all GROUP GroupPars MEAN_1     25 0.0000000   -Inf    Inf FALSE  none
#> 26   all GROUP GroupPars COV_11     26 0.9179572  1e-04    Inf  TRUE  none
#>    nconst prior.type prior_1 prior_2
#> 25   none       none     NaN     NaN
#> 26   none       none     NaN     NaN
#> 
#> $raw$irt_categories
#>    item score label   n proportion
#> 1    q1     0     0 131  0.2183333
#> 2    q1     1     1 469  0.7816667
#> 3    q2     0     0 194  0.3233333
#> 4    q2     1     1 406  0.6766667
#> 5    q3     0     0 270  0.4500000
#> 6    q3     1     1 330  0.5500000
#> 7    q4     0     0 347  0.5783333
#> 8    q4     1     1 253  0.4216667
#> 9    q5     0     0 405  0.6750000
#> 10   q5     1     1 195  0.3250000
#> 11   q6     0     0 462  0.7700000
#> 12   q6     1     1 138  0.2300000
#> 
#> $raw$irt_log
#>   diagnostic success error warning
#> 1        fit    TRUE  <NA>    <NA>
#> 
#> 
#> $display
#> $display$irt_parameters
#>    group item class name parnum  value lbound ubound   est const nconst
#> 1    all   q1  dich   a1      1  1,000   -Inf    Inf FALSE  none   none
#> 2    all   q1  dich    d      2  1,503   -Inf    Inf  TRUE  none   none
#> 3    all   q1  dich    g      3  0,000  0,000  1,000 FALSE  none   none
#> 4    all   q1  dich    u      4  1,000  0,000  1,000 FALSE  none   none
#> 5    all   q2  dich   a1      5  1,000   -Inf    Inf FALSE  none   none
#> 6    all   q2  dich    d      6  0,879   -Inf    Inf  TRUE  none   none
#> 7    all   q2  dich    g      7  0,000  0,000  1,000 FALSE  none   none
#> 8    all   q2  dich    u      8  1,000  0,000  1,000 FALSE  none   none
#> 9    all   q3  dich   a1      9  1,000   -Inf    Inf FALSE  none   none
#> 10   all   q3  dich    d     10  0,241   -Inf    Inf  TRUE  none   none
#> 11   all   q3  dich    g     11  0,000  0,000  1,000 FALSE  none   none
#> 12   all   q3  dich    u     12  1,000  0,000  1,000 FALSE  none   none
#> 13   all   q4  dich   a1     13  1,000   -Inf    Inf FALSE  none   none
#> 14   all   q4  dich    d     14 -0,376   -Inf    Inf  TRUE  none   none
#> 15   all   q4  dich    g     15  0,000  0,000  1,000 FALSE  none   none
#> 16   all   q4  dich    u     16  1,000  0,000  1,000 FALSE  none   none
#> 17   all   q5  dich   a1     17  1,000   -Inf    Inf FALSE  none   none
#> 18   all   q5  dich    d     18 -0,868   -Inf    Inf  TRUE  none   none
#> 19   all   q5  dich    g     19  0,000  0,000  1,000 FALSE  none   none
#> 20   all   q5  dich    u     20  1,000  0,000  1,000 FALSE  none   none
#> 21   all   q6  dich   a1     21  1,000   -Inf    Inf FALSE  none   none
#> 22   all   q6  dich    d     22 -1,426   -Inf    Inf  TRUE  none   none
#> 23   all   q6  dich    g     23  0,000  0,000  1,000 FALSE  none   none
#> 24   all   q6  dich    u     24  1,000  0,000  1,000 FALSE  none   none
#>    prior.type prior_1 prior_2
#> 1        none      NA      NA
#> 2        none      NA      NA
#> 3        none      NA      NA
#> 4        none      NA      NA
#> 5        none      NA      NA
#> 6        none      NA      NA
#> 7        none      NA      NA
#> 8        none      NA      NA
#> 9        none      NA      NA
#> 10       none      NA      NA
#> 11       none      NA      NA
#> 12       none      NA      NA
#> 13       none      NA      NA
#> 14       none      NA      NA
#> 15       none      NA      NA
#> 16       none      NA      NA
#> 17       none      NA      NA
#> 18       none      NA      NA
#> 19       none      NA      NA
#> 20       none      NA      NA
#> 21       none      NA      NA
#> 22       none      NA      NA
#> 23       none      NA      NA
#> 24       none      NA      NA
#> 
#> $display$irt_latent_parameters
#>    group  item     class   name parnum value    lbound ubound   est const
#> 25   all GROUP GroupPars MEAN_1     25 0,000      -Inf    Inf FALSE  none
#> 26   all GROUP GroupPars COV_11     26 0,918 1,000e-04    Inf  TRUE  none
#>    nconst prior.type prior_1 prior_2
#> 25   none       none      NA      NA
#> 26   none       none      NA      NA
#> 
#> $display$irt_categories
#>    item score label   n proportion
#> 1    q1     0     0 131      0,218
#> 2    q1     1     1 469      0,782
#> 3    q2     0     0 194      0,323
#> 4    q2     1     1 406      0,677
#> 5    q3     0     0 270      0,450
#> 6    q3     1     1 330      0,550
#> 7    q4     0     0 347      0,578
#> 8    q4     1     1 253      0,422
#> 9    q5     0     0 405      0,675
#> 10   q5     1     1 195      0,325
#> 11   q6     0     0 462      0,770
#> 12   q6     1     1 138      0,230
#> 
#> $display$irt_log
#>   diagnostic success error warning
#> 1        fit    TRUE    NA      NA
#> 
#> 
#> $captions
#>                                  irt_parameters 
#>                 "Parâmetros dos itens no motor" 
#>                           irt_latent_parameters 
#>            "Parâmetros da distribuição latente" 
#>                                  irt_categories 
#> "Frequências de categorias nos casos completos" 
#>                                         irt_log 
#>                            "Registro do ajuste" 
#> 
#> $notes
#>  [1] "Convergência e parâmetros finitos constituem uma triagem preliminar, não validação."                                          
#>  [2] "Identificadores técnicos preservados; NA indica indisponibilidade. O arredondamento de exibição não altera o resultado bruto."
#>  [3] "source_class = agri_form_irt"                                                                                                 
#>  [4] "irt.model = Rasch"                                                                                                            
#>  [5] "irt.itemtype = Rasch"                                                                                                         
#>  [6] "irt.dimensions = 1"                                                                                                           
#>  [7] "irt.method = EM"                                                                                                              
#>  [8] "irt.n_total = 600"                                                                                                            
#>  [9] "irt.n_complete = 600"                                                                                                         
#> [10] "irt.n_items = 6"                                                                                                              
#> [11] "irt.items = q1, q2, q3, q4, q5, q6"                                                                                           
#> [12] "irt.cycles = 1000"                                                                                                            
#> [13] "irt.SE = FALSE"                                                                                                               
#> [14] "irt.seed = 123"                                                                                                               
#> [15] "irt.converged = TRUE"                                                                                                         
#> [16] "irt.admissible = TRUE"                                                                                                        
#> [17] "irt.sparse_categories = 0"                                                                                                    
#> [18] "irt.engine_version = 1.49"                                                                                                    
#> [19] "presentation.language = pt-BR"                                                                                                
#> [20] "presentation.digits = 3"                                                                                                      
#> [21] "presentation.decimal_mark = ,"                                                                                                
#> [22] "presentation.include_individuals = FALSE"                                                                                     
#> 
#> $metadata
#> $metadata$source_class
#> [1] "agri_form_irt"
#> 
#> $metadata$irt
#> $metadata$irt$model
#> [1] "Rasch"
#> 
#> $metadata$irt$itemtype
#> [1] "Rasch"
#> 
#> $metadata$irt$dimensions
#> [1] 1
#> 
#> $metadata$irt$method
#> [1] "EM"
#> 
#> $metadata$irt$n_total
#> [1] 600
#> 
#> $metadata$irt$n_complete
#> [1] 600
#> 
#> $metadata$irt$n_items
#> [1] 6
#> 
#> $metadata$irt$items
#> [1] "q1" "q2" "q3" "q4" "q5" "q6"
#> 
#> $metadata$irt$cycles
#> [1] 1000
#> 
#> $metadata$irt$SE
#> [1] FALSE
#> 
#> $metadata$irt$seed
#> [1] 123
#> 
#> $metadata$irt$converged
#> [1] TRUE
#> 
#> $metadata$irt$admissible
#> [1] TRUE
#> 
#> $metadata$irt$sparse_categories
#> [1] 0
#> 
#> $metadata$irt$engine_version
#> [1] "1.49"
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
fit2 <- form_irt(items, names(items), model="2PL")
form_itemfit(fit2)
#> $itemfit
#>   item       S_X2 df.S_X2 RMSEA.S_X2      p.S_X2 p_adjusted
#> 1   q1  2.0996640       3 0.00000000 0.551980737 1.00000000
#> 2   q2  5.6339597       3 0.03828517 0.130842307 0.60611560
#> 3   q3  0.8789024       3 0.00000000 0.830515931 1.00000000
#> 4   q4  1.1024026       3 0.00000000 0.776494107 1.00000000
#> 5   q5 13.0133804       3 0.07464768 0.004607759 0.02764655
#> 6   q6  5.8101128       3 0.03954466 0.121223120 0.60611560
#> 
#> $local_dependence
#>    item1 item2          q3  centered_q3
#> 1     q1    q2 -0.04759400  0.052030469
#> 2     q1    q3 -0.13465047 -0.035025998
#> 3     q2    q3 -0.08532735  0.014297119
#> 4     q1    q4 -0.10228402 -0.002659548
#> 5     q2    q4 -0.12225814 -0.022633662
#> 6     q3    q4 -0.11794167 -0.018317197
#> 7     q1    q5 -0.11217635 -0.012551878
#> 8     q2    q5 -0.11445100 -0.014826527
#> 9     q3    q5 -0.08411437  0.015510102
#> 10    q4    q5 -0.08738415  0.012240322
#> 11    q1    q6 -0.12579430 -0.026169832
#> 12    q2    q6 -0.08937766  0.010246808
#> 13    q3    q6 -0.07359125  0.026033221
#> 14    q4    q6 -0.12513272 -0.025508245
#> 15    q5    q6 -0.07228963  0.027334847
#> 
#> $overall
#>             M2 df         p RMSEA RMSEA_5  RMSEA_95      SRMSR      TLI CFI
#> stats 6.360832  9 0.7033317     0       0 0.0351819 0.02309923 1.025262   1
#> 
#> $diagnostic_log
#>   diagnostic success error warning
#> 1       S_X2    TRUE  <NA>    <NA>
#> 2         Q3    TRUE  <NA>    <NA>
#> 3         C2    TRUE  <NA>    <NA>
#> 
#> $metadata
#> $metadata$model
#> [1] "2PL"
#> 
#> $metadata$itemtype
#> [1] "2PL"
#> 
#> $metadata$dimensions
#> [1] 1
#> 
#> $metadata$method
#> [1] "EM"
#> 
#> $metadata$n_total
#> [1] 600
#> 
#> $metadata$n_complete
#> [1] 600
#> 
#> $metadata$n_items
#> [1] 6
#> 
#> $metadata$items
#> [1] "q1" "q2" "q3" "q4" "q5" "q6"
#> 
#> $metadata$cycles
#> [1] 1000
#> 
#> $metadata$SE
#> [1] FALSE
#> 
#> $metadata$seed
#> [1] 123
#> 
#> $metadata$converged
#> [1] TRUE
#> 
#> $metadata$admissible
#> [1] TRUE
#> 
#> $metadata$sparse_categories
#> [1] 0
#> 
#> $metadata$engine_version
#> [1] "1.49"
#> 
#> $metadata$adjust
#> [1] "holm"
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_itemfit"
form_plot_irt(fit2, "trace", language="pt-BR")
```

![](v11-missing-multiselect-likert_files/figure-html/irt-09e-1.png)

``` r

form_plot_irt(fit2, "test_information")
```

![](v11-missing-multiselect-likert_files/figure-html/irt-09e-2.png)

``` r

score <- form_irt_scores(fit2)
# Individual scores are not included by default in publication tables.
form_table(score)
#> $raw
#> $raw$irt_score_count
#>   n_complete
#> 1        600
#> 
#> $raw$irt_log
#>   diagnostic success error warning
#> 1     scores    TRUE  <NA>    <NA>
#> 
#> 
#> $display
#> $display$irt_score_count
#>   n_complete
#> 1        600
#> 
#> $display$irt_log
#>   diagnostic success error warning
#> 1     scores    TRUE    NA      NA
#> 
#> 
#> $captions
#>                irt_score_count                        irt_log 
#> "Number of scored respondents"                  "Scoring log" 
#> 
#> $notes
#>  [1] "Individual scores require explicit authorization. Score uncertainty excludes item calibration uncertainty." 
#>  [2] "Technical identifiers are preserved; NA means unavailable. Display rounding does not change the raw result."
#>  [3] "source_class = agri_form_irt_scores"                                                                        
#>  [4] "irt.model = 2PL"                                                                                            
#>  [5] "irt.itemtype = 2PL"                                                                                         
#>  [6] "irt.dimensions = 1"                                                                                         
#>  [7] "irt.method = EM"                                                                                            
#>  [8] "irt.n_total = 600"                                                                                          
#>  [9] "irt.n_complete = 600"                                                                                       
#> [10] "irt.n_items = 6"                                                                                            
#> [11] "irt.items = q1, q2, q3, q4, q5, q6"                                                                         
#> [12] "irt.cycles = 1000"                                                                                          
#> [13] "irt.SE = FALSE"                                                                                             
#> [14] "irt.seed = 123"                                                                                             
#> [15] "irt.converged = TRUE"                                                                                       
#> [16] "irt.admissible = TRUE"                                                                                      
#> [17] "irt.sparse_categories = 0"                                                                                  
#> [18] "irt.engine_version = 1.49"                                                                                  
#> [19] "irt.score_method = EAP"                                                                                     
#> [20] "presentation.language = en"                                                                                 
#> [21] "presentation.digits = 3"                                                                                    
#> [22] "presentation.decimal_mark = ."                                                                              
#> [23] "presentation.include_individuals = FALSE"                                                                   
#> 
#> $metadata
#> $metadata$source_class
#> [1] "agri_form_irt_scores"
#> 
#> $metadata$irt
#> $metadata$irt$model
#> [1] "2PL"
#> 
#> $metadata$irt$itemtype
#> [1] "2PL"
#> 
#> $metadata$irt$dimensions
#> [1] 1
#> 
#> $metadata$irt$method
#> [1] "EM"
#> 
#> $metadata$irt$n_total
#> [1] 600
#> 
#> $metadata$irt$n_complete
#> [1] 600
#> 
#> $metadata$irt$n_items
#> [1] 6
#> 
#> $metadata$irt$items
#> [1] "q1" "q2" "q3" "q4" "q5" "q6"
#> 
#> $metadata$irt$cycles
#> [1] 1000
#> 
#> $metadata$irt$SE
#> [1] FALSE
#> 
#> $metadata$irt$seed
#> [1] 123
#> 
#> $metadata$irt$converged
#> [1] TRUE
#> 
#> $metadata$irt$admissible
#> [1] TRUE
#> 
#> $metadata$irt$sparse_categories
#> [1] 0
#> 
#> $metadata$irt$engine_version
#> [1] "1.49"
#> 
#> $metadata$irt$score_method
#> [1] "EAP"
#> 
#> 
#> $metadata$presentation
#> $metadata$presentation$language
#> [1] "en"
#> 
#> $metadata$presentation$digits
#> [1] 3
#> 
#> $metadata$presentation$decimal_mark
#> [1] "."
#> 
#> $metadata$presentation$include_individuals
#> [1] FALSE
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_tables"
items$region <- rep(c("A", "B"), length.out=n)
dif <- form_dif(items, paste0("q", 1:6), group="region",
                anchors=c("q1", "q2", "q3"), reference="A")
form_table(dif)
#> $raw
#> $raw$irt_dif
#>   item       LR df         p p_adjusted success
#> 1   q4 3.734637  2 0.1545375  0.4636125    TRUE
#> 2   q5 1.500293  2 0.4722974  0.9445948    TRUE
#> 3   q6 1.101748  2 0.5764457  0.9445948    TRUE
#> 
#> $raw$irt_groups
#>   group   n
#> 1     A 300
#> 2     B 300
#> 
#> $raw$irt_anchors
#>   item
#> 1   q1
#> 2   q2
#> 3   q3
#> 
#> $raw$irt_log
#>   diagnostic success error warning
#> 1   baseline    TRUE  <NA>    <NA>
#> 2         q4    TRUE  <NA>    <NA>
#> 3         q5    TRUE  <NA>    <NA>
#> 4         q6    TRUE  <NA>    <NA>
#> 
#> 
#> $display
#> $display$irt_dif
#>   item    LR    df     p p_adjusted success
#> 1   q4 3.735 2.000 0.155      0.464    TRUE
#> 2   q5 1.500 2.000 0.472      0.945    TRUE
#> 3   q6 1.102 2.000 0.576      0.945    TRUE
#> 
#> $display$irt_groups
#>   group   n
#> 1     A 300
#> 2     B 300
#> 
#> $display$irt_anchors
#>   item
#> 1   q1
#> 2   q2
#> 3   q3
#> 
#> $display$irt_log
#>   diagnostic success error warning
#> 1   baseline    TRUE    NA      NA
#> 2         q4    TRUE    NA      NA
#> 3         q5    TRUE    NA      NA
#> 4         q6    TRUE    NA      NA
#> 
#> 
#> $captions
#>                            irt_dif                         irt_groups 
#> "Joint DIF likelihood-ratio tests"    "Complete respondents by group" 
#>                        irt_anchors                            irt_log 
#>            "Declared anchor items"         "DIF model comparison log" 
#> 
#> $notes
#>  [1] "DIF inference depends on anchors and asymptotic assumptions; no automatic bias classification."             
#>  [2] "Technical identifiers are preserved; NA means unavailable. Display rounding does not change the raw result."
#>  [3] "source_class = agri_form_dif"                                                                               
#>  [4] "irt.model = 2PL"                                                                                            
#>  [5] "irt.reference = A"                                                                                          
#>  [6] "irt.anchors = q1, q2, q3"                                                                                   
#>  [7] "irt.adjust = holm"                                                                                          
#>  [8] "irt.n_total = 600"                                                                                          
#>  [9] "irt.n_complete = 600"                                                                                       
#> [10] "irt.cycles = 1000"                                                                                          
#> [11] "irt.seed = 123"                                                                                             
#> [12] "irt.engine_version = 1.49"                                                                                  
#> [13] "presentation.language = en"                                                                                 
#> [14] "presentation.digits = 3"                                                                                    
#> [15] "presentation.decimal_mark = ."                                                                              
#> [16] "presentation.include_individuals = FALSE"                                                                   
#> 
#> $metadata
#> $metadata$source_class
#> [1] "agri_form_dif"
#> 
#> $metadata$irt
#> $metadata$irt$model
#> [1] "2PL"
#> 
#> $metadata$irt$reference
#> [1] "A"
#> 
#> $metadata$irt$anchors
#> [1] "q1" "q2" "q3"
#> 
#> $metadata$irt$adjust
#> [1] "holm"
#> 
#> $metadata$irt$n_total
#> [1] 600
#> 
#> $metadata$irt$n_complete
#> [1] 600
#> 
#> $metadata$irt$cycles
#> [1] 1000
#> 
#> $metadata$irt$seed
#> [1] 123
#> 
#> $metadata$irt$engine_version
#> [1] "1.49"
#> 
#> 
#> $metadata$presentation
#> $metadata$presentation$language
#> [1] "en"
#> 
#> $metadata$presentation$digits
#> [1] 3
#> 
#> $metadata$presentation$decimal_mark
#> [1] "."
#> 
#> $metadata$presentation$include_individuals
#> [1] FALSE
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_tables"
```

#### Teoria de Resposta ao Item e DIF

Os modelos são ajustados por máxima verossimilhança marginal com `mirt`.
O modelo Rasch e o PCM não correspondem a uma implementação de máxima
verossimilhança condicional. S-X2 e C2 podem ficar indisponíveis em
tabelas esparsas. O Q3 centrado descreve a dependência local e não
constitui teste com limiar universal. Os escores EAP ou MAP e seus erros
são condicionais à calibração dos itens; a incerteza dos parâmetros dos
itens não está incorporada. Os testes conjuntos DIF comparam modelos
aninhados com âncoras explicitamente justificadas. Não separam
automaticamente DIF uniforme e não uniforme, nem comprovam viés. Não há
exclusão automática. Para curvas multidimensionais, a interface gráfica
ainda não fornece cortes ou superfícies; os gráficos disponíveis são
unidimensionais.

### Multiple imputation and missingness sensitivity

Protected semantic and structural cells cannot enter the selected
imputation block, as targets or predictors. Explicitly define the
applicable population and substantive variables. The
independent-respondent FCS adapter ([Buuren and Groothuis-Oudshoorn
2011](#ref-vanbuuren2011)) uses PMM, logistic, polytomous or ordered
regression according to declared types. Review chain traces and engine
events. Observed missingness does not establish MCAR, MAR or MNAR. All
completed-data fits must be admissible; Rubin pooling combines estimates
and variances, not p-values. The optional continuous NARFCS delta
sensitivity model differs from PMM; compare nonzero deltas against the
matched zero-delta normal model. No clipping or silent deletion occurs.

``` r

set.seed(91)
n <- 300
x <- rnorm(n)
z <- data.frame(area=x, advice=factor(sample(c("no","yes"),n,TRUE)),
                adoption=factor(rbinom(n,1,plogis(x))))
z$area[sample(n,40)] <- NA
form_missing_diagnostics(z)
#> $summary
#>   variable   n observed unclassified protected unclassified_prop
#> 1     area 300      260           40         0         0.1333333
#> 2   advice 300      300            0         0         0.0000000
#> 3 adoption 300      300            0         0         0.0000000
#> 
#> $reasons
#> [1] variable Freq    
#> <0 rows> (or 0-length row.names)
#> 
#> $patterns
#>   pattern   n
#> 1     OOO 260
#> 2     MOO  40
#> 
#> $variables
#> [1] "area"     "advice"   "adoption"
#> 
#> $metadata
#> $metadata$pattern_order
#> [1] "area"     "advice"   "adoption"
#> 
#> $metadata$legend
#> [1] "O observed; M unclassified NA; P protected"
#> 
#> 
#> attr(,"class")
#> [1] "agri_missing_diagnostics"
mi <- form_impute_multiple(z,names(z),m=20,maxit=20,seed=91)
form_plot_missing(mi,language="pt-BR")
```

![](v11-missing-multiselect-likert_files/figure-html/mi-09h-1.png)

``` r

form_mi_complete(mi,1)
#> $data
#>              area advice adoption
#> 1    0.0445629152    yes        1
#> 2    0.0215221196    yes        0
#> 3    1.8438759785    yes        1
#> 4    2.4709446839     no        1
#> 5   -0.9070482574    yes        0
#> 6    2.0330929415     no        1
#> 7    0.2177063865    yes        0
#> 8   -0.8354402072     no        0
#> 9    1.9820133391     no        1
#> 10  -0.0406252422    yes        0
#> 11  -0.8539342233    yes        1
#> 12  -0.8534802354     no        1
#> 13  -0.6578305224    yes        0
#> 14   0.0837062585     no        0
#> 15  -0.9603762729    yes        0
#> 16  -0.6506927712    yes        0
#> 17  -0.4218496177    yes        0
#> 18   0.4866033402    yes        1
#> 19   2.0784716848     no        1
#> 20  -1.3761591557     no        0
#> 21  -0.6895401902    yes        0
#> 22   1.3361492593    yes        1
#> 23   1.2687662634     no        1
#> 24  -0.8354402072     no        0
#> 25  -1.3116143760     no        1
#> 26   0.8211556055    yes        1
#> 27   0.3340969593     no        1
#> 28  -2.5512562904    yes        0
#> 29  -0.2784223836    yes        1
#> 30   2.3829109038     no        1
#> 31   0.4075044824    yes        1
#> 32  -0.6961187951     no        0
#> 33   0.6411334518     no        0
#> 34  -1.1322751078    yes        1
#> 35  -0.7011789937    yes        0
#> 36   1.2831478569    yes        1
#> 37  -2.0060592162    yes        0
#> 38   0.3498026637     no        0
#> 39  -1.9726394672     no        0
#> 40   0.0628590852     no        0
#> 41   0.4075362714     no        0
#> 42   0.2183965331    yes        1
#> 43   0.0365518642    yes        1
#> 44  -0.1561153713    yes        0
#> 45  -0.1837077707     no        0
#> 46   1.3734537950    yes        1
#> 47  -0.5350436526     no        1
#> 48   1.9820133391     no        1
#> 49   0.3610207191    yes        0
#> 50   0.2186640103    yes        0
#> 51  -2.6089798190     no        0
#> 52  -0.9928506094     no        1
#> 53  -1.6131741711     no        0
#> 54  -0.6355448880     no        0
#> 55  -0.1911057429    yes        0
#> 56   0.2472600874     no        0
#> 57  -1.8204649054    yes        0
#> 58  -1.5347231726     no        0
#> 59  -0.0687123210    yes        1
#> 60   0.4081576134     no        0
#> 61  -2.2082850808    yes        0
#> 62   1.9611834903     no        1
#> 63   0.0300975338     no        0
#> 64   0.8044027938     no        1
#> 65  -0.4038826372    yes        0
#> 66  -0.0838099355    yes        0
#> 67  -0.1989794114     no        0
#> 68   1.3523635453    yes        1
#> 69   0.6004439779     no        1
#> 70   1.1078596261     no        1
#> 71   0.2533544165     no        0
#> 72  -0.3045266865    yes        1
#> 73   1.2383789113     no        1
#> 74   2.1538027009     no        1
#> 75  -1.1591074880    yes        0
#> 76  -1.3761591557     no        0
#> 77   1.2097405896     no        0
#> 78   0.6804577386    yes        0
#> 79  -1.8976197499     no        0
#> 80  -0.4216376814    yes        0
#> 81  -0.0988843422     no        0
#> 82   0.5175376153    yes        1
#> 83   0.8273384620    yes        1
#> 84  -1.8678413823     no        1
#> 85  -1.5347231726     no        0
#> 86   1.1208910286    yes        0
#> 87  -0.6842886752    yes        0
#> 88   0.7135277349    yes        0
#> 89  -1.1878075775    yes        1
#> 90  -0.8098664975    yes        1
#> 91  -0.7171631890    yes        0
#> 92   0.3610207191    yes        0
#> 93  -1.4216477392    yes        0
#> 94  -0.7812862387    yes        0
#> 95  -0.5794132357     no        0
#> 96  -0.5344158552    yes        0
#> 97   0.3564954976    yes        0
#> 98   1.5081341222    yes        0
#> 99   0.4475212569     no        1
#> 100  0.7185689831    yes        1
#> 101  0.2824463419    yes        0
#> 102 -0.0313892509    yes        0
#> 103 -0.9588782996    yes        0
#> 104 -0.0406252422    yes        0
#> 105 -1.7277299651    yes        1
#> 106  0.1194909076     no        0
#> 107 -0.0711969263     no        1
#> 108 -1.4156588226     no        0
#> 109  0.5304516248    yes        1
#> 110  2.3546344376    yes        1
#> 111 -0.7052672713     no        0
#> 112 -1.3239225215     no        1
#> 113  0.0361454701     no        0
#> 114  1.0666970325     no        1
#> 115 -0.0514036350     no        0
#> 116 -1.1354270690    yes        0
#> 117  0.5226393559     no        0
#> 118  0.0049674735    yes        0
#> 119 -1.5690254188    yes        0
#> 120  0.8540036659     no        1
#> 121 -0.2614246306     no        1
#> 122 -0.6012579086     no        0
#> 123 -0.0967137353     no        0
#> 124 -0.2729847911     no        0
#> 125 -0.8703816569     no        0
#> 126 -0.4038826372    yes        0
#> 127  1.6405419637     no        1
#> 128  0.0471447658     no        0
#> 129  0.1124774356     no        0
#> 130 -1.1556847455     no        1
#> 131  0.0227585929    yes        1
#> 132 -0.5680763085     no        0
#> 133 -0.3499121849     no        0
#> 134 -1.3761591557     no        0
#> 135 -0.6978903109    yes        1
#> 136 -2.5512562904    yes        0
#> 137  0.4937076817     no        0
#> 138 -0.4787738499    yes        1
#> 139  0.5298773387    yes        1
#> 140  0.5935314985    yes        1
#> 141 -1.6096631792    yes        0
#> 142 -0.2599159916    yes        0
#> 143  1.3657882065     no        0
#> 144  0.2182902807    yes        0
#> 145  1.1189604321    yes        1
#> 146  0.1686963293    yes        1
#> 147 -0.0002507236     no        1
#> 148 -0.5434761081     no        0
#> 149 -0.4464845157    yes        1
#> 150  0.5367265810    yes        1
#> 151 -1.8921821879    yes        0
#> 152 -0.1549910955     no        1
#> 153  1.0909382207     no        1
#> 154 -1.3058741360     no        1
#> 155  0.6540988196     no        1
#> 156  0.5208657388    yes        1
#> 157 -0.2706654755     no        1
#> 158  1.7535229847     no        1
#> 159 -1.6288712544     no        0
#> 160  0.4866033402    yes        1
#> 161  1.0628992779    yes        0
#> 162  0.1534008875    yes        1
#> 163  1.3388649793     no        1
#> 164  2.0827253780    yes        1
#> 165  1.4617585701    yes        0
#> 166 -1.5694859403     no        0
#> 167  1.1256616467     no        1
#> 168  1.3734537950    yes        1
#> 169 -0.3135464522    yes        1
#> 170 -0.9636666496     no        1
#> 171  1.8336799225     no        1
#> 172  0.3352261228    yes        0
#> 173  0.7417336664    yes        1
#> 174 -0.6842886752    yes        0
#> 175  0.5172647011     no        1
#> 176 -0.5236442539     no        1
#> 177 -0.7811861559    yes        1
#> 178 -1.7183897256     no        0
#> 179  1.1078596261     no        1
#> 180 -0.9144022878    yes        1
#> 181  1.3223108528     no        1
#> 182 -0.2878504300    yes        0
#> 183 -0.0711630690    yes        0
#> 184  0.8211556055    yes        1
#> 185 -1.2090292441    yes        0
#> 186 -0.7441370877    yes        0
#> 187 -1.1550931847    yes        0
#> 188 -0.0797333657    yes        0
#> 189  1.4628945358     no        1
#> 190 -0.7011789937    yes        0
#> 191 -2.3032223358    yes        0
#> 192 -0.8703816569     no        0
#> 193 -0.7126275807     no        1
#> 194  1.3654060988     no        0
#> 195  0.3342853064    yes        0
#> 196  0.4937076817     no        0
#> 197  0.8161256199     no        1
#> 198 -0.3087214608     no        1
#> 199  0.7336845934    yes        1
#> 200  0.0038889562     no        1
#> 201  1.4879150394    yes        0
#> 202 -0.2599159916    yes        0
#> 203 -0.5344158552    yes        0
#> 204 -0.1330591143     no        1
#> 205 -1.3523917181     no        0
#> 206 -1.2090292441    yes        0
#> 207 -0.2271379027    yes        0
#> 208 -1.0150127637    yes        0
#> 209 -1.0101333478    yes        1
#> 210 -0.6399200127     no        0
#> 211  0.5696390687    yes        1
#> 212  1.0975084195    yes        1
#> 213  1.0260984517     no        1
#> 214  1.4666873061     no        0
#> 215  0.1505014259     no        0
#> 216 -0.4091168135     no        0
#> 217  2.6937267545    yes        1
#> 218  0.1667739257     no        1
#> 219 -0.2652647243     no        1
#> 220 -2.2438880748     no        0
#> 221 -1.7562722465     no        0
#> 222  1.5009351521    yes        1
#> 223 -0.4850494900    yes        0
#> 224  0.2255981305    yes        1
#> 225  0.3610207191    yes        0
#> 226  1.7784051457     no        1
#> 227  0.0300975338     no        0
#> 228  0.4361213280     no        1
#> 229 -1.4813389334    yes        0
#> 230  0.5344005313    yes        1
#> 231 -0.8982489147    yes        0
#> 232  0.5271092368    yes        1
#> 233 -0.9945990359     no        0
#> 234 -0.9222426871    yes        1
#> 235  1.1981247450     no        1
#> 236  0.2906799534    yes        1
#> 237  2.0631599442    yes        1
#> 238  0.6915820630     no        1
#> 239 -0.5350436526     no        1
#> 240 -0.9416307271    yes        1
#> 241  0.1266366132    yes        0
#> 242  0.7918231039    yes        1
#> 243 -1.2403407399    yes        0
#> 244  1.7148232925    yes        1
#> 245  0.1686963293    yes        1
#> 246 -0.2205940824     no        1
#> 247 -1.7277299651    yes        1
#> 248 -0.5864012639    yes        1
#> 249  0.1139483259    yes        1
#> 250 -1.1550931847    yes        0
#> 251  0.9021350848    yes        0
#> 252 -0.1074714229     no        0
#> 253 -0.4451886313     no        0
#> 254  1.2687662634     no        1
#> 255 -2.7812112256     no        0
#> 256  0.4617542578     no        1
#> 257  1.0405794578    yes        1
#> 258  0.9900147816    yes        0
#> 259 -0.4892707030    yes        0
#> 260  0.5262977275     no        1
#> 261 -0.9661569567     no        1
#> 262  1.8336799225     no        1
#> 263 -1.4416660871    yes        0
#> 264 -0.4451886313     no        0
#> 265  0.5825163244    yes        1
#> 266  0.1088829734     no        1
#> 267  0.4023437070     no        1
#> 268 -0.6578305224    yes        0
#> 269 -0.8386217102    yes        0
#> 270 -1.1055939138    yes        0
#> 271 -0.3390099959    yes        1
#> 272  1.4784006997     no        1
#> 273  1.3654060988     no        0
#> 274  1.3657882065     no        0
#> 275 -1.1267876946     no        1
#> 276  0.0388687792    yes        1
#> 277  0.3564954976    yes        0
#> 278 -0.3831366827    yes        0
#> 279 -0.3391804286     no        1
#> 280 -0.4451886313     no        0
#> 281 -0.7086622423    yes        1
#> 282  0.7538237743    yes        1
#> 283  1.3352209698    yes        1
#> 284  1.0110382609     no        1
#> 285  0.0240332791    yes        1
#> 286 -0.6903021343    yes        0
#> 287 -1.0919555463    yes        0
#> 288  0.0837062585     no        0
#> 289 -0.5698189879     no        0
#> 290 -0.0977751861    yes        1
#> 291 -1.0674498769     no        1
#> 292 -2.1343051067     no        1
#> 293 -0.7050368007    yes        1
#> 294  2.0784716848     no        1
#> 295  0.0837062585     no        0
#> 296 -1.0150127637    yes        0
#> 297 -0.5698189879     no        0
#> 298  0.7705452965     no        1
#> 299  1.1011122311     no        1
#> 300 -0.0797333657    yes        0
#> 
#> $dictionary
#>   variable question         type n_levels block unit
#> 1     area     <NA> quantitative       NA  <NA> <NA>
#> 2   advice     <NA>       binary        2  <NA> <NA>
#> 3 adoption     <NA>       binary        2  <NA> <NA>
#> 
#> $design
#> NULL
#> 
#> $missing_map
#> NULL
#> 
#> $passive_categories
#> character(0)
#> 
#> $provenance
#> list()
#> 
#> $audit_log
#> $audit_log[[1]]
#> $audit_log[[1]]$action
#> [1] "form_mi_complete"
#> 
#> $audit_log[[1]]$index
#> [1] 1
#> 
#> $audit_log[[1]]$variables
#> [1] "area"     "advice"   "adoption"
#> 
#> $audit_log[[1]]$imputed
#>     area   advice adoption 
#>       40        0        0 
#> 
#> $audit_log[[1]]$assumption
#> [1] "MAR working model"
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_data"
pool <- form_mi_regression(mi,adoption~area+advice)
form_table(pool,language="pt-BR")
#> $raw
#> $raw$mi_pooled
#>          term category  role    estimate        se      lower     upper
#> 1 (Intercept)     <NA> logit  0.06927426 0.1875083 -0.2998090 0.4383576
#> 2        area     <NA> logit  0.89697910 0.1443411  0.6127409 1.1812173
#> 3   adviceyes     <NA> logit -0.16808998 0.2564715 -0.6728986 0.3367186
#>         df      p_value     within      between total_variance        fmi
#> 1 283.8350 7.120705e-01 0.03420380 0.0009100646     0.03515936 0.03396134
#> 2 257.7032 2.060975e-09 0.01941733 0.0013495479     0.02083435 0.07516368
#> 3 286.3331 5.127401e-01 0.06431805 0.0013900693     0.06577763 0.02894857
#> 
#> $raw$mi_complete_case
#>          term category   estimate        se      p_value     upper      lower
#> 1 (Intercept)     <NA>  0.2003916 0.1996675 3.155588e-01 0.5917328 -0.1909496
#> 2        area     <NA>  0.8794877 0.1485248 3.190423e-09 1.1705909  0.5883844
#> 3   adviceyes     <NA> -0.1778669 0.2718460 5.129231e-01 0.3549415 -0.7106753
#>    role
#> 1 logit
#> 2 logit
#> 3 logit
#> 
#> 
#> $display
#> $display$mi_pooled
#>          term category  role estimate    se  lower upper      df   p_value
#> 1 (Intercept)       NA logit    0,069 0,188 -0,300 0,438 283,835     0,712
#> 2        area       NA logit    0,897 0,144  0,613 1,181 257,703 2,061e-09
#> 3   adviceyes       NA logit   -0,168 0,256 -0,673 0,337 286,333     0,513
#>   within   between total_variance   fmi
#> 1  0,034 9,101e-04          0,035 0,034
#> 2  0,019     0,001          0,021 0,075
#> 3  0,064     0,001          0,066 0,029
#> 
#> $display$mi_complete_case
#>          term category estimate    se   p_value upper  lower  role
#> 1 (Intercept)       NA    0,200 0,200     0,316 0,592 -0,191 logit
#> 2        area       NA    0,879 0,149 3,190e-09 1,171  0,588 logit
#> 3   adviceyes       NA   -0,178 0,272     0,513 0,355 -0,711 logit
#> 
#> 
#> $captions
#>                                       mi_pooled 
#> "Coeficientes combinados pelas regras de Rubin" 
#>                                mi_complete_case 
#>                "Comparação com casos completos" 
#> 
#> $notes
#>  [1] "Inferência condicionada aos modelos de imputação e análise; comparação com casos completos descritiva."                       
#>  [2] "Identificadores técnicos preservados; NA indica indisponibilidade. O arredondamento de exibição não altera o resultado bruto."
#>  [3] "source_class = agri_mi_regression"                                                                                            
#>  [4] "imputation.m = 20"                                                                                                            
#>  [5] "imputation.n = 300"                                                                                                           
#>  [6] "imputation.k = 3"                                                                                                             
#>  [7] "imputation.family = binary"                                                                                                   
#>  [8] "imputation.conf_level = 0.95"                                                                                                 
#>  [9] "imputation.assumption = MAR working model"                                                                                    
#> [10] "imputation.delta = NULL"                                                                                                      
#> [11] "presentation.language = pt-BR"                                                                                                
#> [12] "presentation.digits = 3"                                                                                                      
#> [13] "presentation.decimal_mark = ,"                                                                                                
#> [14] "presentation.include_individuals = FALSE"                                                                                     
#> 
#> $metadata
#> $metadata$source_class
#> [1] "agri_mi_regression"
#> 
#> $metadata$imputation
#> $metadata$imputation$m
#> [1] 20
#> 
#> $metadata$imputation$n
#> [1] 300
#> 
#> $metadata$imputation$k
#> [1] 3
#> 
#> $metadata$imputation$family
#> [1] "binary"
#> 
#> $metadata$imputation$conf_level
#> [1] 0.95
#> 
#> $metadata$imputation$assumption
#> [1] "MAR working model"
#> 
#> $metadata$imputation$delta
#> NULL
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
sens <- form_missing_sensitivity(z,names(z),adoption~area+advice,
  deltas=list(low=c(area=-0.5),zero=c(area=0),high=c(area=0.5)))
form_plot_missing(sens)
```

![](v11-missing-multiselect-likert_files/figure-html/mi-09h-2.png)

#### Imputação múltipla e sensibilidade

A seleção das variáveis exige justificativa substantiva. As ausências
protegidas não são imputadas nem utilizadas como preditores. Compare as
estimativas dos casos completos e das imputações, considerando a
incerteza dentro e entre conjuntos. A hipótese MAR não é comprovada
pelos padrões observados. O ajuste delta contínuo é uma hipótese de
sensibilidade MNAR, em unidades originais; não estima o mecanismo de
ausência. O cenário delta zero utiliza o mesmo modelo normal dos demais
cenários. Delineamentos complexos e imputações multiníveis ainda não são
suportados.

### Open-ended responses

For the structural topic model engine and its assumptions, see Roberts
et al. ([2019](#ref-roberts2019)).

Tokenization retains accents and removes punctuation, symbols and URLs;
numbers are retained. Stopword removal is opt-in because negation can
change meaning. Inspect the document retention audit and feature
vocabulary. N-grams are built after punctuation removal and may cross
punctuation. A document is one applicable retained answer. Cooccurrence
means presence in the same document, not adjacent words. Lexical CA
compares group token profiles descriptively; token occurrences are not
independent observations. Topic models and document clusters require
substantive interpretation and sensitivity to vocabulary, number of
topics and random starts. Short answers may not contain sufficient topic
information. Do not export potentially identifying words or small-group
summaries without review.

``` r

d <- data.frame(answer=rep(c("solo adubo", "solo calcario", "agua irrigacao",
  "agua chuva", "assistencia credito", "credito cooperativa"),10),
  region=rep(rep(c("A","B","C"),each=2),10))
x <- form_text(d,"answer",language="pt",min_docfreq=2)
s <- form_text_summary(x,top_n=20,min_cooccur=2)
form_table(s,language="pt-BR")
#> $raw
#> $raw$text_audit
#>                   status  n
#> 1              protected  0
#> 2                missing  0
#> 3                  blank  0
#> 4 empty_after_processing  0
#> 5               retained 60
#> 
#> $raw$text_terms
#>          term frequency documents document_prop mean_tfidf
#> 1        agua        20        20     0.3333333  0.1590404
#> 2     credito        20        20     0.3333333  0.1590404
#> 3        solo        20        20     0.3333333  0.1590404
#> 4       adubo        10        10     0.1666667  0.1296919
#> 5 assistencia        10        10     0.1666667  0.1296919
#> 6    calcario        10        10     0.1666667  0.1296919
#> 7       chuva        10        10     0.1666667  0.1296919
#> 8 cooperativa        10        10     0.1666667  0.1296919
#> 9   irrigacao        10        10     0.1666667  0.1296919
#> 
#> $raw$text_edges
#>      from          to documents jaccard
#> 1    solo       adubo        10     0.5
#> 2 credito assistencia        10     0.5
#> 3    solo    calcario        10     0.5
#> 4    agua       chuva        10     0.5
#> 5 credito cooperativa        10     0.5
#> 6    agua   irrigacao        10     0.5
#> 
#> 
#> $display
#> $display$text_audit
#>                   status  n
#> 1              protected  0
#> 2                missing  0
#> 3                  blank  0
#> 4 empty_after_processing  0
#> 5               retained 60
#> 
#> $display$text_terms
#>          term frequency documents document_prop mean_tfidf
#> 1        agua    20,000    20,000         0,333      0,159
#> 2     credito    20,000    20,000         0,333      0,159
#> 3        solo    20,000    20,000         0,333      0,159
#> 4       adubo    10,000    10,000         0,167      0,130
#> 5 assistencia    10,000    10,000         0,167      0,130
#> 6    calcario    10,000    10,000         0,167      0,130
#> 7       chuva    10,000    10,000         0,167      0,130
#> 8 cooperativa    10,000    10,000         0,167      0,130
#> 9   irrigacao    10,000    10,000         0,167      0,130
#> 
#> $display$text_edges
#>      from          to documents jaccard
#> 1    solo       adubo    10,000   0,500
#> 2 credito assistencia    10,000   0,500
#> 3    solo    calcario    10,000   0,500
#> 4    agua       chuva    10,000   0,500
#> 5 credito cooperativa    10,000   0,500
#> 6    agua   irrigacao    10,000   0,500
#> 
#> 
#> $captions
#>                              text_audit                              text_terms 
#>   "Auditoria de retenção de documentos"       "Frequências dos termos e TF-IDF" 
#>                              text_edges 
#> "Arestas de coocorrência por documento" 
#> 
#> $notes
#>  [1] "Análise textual exploratória sem pesos. Termos não são observações independentes. Revise termos, grupos e contagens quanto à privacidade antes de compartilhar."
#>  [2] "Identificadores técnicos preservados; NA indica indisponibilidade. O arredondamento de exibição não altera o resultado bruto."                                  
#>  [3] "source_class = agri_text_summary"                                                                                                                               
#>  [4] "text.text = answer"                                                                                                                                             
#>  [5] "text.language = pt"                                                                                                                                             
#>  [6] "text.stopwords = FALSE"                                                                                                                                         
#>  [7] "text.custom_removed = 0"                                                                                                                                        
#>  [8] "text.ngrams = 1"                                                                                                                                                
#>  [9] "text.min_docfreq = 2"                                                                                                                                           
#> [10] "text.min_termfreq = 2"                                                                                                                                          
#> [11] "text.weighted = FALSE"                                                                                                                                          
#> [12] "text.top_n = 20"                                                                                                                                                
#> [13] "text.min_cooccur = 2"                                                                                                                                           
#> [14] "text.n_documents = 60"                                                                                                                                          
#> [15] "text.n_features = 9"                                                                                                                                            
#> [16] "presentation.language = pt-BR"                                                                                                                                  
#> [17] "presentation.digits = 3"                                                                                                                                        
#> [18] "presentation.decimal_mark = ,"                                                                                                                                  
#> [19] "presentation.include_individuals = FALSE"                                                                                                                       
#> 
#> $metadata
#> $metadata$source_class
#> [1] "agri_text_summary"
#> 
#> $metadata$text
#> $metadata$text$text
#> [1] "answer"
#> 
#> $metadata$text$language
#> [1] "pt"
#> 
#> $metadata$text$stopwords
#> [1] FALSE
#> 
#> $metadata$text$custom_removed
#> [1] 0
#> 
#> $metadata$text$ngrams
#> [1] 1
#> 
#> $metadata$text$min_docfreq
#> [1] 2
#> 
#> $metadata$text$min_termfreq
#> [1] 2
#> 
#> $metadata$text$weighted
#> [1] FALSE
#> 
#> $metadata$text$top_n
#> [1] 20
#> 
#> $metadata$text$min_cooccur
#> [1] 2
#> 
#> $metadata$text$n_documents
#> [1] 60
#> 
#> $metadata$text$n_features
#> [1] 9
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
form_plot_text(s,"network",language="pt-BR")
```

![](v11-missing-multiselect-likert_files/figure-html/text-09k-1.png)

``` r

lex <- form_text_ca(x,d$region,min_group=5)
form_plot_text(lex)
```

![](v11-missing-multiselect-likert_files/figure-html/text-09k-2.png)

``` r

cl <- form_text_cluster(x,k=3)
lda <- form_text_topics(x,k=3,engine="lda",seed=123)
form_plot_text(lda,"topics")
```

![](v11-missing-multiselect-likert_files/figure-html/text-09k-3.png)

``` r

st <- form_text_topics(x,k=3,engine="stm",group=d$region,seed=123)
form_plot_text(st,"groups",language="pt-BR")
```

![](v11-missing-multiselect-likert_files/figure-html/text-09k-4.png)

#### Respostas abertas e mineração textual

Cada documento corresponde a uma resposta aplicável e retida. O corpus
preserva acentos, não realiza tradução nem radicalização e protege
ausências declaradas. A análise é descritiva e não ponderada. A CA
lexical usa contagens de termos, não testes de independência entre
respondentes. O agrupamento usa distância cosseno sobre TF-IDF; LDA e
STM recebem contagens inteiras. As médias de tópicos por grupo não são
efeitos causais nem estimativas inferenciais. Revise palavras raras,
nomes, grupos pequenos e informações pessoais antes de compartilhar
resultados; os limiares de frequência não garantem anonimização. Os
resultados individuais são omitidos das tabelas por padrão.

### Psychometric networks and exploratory graph analysis

Network accuracy and dimensional exploration have different goals
([Epskamp et al. 2018](#ref-epskamp2018); [Golino and Epskamp
2017](#ref-golino2017)).

Networks describe conditional associations among items. For ordinal
ratings use explicit ordered factors or declared levels and polychoric
correlations; do not infer causal influence from centrality. MGM edge
magnitudes are unsigned and are not directly comparable with Gaussian
partial correlations. The following synthetic illustration uses
independent respondents and continuous item scores.

``` r

set.seed(123)
n <- 240
u <- rnorm(n); v <- rnorm(n)
d <- data.frame(soil1=u+rnorm(n), soil2=u+rnorm(n), soil3=u+rnorm(n),
                extension1=v+rnorm(n), extension2=v+rnorm(n), extension3=v+rnorm(n))
net <- form_network(d, names(d), model="glasso")
form_plot_network(net, language="pt-BR")
boot <- form_network_boot(net, B=500, seed=123)
form_table(boot, language="pt-BR")
ega <- form_ega(d, names(d), correlation="pearson")
stability <- form_ega_boot(ega, B=500)
form_plot_network(stability, "dimensions")
efa <- form_efa(d, names(d), nfactors=2, correlation="pearson")
form_ega_compare(ega, efa)
```

Amostras pequenas podem gerar redes vazias, categorias ausentes e
comunidades instáveis. Examine o registro de falhas e a estabilidade; as
frequências de bootstrap condicionam-se aos ajustes bem-sucedidos.
Nenhum item é removido automaticamente. As redes são não ponderadas, de
casos completos independentes. A triagem de redundância por correlação
marginal não equivale à UVA. As correlações de centralidade após
exclusão de casos não são o coeficiente CS.

Bilder, Christopher R., and Thomas M. Loughin. 2004. “Testing for
Marginal Independence Between Two Categorical Variables with Multiple
Responses.” *Biometrics* 60 (1): 241–48.
<https://doi.org/10.1111/j.0006-341X.2004.00147.x>.

Buuren, Stef van, and Karin Groothuis-Oudshoorn. 2011. “mice:
Multivariate Imputation by Chained Equations in R.” *Journal of
Statistical Software*, ahead of print.
<https://doi.org/10.18637/jss.v045.i03>.

Chalmers, R. Philip. 2012. “mirt: A Multidimensional Item Response
Theory Package for the R Environment.” *Journal of Statistical
Software*, ahead of print. <https://doi.org/10.18637/jss.v048.i06>.

Cronbach, Lee J. 1951. “Coefficient Alpha and the Internal Structure of
Tests.” *Psychometrika* 16 (3): 297–334.
<https://doi.org/10.1007/BF02310555>.

Epskamp, Sacha, Denny Borsboom, and Eiko I. Fried. 2018. “Estimating
Psychological Networks and Their Accuracy: A Tutorial Paper.” *Behavior
Research Methods*, ahead of print.
<https://doi.org/10.3758/s13428-017-0862-1>.

Golino, Hudson F., and Sacha Epskamp. 2017. “Exploratory Graph Analysis:
A New Approach for Estimating the Number of Dimensions in Psychological
Research.” *PLOS ONE*, ahead of print.
<https://doi.org/10.1371/journal.pone.0174035>.

Josse, Julie, and François Husson. 2016. “missMDA: A Package for
Handling Missing Values in Multivariate Data Analysis.” *Journal of
Statistical Software* 70 (1): 1–31.
<https://doi.org/10.18637/jss.v070.i01>.

Koziol, Natalie A., and Christopher R. Bilder. 2014. “MRCV: A Package
for Analyzing Categorical Variables with Multiple Response Options.”
*The R Journal* 6 (1): 144–50. <https://doi.org/10.32614/RJ-2014-014>.

Le Roux, Brigitte, and Henry Rouanet. 2010. *Multiple Correspondence
Analysis*. Vol. 163. Quantitative Applications in the Social Sciences.
SAGE Publications. <https://doi.org/10.4135/9781412993906>.

Roberts, Margaret E., Brandon M. Stewart, and Dustin Tingley. 2019.
“stm: An R Package for Structural Topic Models.” *Journal of Statistical
Software*, ahead of print. <https://doi.org/10.18637/jss.v091.i02>.

Rosseel, Yves. 2012. “lavaan: An R Package for Structural Equation
Modeling.” *Journal of Statistical Software*, ahead of print.
<https://doi.org/10.18637/jss.v048.i02>.
