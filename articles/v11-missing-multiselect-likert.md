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

A fourth possibility—an ordinary `NA`—can represent an accidental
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
#> [1] "2026-12-20 15:52:07 UTC"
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

When a special code should become an ordinary missing value without
preserving passive geometry, use the corresponding strategy
deliberately.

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
#> [1] "2026-12-20 15:52:07 UTC"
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
#> [1] "2026-12-20 15:52:07 UTC"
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
measurement theory, and ideally independent validation—not only on the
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

## 34. Final perspective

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

Bilder, Christopher R., and Thomas M. Loughin. 2004. “Testing for
Marginal Independence Between Two Categorical Variables with Multiple
Responses.” *Biometrics* 60 (1): 241–48.
<https://doi.org/10.1111/j.0006-341X.2004.00147.x>.

Cronbach, Lee J. 1951. “Coefficient Alpha and the Internal Structure of
Tests.” *Psychometrika* 16 (3): 297–334.
<https://doi.org/10.1007/BF02310555>.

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
