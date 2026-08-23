# Form Data, Dictionaries, Recoding, Provenance, and Import

## 1. Why data preparation deserves its own vignette

Questionnaire analysis often fails before the first statistical test.
The most damaging errors are frequently semantic rather than
computational: a code is interpreted as a number, a skip pattern is
converted to ordinary missingness, an ordered response loses its order,
two survey waves use the same column name for different questions, or a
data export is overwritten after recoding and the original instrument
can no longer be reconstructed.

`agriFormFlow` treats data preparation as a scientific step. The aim is
not to automate every possible cleaning rule. The aim is to make the
rules explicit, auditable, and reproducible so that a later association
test, CA/MCA map, or survey estimate refers to the intended variable
rather than to an accidental spreadsheet representation.

This principle is consistent with applied categorical-data analysis more
generally: the response scale, sampling mechanism, and coding scheme are
part of the definition of the statistical problem ([Agresti
2018](#ref-agresti2018)). In a questionnaire workflow, metadata provide
the bridge between the instrument and that statistical definition.

## 2. Learning objectives

After this vignette, the reader should be able to:

1.  distinguish variable storage class from scientific measurement
    scale;
2.  use
    [`form_dictionary()`](https://wep69.github.io/agriFormFlow/reference/form_dictionary.md)
    to document questions, blocks, and units;
3.  attach provenance and metadata using
    [`form_data()`](https://wep69.github.io/agriFormFlow/reference/form_data.md);
4.  perform explicit recoding with
    [`form_prepare()`](https://wep69.github.io/agriFormFlow/reference/form_prepare.md)
    while preserving an audit trail;
5.  import local CSV, Excel, SPSS, Stata, and RDS data through one
    interface;
6.  understand how online connectors are integrated without embedding
    credentials in the package;
7.  recognize common preparation errors before they propagate to
    inference;
8.  prepare a clean handoff from instrument metadata to the audit and
    planning stages.

## 3. The raw export is not the analysis dataset

A robust project should usually contain at least three layers:

| Layer | Purpose | Should it be edited manually? |
|----|----|----|
| Raw export | Exact copy of the source system | No |
| Prepared analytical data | Explicit recodes and type declarations | Only through reproducible code |
| Metadata/dictionary | Question text, units, blocks, codes, provenance | Yes, but changes should be versioned |

The raw export is evidence. It should remain unchanged. If a correction
is needed, create a preparation script that records what was changed and
why.

A variable named `Q17` may represent a nominal category, an ordered
rating, a count, a physical measurement, a checkbox indicator, or a
skip-dependent field. Spreadsheet software cannot infer that meaning
reliably.

## 4. Start with a metadata-aware object

``` r

data(farmer_adoption)

f <- form_data(
  farmer_adoption,
  provenance = list(
    source = "synthetic teaching data",
    study = "technology adoption",
    package = "agriFormFlow"
  )
)

f
#> $data
#>           region farm_size   extension adoption soil_test irrigation area_ha
#> 1   Coastal zone     small        none      yes       yes    rainfed    27.2
#> 2       Interior    medium        none       no        no    rainfed    20.9
#> 3       Highland    medium cooperative      yes       yes  sprinkler     2.7
#> 4   Coastal zone    medium        none      yes        no  sprinkler    13.5
#> 5       Highland     small     private      yes        no    rainfed    18.3
#> 6       Interior    medium     private       no        no  sprinkler     4.8
#> 7   Coastal zone    medium      public      yes       yes  sprinkler     6.8
#> 8       Highland     small      public      yes       yes  sprinkler     5.4
#> 9       Highland     small cooperative      yes        no  sprinkler     8.6
#> 10      Highland     small        none       no       yes       drip     8.0
#> 11      Interior    medium     private      yes       yes    rainfed     5.1
#> 12      Interior     small      public      yes       yes       drip    15.1
#> 13      Highland     small        none       no        no    rainfed     9.1
#> 14  Coastal zone     small        none       no       yes    rainfed    51.8
#> 15      Highland     small     private       no       yes    rainfed    27.5
#> 16      Interior     small     private       no       yes  sprinkler    10.1
#> 17  Coastal zone     large cooperative      yes       yes  sprinkler     8.6
#> 18      Highland     small        none       no        no    rainfed    10.5
#> 19  Coastal zone    medium        none       no       yes       drip    27.7
#> 20      Highland     large      public      yes       yes  sprinkler    16.6
#> 21      Highland    medium      public      yes       yes  sprinkler     4.1
#> 22      Interior     small     private       no       yes    rainfed     9.0
#> 23      Highland     small      public       no       yes    rainfed     7.0
#> 24      Interior     small     private       no        no    rainfed    14.6
#> 25      Highland    medium      public      yes        no    rainfed     5.9
#> 26      Interior    medium      public       no        no  sprinkler     8.2
#> 27      Highland     large     private      yes       yes       drip     4.7
#> 28      Highland    medium        none       no        no    rainfed     7.8
#> 29      Interior     small        none      yes        no    rainfed    17.9
#> 30      Interior     small      public      yes       yes  sprinkler     8.5
#> 31      Interior     large cooperative       no       yes  sprinkler    15.3
#> 32      Highland     small cooperative       no       yes    rainfed    17.9
#> 33      Highland     small      public      yes       yes  sprinkler    28.7
#> 34      Interior     small        none      yes        no    rainfed    10.7
#> 35      Highland     small     private      yes       yes       drip    15.7
#> 36      Highland     small      public      yes       yes  sprinkler    19.5
#> 37  Coastal zone     large      public       no       yes  sprinkler     9.6
#> 38      Highland     small     private       no       yes    rainfed     4.9
#> 39  Coastal zone     small      public      yes       yes  sprinkler    37.6
#> 40  Coastal zone    medium cooperative      yes       yes    rainfed    24.1
#> 41      Interior    medium      public      yes       yes  sprinkler     6.7
#> 42  Coastal zone     small      public      yes       yes    rainfed     8.4
#> 43      Interior     small        none       no       yes  sprinkler    43.6
#> 44      Interior    medium     private       no       yes  sprinkler     3.7
#> 45      Interior     small     private       no       yes       drip    20.0
#> 46      Highland     small     private       no       yes       drip     5.8
#> 47      Interior     small     private      yes       yes    rainfed    16.4
#> 48  Coastal zone     small        none       no        no    rainfed    15.5
#> 49  Coastal zone    medium      public      yes       yes    rainfed    25.8
#> 50  Coastal zone     small      public      yes       yes       drip     9.6
#> 51      Interior     small      public       no       yes    rainfed    10.7
#> 52  Coastal zone     large      public       no       yes    rainfed    19.8
#> 53      Highland     small     private       no       yes    rainfed    14.7
#> 54      Highland     small        none      yes        no    rainfed    15.2
#> 55  Coastal zone     small     private       no        no    rainfed     5.9
#> 56      Highland     small        none       no       yes    rainfed     4.7
#> 57  Coastal zone    medium      public       no       yes    rainfed    15.9
#> 58      Highland    medium        none      yes        no    rainfed    52.2
#> 59      Highland     small        none      yes       yes  sprinkler     4.7
#> 60      Highland     small     private      yes       yes  sprinkler    53.0
#> 61      Interior     small     private       no       yes       drip    18.3
#> 62      Interior     small      public       no        no       drip    10.8
#> 63      Highland     large     private      yes       yes       drip    23.7
#> 64      Interior     small      public      yes       yes    rainfed    27.1
#> 65      Highland     small     private      yes        no    rainfed    12.5
#> 66  Coastal zone     small      public      yes       yes  sprinkler     8.0
#> 67      Highland    medium     private       no       yes    rainfed     9.3
#> 68      Highland     large cooperative      yes       yes  sprinkler    14.9
#> 69  Coastal zone     small cooperative      yes       yes    rainfed    83.6
#> 70  Coastal zone     small      public       no       yes    rainfed    21.3
#> 71      Interior     small cooperative      yes       yes    rainfed    36.6
#> 72      Interior     small        none       no        no    rainfed     6.3
#> 73      Highland     large cooperative       no        no    rainfed     5.2
#> 74      Interior     small      public      yes        no    rainfed    30.9
#> 75      Interior     small      public       no       yes    rainfed    16.2
#> 76  Coastal zone    medium      public       no       yes    rainfed    18.3
#> 77  Coastal zone     small cooperative       no        no    rainfed    21.0
#> 78  Coastal zone     small     private       no        no  sprinkler    34.2
#> 79  Coastal zone     large cooperative       no       yes    rainfed    46.1
#> 80      Interior     small      public       no       yes  sprinkler    20.3
#> 81      Highland    medium      public      yes       yes    rainfed    13.2
#> 82  Coastal zone     small      public      yes       yes    rainfed     7.2
#> 83      Interior     small      public       no       yes       drip     2.1
#> 84      Interior     small cooperative       no       yes  sprinkler     3.7
#> 85      Interior     small        none       no        no    rainfed     6.6
#> 86  Coastal zone    medium cooperative       no       yes       drip     5.7
#> 87      Highland     small      public      yes       yes    rainfed     5.2
#> 88  Coastal zone     small      public      yes       yes    rainfed     6.7
#> 89      Interior    medium      public      yes       yes    rainfed    13.5
#> 90      Highland    medium        none      yes        no       drip     8.4
#> 91      Highland     small      public      yes       yes  sprinkler    60.4
#> 92      Interior    medium        none       no        no       drip    28.8
#> 93      Interior     small cooperative       no        no  sprinkler    17.8
#> 94      Interior    medium cooperative       no       yes    rainfed    16.7
#> 95  Coastal zone    medium cooperative       no       yes    rainfed    10.8
#> 96      Highland     small      public       no       yes    rainfed    12.4
#> 97      Highland    medium      public      yes       yes  sprinkler     3.6
#> 98      Interior     small     private      yes       yes       drip    11.2
#> 99      Highland     large      public      yes       yes       drip    16.0
#> 100     Highland     large cooperative       no       yes  sprinkler    45.1
#> 101     Interior     small        none      yes        no    rainfed     7.1
#> 102 Coastal zone     small      public      yes       yes    rainfed    21.6
#> 103     Interior     small      public      yes       yes    rainfed    44.4
#> 104     Highland     small        none      yes        no       drip     5.3
#> 105     Interior     large        none      yes       yes    rainfed    22.4
#> 106     Highland     large      public      yes       yes    rainfed    17.9
#> 107     Highland    medium     private      yes        no    rainfed     6.9
#> 108 Coastal zone    medium cooperative      yes       yes  sprinkler    10.4
#> 109     Interior    medium cooperative       no       yes  sprinkler     8.7
#> 110     Highland     small cooperative       no       yes       drip    13.7
#> 111 Coastal zone     large     private      yes       yes    rainfed    28.1
#> 112     Interior    medium      public      yes       yes       drip    23.4
#> 113     Interior     small      public       no        no       drip     3.9
#> 114     Highland    medium cooperative       no        no  sprinkler     3.7
#> 115     Interior    medium cooperative       no       yes       drip    10.0
#> 116     Highland    medium cooperative       no        no  sprinkler    12.7
#> 117     Highland     small     private      yes        no       drip    74.9
#> 118 Coastal zone     small        none      yes       yes    rainfed    15.8
#> 119     Highland     small      public      yes       yes    rainfed    11.9
#> 120     Interior     small        none       no       yes    rainfed     9.6
#> 121     Interior    medium      public      yes       yes    rainfed    10.8
#> 122     Highland     small      public       no       yes    rainfed    19.7
#> 123     Highland     small cooperative      yes       yes  sprinkler    27.2
#> 124 Coastal zone    medium      public       no        no    rainfed    19.5
#> 125     Highland     small cooperative      yes       yes  sprinkler    93.2
#> 126 Coastal zone     small        none      yes        no  sprinkler     4.8
#> 127 Coastal zone    medium cooperative       no        no       drip    78.6
#> 128     Highland    medium      public       no       yes    rainfed    35.4
#> 129     Interior     small cooperative      yes       yes    rainfed     9.6
#> 130     Interior     small      public      yes       yes    rainfed    10.8
#> 131 Coastal zone     small      public      yes       yes    rainfed    15.3
#> 132     Interior    medium        none      yes        no  sprinkler     4.3
#> 133     Interior     small      public       no       yes    rainfed    20.5
#> 134     Highland    medium cooperative      yes        no       drip     6.1
#> 135 Coastal zone     small        none       no        no    rainfed    10.6
#> 136 Coastal zone     large      public      yes       yes  sprinkler    11.2
#> 137     Highland     small      public       no       yes    rainfed    25.3
#> 138     Interior     small cooperative      yes       yes       drip    21.0
#> 139     Interior    medium     private      yes       yes       drip     1.4
#> 140 Coastal zone    medium      public       no       yes  sprinkler    10.3
#> 141     Highland     small        none      yes        no  sprinkler    27.4
#> 142 Coastal zone     small      public       no       yes       drip    15.5
#> 143 Coastal zone     large      public      yes        no  sprinkler    14.2
#> 144     Interior     large cooperative      yes       yes    rainfed    11.4
#> 145     Highland     small     private      yes       yes    rainfed     6.7
#> 146     Highland    medium     private       no        no    rainfed     2.1
#> 147 Coastal zone     small cooperative      yes       yes    rainfed     8.1
#> 148     Interior     small     private       no       yes    rainfed     9.2
#> 149 Coastal zone     large     private      yes       yes    rainfed     8.4
#> 150     Interior     small     private      yes       yes    rainfed    11.3
#> 151     Interior     small      public       no       yes  sprinkler    16.4
#> 152     Highland     large      public      yes       yes    rainfed    15.8
#> 153 Coastal zone     small     private       no        no       drip     8.0
#> 154     Interior     large     private      yes       yes  sprinkler    12.8
#> 155     Interior     small     private      yes       yes       drip     4.2
#> 156     Highland    medium     private      yes       yes  sprinkler    11.8
#> 157 Coastal zone     small      public      yes        no  sprinkler    17.4
#> 158     Highland     large      public      yes       yes       drip     7.4
#> 159 Coastal zone    medium        none       no        no    rainfed     6.6
#> 160     Highland    medium cooperative      yes       yes    rainfed    10.8
#> 161     Interior     large     private      yes       yes       drip     5.4
#> 162 Coastal zone    medium        none      yes       yes       drip    21.7
#> 163     Highland    medium      public      yes       yes    rainfed    18.6
#> 164 Coastal zone     large cooperative      yes       yes    rainfed    11.2
#> 165     Highland     small     private       no       yes       drip    15.2
#> 166 Coastal zone    medium cooperative      yes        no       drip    18.2
#> 167     Highland     large        none       no       yes  sprinkler    12.1
#> 168     Interior     small      public       no       yes  sprinkler     7.2
#> 169     Interior    medium cooperative      yes       yes    rainfed    21.4
#> 170     Highland     small      public       no        no    rainfed     6.9
#> 171     Interior     small     private      yes       yes       drip     4.8
#> 172     Interior    medium      public      yes       yes    rainfed    30.5
#> 173 Coastal zone     large        none       no       yes    rainfed     4.7
#> 174     Highland     large cooperative       no       yes  sprinkler    69.5
#> 175     Highland    medium cooperative      yes       yes    rainfed     6.8
#> 176     Highland    medium        none      yes       yes  sprinkler    16.6
#> 177 Coastal zone    medium      public      yes       yes    rainfed     1.2
#> 178 Coastal zone     small cooperative       no       yes  sprinkler    11.1
#> 179 Coastal zone     small cooperative      yes       yes  sprinkler    15.7
#> 180 Coastal zone    medium        none       no        no  sprinkler    26.2
#> 181     Highland     small      public       no       yes    rainfed     4.0
#> 182     Highland    medium cooperative      yes       yes    rainfed    10.8
#> 183 Coastal zone     small     private      yes       yes       drip    25.5
#> 184     Interior     large        none       no       yes  sprinkler    16.9
#> 185     Highland     small cooperative      yes       yes    rainfed     2.4
#> 186 Coastal zone     large cooperative      yes       yes       drip     9.8
#> 187 Coastal zone    medium      public       no        no    rainfed     9.1
#> 188     Highland     large cooperative      yes        no       drip    17.2
#> 189     Interior     small      public      yes       yes    rainfed    13.3
#> 190     Interior    medium        none      yes       yes  sprinkler     7.7
#> 191     Interior     large      public       no       yes    rainfed     1.7
#> 192 Coastal zone     large cooperative      yes        no    rainfed    13.2
#> 193 Coastal zone     large cooperative      yes       yes    rainfed    36.7
#> 194     Highland     small cooperative       no       yes    rainfed     5.7
#> 195     Highland    medium      public       no       yes  sprinkler     4.2
#> 196     Interior     small     private      yes        no    rainfed     9.0
#> 197 Coastal zone    medium        none      yes        no    rainfed     9.3
#> 198 Coastal zone     small      public      yes       yes    rainfed     5.9
#> 199 Coastal zone     small        none      yes        no    rainfed    21.5
#> 200     Highland     small     private       no       yes  sprinkler    15.0
#> 201     Highland     small        none      yes       yes    rainfed     3.1
#> 202     Highland     small      public       no        no    rainfed    24.8
#> 203     Highland     small     private       no        no    rainfed    27.5
#> 204 Coastal zone     small        none       no        no    rainfed    27.7
#> 205 Coastal zone     small      public       no       yes  sprinkler     6.9
#> 206 Coastal zone     small      public       no       yes    rainfed     6.9
#> 207     Interior     small cooperative       no       yes    rainfed    18.5
#> 208     Interior     small cooperative      yes       yes    rainfed     6.1
#> 209     Highland    medium      public       no        no  sprinkler     9.7
#> 210     Highland     small      public      yes       yes  sprinkler    17.4
#> 211     Highland    medium      public       no       yes    rainfed    12.0
#> 212     Highland     large cooperative       no        no  sprinkler    13.5
#> 213     Interior     small     private       no        no    rainfed     6.8
#> 214     Interior    medium        none      yes       yes    rainfed     9.4
#> 215     Highland     small     private      yes        no    rainfed    27.0
#> 216     Highland     small      public      yes       yes    rainfed     3.9
#> 217     Highland    medium      public       no        no    rainfed    15.7
#> 218 Coastal zone     small        none       no       yes    rainfed    19.9
#> 219     Highland    medium     private      yes       yes    rainfed     5.7
#> 220     Interior     small cooperative      yes       yes    rainfed    17.6
#> 221     Highland     small        none      yes       yes    rainfed     9.2
#> 222     Highland     small        none       no        no  sprinkler    10.2
#> 223     Highland     small        none       no        no  sprinkler     8.7
#> 224     Interior     small        none       no        no    rainfed    23.8
#> 225     Highland     large cooperative      yes       yes    rainfed     5.8
#> 226 Coastal zone    medium      public      yes        no  sprinkler    68.0
#> 227     Interior     large      public      yes       yes  sprinkler     7.4
#> 228 Coastal zone    medium cooperative       no       yes  sprinkler    13.9
#> 229     Highland     large     private      yes       yes       drip    11.1
#> 230     Interior    medium      public      yes       yes    rainfed    29.1
#> 231     Interior     small        none       no        no    rainfed    33.2
#> 232     Highland    medium cooperative       no        no    rainfed    26.5
#> 233 Coastal zone     small      public       no       yes       drip     9.7
#> 234     Highland     large     private       no       yes    rainfed    28.6
#> 235     Highland    medium     private       no       yes    rainfed    15.8
#> 236 Coastal zone    medium      public      yes       yes    rainfed    24.8
#> 237 Coastal zone     small      public       no        no    rainfed    13.5
#> 238 Coastal zone    medium     private      yes       yes    rainfed     5.5
#> 239     Interior     small      public       no        no    rainfed     5.4
#> 240     Highland     large      public      yes       yes  sprinkler    15.7
#>     yield_t_ha
#> 1         4.20
#> 2         3.80
#> 3         4.75
#> 4         5.21
#> 5         4.95
#> 6         4.15
#> 7         5.19
#> 8         4.12
#> 9         2.99
#> 10        4.18
#> 11        4.89
#> 12        4.27
#> 13        2.39
#> 14        4.41
#> 15        1.71
#> 16        4.22
#> 17        3.18
#> 18        2.60
#> 19        3.54
#> 20        3.68
#> 21        3.19
#> 22        4.91
#> 23        3.76
#> 24        4.18
#> 25        3.49
#> 26        3.20
#> 27        3.86
#> 28        3.43
#> 29        3.32
#> 30        4.98
#> 31        4.30
#> 32        3.17
#> 33        3.67
#> 34        3.00
#> 35        3.79
#> 36        5.11
#> 37        3.55
#> 38        3.18
#> 39        4.67
#> 40        3.72
#> 41        3.68
#> 42        4.21
#> 43        4.04
#> 44        4.30
#> 45        3.80
#> 46        2.86
#> 47        3.75
#> 48        2.16
#> 49        4.12
#> 50        4.08
#> 51        3.10
#> 52        2.28
#> 53        4.01
#> 54        4.25
#> 55        3.07
#> 56        3.92
#> 57        5.33
#> 58        4.36
#> 59        5.03
#> 60        3.66
#> 61        3.70
#> 62        3.43
#> 63        4.94
#> 64        3.89
#> 65        2.77
#> 66        5.03
#> 67        3.30
#> 68        4.13
#> 69        4.84
#> 70        4.00
#> 71        3.55
#> 72        4.01
#> 73        3.59
#> 74        5.08
#> 75        3.63
#> 76        3.80
#> 77        4.10
#> 78        3.43
#> 79        2.89
#> 80        3.76
#> 81        4.55
#> 82        5.19
#> 83        4.29
#> 84        3.30
#> 85        2.61
#> 86        3.68
#> 87        5.21
#> 88        4.15
#> 89        5.51
#> 90        4.56
#> 91        3.75
#> 92        3.91
#> 93        3.47
#> 94        4.10
#> 95        4.30
#> 96        3.29
#> 97        3.86
#> 98        5.68
#> 99        4.81
#> 100       3.46
#> 101       3.60
#> 102       5.12
#> 103       2.88
#> 104       5.18
#> 105       3.70
#> 106       5.38
#> 107       2.78
#> 108       5.45
#> 109       2.82
#> 110       4.25
#> 111       4.24
#> 112       3.82
#> 113       3.02
#> 114       2.91
#> 115       3.49
#> 116       3.49
#> 117       3.93
#> 118       3.92
#> 119       4.39
#> 120       2.61
#> 121       5.15
#> 122       4.03
#> 123       4.54
#> 124       4.33
#> 125       3.63
#> 126       3.51
#> 127       4.12
#> 128       2.88
#> 129       3.35
#> 130       4.08
#> 131       4.68
#> 132       3.05
#> 133       4.27
#> 134       3.79
#> 135       3.42
#> 136       3.83
#> 137       2.77
#> 138       3.95
#> 139       4.90
#> 140       2.89
#> 141       3.35
#> 142       3.02
#> 143       4.16
#> 144       4.67
#> 145       3.93
#> 146       3.80
#> 147       5.00
#> 148       3.67
#> 149       4.30
#> 150       3.73
#> 151       3.41
#> 152       3.63
#> 153       3.59
#> 154       5.34
#> 155       4.64
#> 156       5.02
#> 157       3.73
#> 158       4.06
#> 159       3.47
#> 160       3.57
#> 161       4.50
#> 162       4.48
#> 163       4.97
#> 164       3.99
#> 165       2.71
#> 166       3.35
#> 167       4.06
#> 168       3.73
#> 169       4.36
#> 170       2.39
#> 171       5.03
#> 172       5.27
#> 173       3.41
#> 174       2.88
#> 175       4.13
#> 176       2.19
#> 177       3.84
#> 178       4.54
#> 179       4.13
#> 180       3.90
#> 181       3.54
#> 182       4.28
#> 183       4.86
#> 184       3.74
#> 185       5.38
#> 186       4.99
#> 187       1.42
#> 188       3.74
#> 189       3.70
#> 190       4.53
#> 191       4.04
#> 192       3.27
#> 193       3.80
#> 194       2.98
#> 195       4.52
#> 196       3.70
#> 197       4.23
#> 198       4.32
#> 199       4.25
#> 200       3.26
#> 201       4.52
#> 202       4.09
#> 203       4.12
#> 204       2.76
#> 205       3.11
#> 206       4.71
#> 207       2.83
#> 208       4.32
#> 209       2.67
#> 210       4.16
#> 211       2.21
#> 212       2.91
#> 213       4.23
#> 214       5.51
#> 215       3.96
#> 216       3.96
#> 217       4.25
#> 218       3.15
#> 219       3.16
#> 220       3.72
#> 221       4.09
#> 222       3.68
#> 223       3.75
#> 224       3.11
#> 225       4.40
#> 226       4.59
#> 227       3.11
#> 228       4.09
#> 229       4.49
#> 230       3.84
#> 231       3.34
#> 232       3.39
#> 233       4.30
#> 234       2.64
#> 235       2.52
#> 236       5.06
#> 237       3.51
#> 238       3.80
#> 239       4.46
#> 240       4.13
#> 
#> $dictionary
#>              variable question         type n_levels block unit
#> region         region     <NA>      nominal        3  <NA> <NA>
#> farm_size   farm_size     <NA>      ordinal        3  <NA> <NA>
#> extension   extension     <NA>      nominal        4  <NA> <NA>
#> adoption     adoption     <NA>       binary        2  <NA> <NA>
#> soil_test   soil_test     <NA>       binary        2  <NA> <NA>
#> irrigation irrigation     <NA>      nominal        3  <NA> <NA>
#> area_ha       area_ha     <NA> quantitative       NA  <NA> <NA>
#> yield_t_ha yield_t_ha     <NA> quantitative       NA  <NA> <NA>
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
#> $provenance$source
#> [1] "synthetic teaching data"
#> 
#> $provenance$study
#> [1] "technology adoption"
#> 
#> $provenance$package
#> [1] "agriFormFlow"
#> 
#> 
#> $audit_log
#> list()
#> 
#> attr(,"class")
#> [1] "agri_form_data"
head(f$dictionary)
#>              variable question    type n_levels block unit
#> region         region     <NA> nominal        3  <NA> <NA>
#> farm_size   farm_size     <NA> ordinal        3  <NA> <NA>
#> extension   extension     <NA> nominal        4  <NA> <NA>
#> adoption     adoption     <NA>  binary        2  <NA> <NA>
#> soil_test   soil_test     <NA>  binary        2  <NA> <NA>
#> irrigation irrigation     <NA> nominal        3  <NA> <NA>
```

[`form_data()`](https://wep69.github.io/agriFormFlow/reference/form_data.md)
does not magically know the original questionnaire. When no explicit
dictionary is supplied, it creates a structural starting point from the
data. The next step is to replace generic information with
questionnaire-specific metadata.

## 5. Build a richer data dictionary

A useful dictionary should answer at least four questions:

- What was asked?
- What does each response mean?
- Which thematic block does the item belong to?
- Is there a measurement unit or other contextual information?

``` r

questions <- c(
  region = "Agroecological region",
  farm_size = "Farm-size class",
  extension = "Main source or access to technical assistance",
  adoption = "Adopted the target technology?",
  soil_test = "Uses soil testing as a management practice",
  irrigation = "Irrigation system or status",
  area_ha = "Cultivated area"
)

blocks <- c(
  region = "farm profile",
  farm_size = "farm profile",
  extension = "information access",
  adoption = "technology adoption",
  soil_test = "soil management",
  irrigation = "water management",
  area_ha = "farm profile"
)

units <- c(area_ha = "ha")

dict <- form_dictionary(
  farmer_adoption,
  questions = questions,
  blocks = blocks,
  units = units
)

knitr::kable(head(dict, 10), caption = "Illustrative questionnaire dictionary")
```

|  | variable | question | type | n_levels | block | unit |
|:---|:---|:---|:---|---:|:---|:---|
| region | region | Agroecological region | nominal | 3 | farm profile | NA |
| farm_size | farm_size | Farm-size class | ordinal | 3 | farm profile | NA |
| extension | extension | Main source or access to technical assistance | nominal | 4 | information access | NA |
| adoption | adoption | Adopted the target technology? | binary | 2 | technology adoption | NA |
| soil_test | soil_test | Uses soil testing as a management practice | binary | 2 | soil management | NA |
| irrigation | irrigation | Irrigation system or status | nominal | 3 | water management | NA |
| area_ha | area_ha | Cultivated area | quantitative | NA | farm profile | ha |
| yield_t_ha | yield_t_ha | NA | quantitative | NA | NA | NA |

Illustrative questionnaire dictionary {.table}

Attach it to the data:

``` r

f2 <- form_data(
  farmer_adoption,
  dictionary = dict,
  provenance = list(
    source = "agriFormFlow teaching data",
    analyst_note = "dictionary created explicitly in v01"
  )
)

f2$dictionary
#>              variable                                      question
#> region         region                         Agroecological region
#> farm_size   farm_size                               Farm-size class
#> extension   extension Main source or access to technical assistance
#> adoption     adoption                Adopted the target technology?
#> soil_test   soil_test    Uses soil testing as a management practice
#> irrigation irrigation                   Irrigation system or status
#> area_ha       area_ha                               Cultivated area
#> yield_t_ha yield_t_ha                                          <NA>
#>                    type n_levels               block unit
#> region          nominal        3        farm profile <NA>
#> farm_size       ordinal        3        farm profile <NA>
#> extension       nominal        4  information access <NA>
#> adoption         binary        2 technology adoption <NA>
#> soil_test        binary        2     soil management <NA>
#> irrigation      nominal        3    water management <NA>
#> area_ha    quantitative       NA        farm profile   ha
#> yield_t_ha quantitative       NA                <NA> <NA>
```

### 5.1 Why thematic blocks matter

Blocks are not merely labels. They help distinguish conceptual domains.
For example, variables describing farm structure should not
automatically be treated as items of the same scale as attitudes toward
technical assistance. In MFA, blocks can define variable groups. In
reporting, block labels help readers see which portions of a
questionnaire feed each analysis.

### 5.2 Why units matter

A numeric column without a unit is incomplete metadata. `area_ha = 5`
and `area_m2 = 5` are not interchangeable. Units are especially
important when forms combine agronomic measurements with questionnaire
items, for example soil-test values, farm area, labor days, crop yield,
or fertilizer dose.

## 6. Storage type versus scientific type

Consider the following deliberately messy data:

``` r

d <- data.frame(
  size = c("small", "medium", "large", "small", "medium"),
  soil_test = c("Y", "N", "Y", "N", "Y"),
  area = c("4.2", "10.1", "22.0", "7.5", "12.3"),
  region_code = c(1, 2, 3, 1, 2),
  stringsAsFactors = FALSE
)

str(d)
#> 'data.frame':    5 obs. of  4 variables:
#>  $ size       : chr  "small" "medium" "large" "small" ...
#>  $ soil_test  : chr  "Y" "N" "Y" "N" ...
#>  $ area       : chr  "4.2" "10.1" "22.0" "7.5" ...
#>  $ region_code: num  1 2 3 1 2
```

`area` is stored as character but is scientifically quantitative.
`region_code` is stored as numeric but is scientifically nominal. `size`
contains an intrinsic order. `soil_test` contains abbreviated category
labels.

An analytical script should make these choices explicit instead of
hoping that a downstream function guesses correctly.

## 7. Explicit preparation with `form_prepare()`

``` r

prepared <- form_prepare(
  d,
  factors = c("soil_test", "region_code"),
  ordered = list(
    size = c("small", "medium", "large")
  ),
  numeric = "area",
  recode = list(
    soil_test = c(Y = "yes", N = "no"),
    region_code = c(`1` = "North", `2` = "Central", `3` = "Coastal")
  )
)

str(prepared$data)
#> 'data.frame':    5 obs. of  4 variables:
#>  $ size       : Ord.factor w/ 3 levels "small"<"medium"<..: 1 2 3 1 2
#>  $ soil_test  : Factor w/ 2 levels "no","yes": 2 1 2 1 2
#>  $ area       : num  4.2 10.1 22 7.5 12.3
#>  $ region_code: Factor w/ 3 levels "Central","Coastal",..: 3 1 2 3 1
prepared$dictionary
#>                variable question         type n_levels block unit
#> size               size     <NA>      ordinal        3  <NA> <NA>
#> soil_test     soil_test     <NA>       binary        2  <NA> <NA>
#> area               area     <NA> quantitative       NA  <NA> <NA>
#> region_code region_code     <NA>      nominal        3  <NA> <NA>
```

The important point is not that the package can change classes. Base R
can do that. The value is that the preparation is centralized and
visible.

A reviewer can now read the script and see that:

- farm size was intentionally ordered;
- soil-testing labels were expanded;
- the apparent numeric region code was treated as a factor;
- farm area was converted to numeric.

## 8. Recoding principles

### 8.1 Never let numeric codes create artificial distances

If `1 = rainfed`, `2 = sprinkler`, and `3 = drip`, the arithmetic
expression `3 - 1 = 2` has no scientific interpretation. A PCA or
correlation computed on those codes would impose an artificial metric.

### 8.2 Preserve ordered categories only when the order is real

A scale such as `Never < Rarely < Sometimes < Often < Always` is
ordinal. A list such as `cooperative < retailer < extension` is not
ordered simply because the questionnaire printed the categories in that
sequence.

### 8.3 Recode labels, not meaning

Changing `Y/N` to `Yes/No` improves readability without changing the
measurement scale. Combining `Very dissatisfied` and `Dissatisfied` into
one level changes the variable and should be scientifically justified.

### 8.4 Keep a mapping table for consequential recodes

For major harmonization steps, maintain a table such as:

| Original           | New              | Reason                        |
|--------------------|------------------|-------------------------------|
| `Y`                | `Yes`            | label expansion only          |
| `N`                | `No`             | label expansion only          |
| `1` in region code | `North`          | restore nominal label         |
| `98`               | `Not applicable` | semantic questionnaire code   |
| `99`               | `Don't know`     | preserve nonresponse category |

This table is valuable during peer review because it demonstrates that
data reduction was not arbitrary.

## 9. Missing-value codes belong to preparation, not post hoc cleanup

Questionnaires frequently use codes such as `97`, `98`, and `99`. Their
meanings vary by instrument. One survey may define
`98 = not applicable`; another may define `98 = refused`.

The preparation stage should therefore preserve those meanings rather
than converting all unusual codes to `NA` immediately. The dedicated
missingness vignette explains how
[`form_missing()`](https://wep69.github.io/agriFormFlow/reference/form_missing.md)
distinguishes metadata-aware missingness, passive categories, and
ordinary missing values.

A good preparation script records the original codebook meaning before
any missing-value strategy is applied.

## 10. Local file import

The same analytical workflow can begin from several common file types.

### 10.1 CSV

``` r

tmp_csv <- tempfile(fileext = ".csv")
utils::write.csv(farmer_adoption[1:12, ], tmp_csv, row.names = FALSE)

f_csv <- form_import(tmp_csv)
f_csv$provenance
#> $path
#> [1] "/tmp/RtmpcDZKlD/file2b254f737334.csv"
#> 
#> $imported
#> [1] "2026-08-23 14:54:16 UTC"
head(f_csv$data)
#>         region farm_size   extension adoption soil_test irrigation area_ha
#> 1 Coastal zone     small        none      yes       yes    rainfed    27.2
#> 2     Interior    medium        none       no        no    rainfed    20.9
#> 3     Highland    medium cooperative      yes       yes  sprinkler     2.7
#> 4 Coastal zone    medium        none      yes        no  sprinkler    13.5
#> 5     Highland     small     private      yes        no    rainfed    18.3
#> 6     Interior    medium     private       no        no  sprinkler     4.8
#>   yield_t_ha
#> 1       4.20
#> 2       3.80
#> 3       4.75
#> 4       5.21
#> 5       4.95
#> 6       4.15
```

CSV files are portable but do not preserve labeled-value metadata well.
Always keep the external codebook when CSV is used.

### 10.2 RDS

``` r

tmp_rds <- tempfile(fileext = ".rds")
saveRDS(farmer_adoption[1:12, ], tmp_rds)

f_rds <- form_import(tmp_rds)
f_rds$provenance
#> $path
#> [1] "/tmp/RtmpcDZKlD/file2b254c049275.rds"
#> 
#> $imported
#> [1] "2026-08-23 14:54:16 UTC"
```

RDS preserves R classes more faithfully than CSV, which can be useful
after an explicit preparation step.

### 10.3 Excel, SPSS, and Stata

The package delegates optional readers to established packages:

- Excel: `readxl`;
- SPSS/Stata: `haven`.

``` r

form_import("survey.xlsx", sheet = 2)
form_import("survey.sav")
form_import("survey.dta")
```

The analytical object returned by
[`form_import()`](https://wep69.github.io/agriFormFlow/reference/form_import.md)
is standardized, but the source-specific semantics are not invented. For
example, labeled SPSS values should still be reviewed against the
questionnaire.

## 11. Provenance should be informative enough to reconstruct the source

A useful provenance record may contain:

``` r

example_provenance <- list(
  project = "Extension adoption survey",
  collection_wave = "2026 dry season",
  source_system = "field form export",
  raw_file = "extension_wave1_raw.csv",
  received_date = "2026-08-15",
  preparation_script = "01_prepare_form.R",
  analyst = "research team",
  notes = "Raw file stored read-only"
)

f3 <- form_data(
  farmer_adoption,
  dictionary = dict,
  provenance = example_provenance
)

f3$provenance
#> $project
#> [1] "Extension adoption survey"
#> 
#> $collection_wave
#> [1] "2026 dry season"
#> 
#> $source_system
#> [1] "field form export"
#> 
#> $raw_file
#> [1] "extension_wave1_raw.csv"
#> 
#> $received_date
#> [1] "2026-08-15"
#> 
#> $preparation_script
#> [1] "01_prepare_form.R"
#> 
#> $analyst
#> [1] "research team"
#> 
#> $notes
#> [1] "Raw file stored read-only"
```

Avoid putting passwords, API tokens, respondent names, or other
sensitive credentials in provenance fields that may be printed or
shared.

## 12. Online connectors

`agriFormFlow` can receive rectangular data from several external
systems through
[`form_import_connector()`](https://wep69.github.io/agriFormFlow/reference/form_import_connector.md).
Authentication and API details remain the responsibility of the source
package.

``` r

cap <- form_capabilities()
subset(
  cap,
  backend %in% c(
    "googlesheets4", "qualtRics", "REDCapR",
    "ruODK", "robotoolbox", "limonaid"
  )
)
#>          feature       backend available
#> 15 Google Sheets googlesheets4      TRUE
#> 16     Qualtrics     qualtRics      TRUE
#> 17        REDCap       REDCapR      TRUE
#> 18   ODK Central         ruODK      TRUE
#> 19   KoboToolbox   robotoolbox     FALSE
#> 20    LimeSurvey      limonaid      TRUE
```

Typical calls are intentionally not executed in package vignettes
because they require external services, credentials, and network access.

``` r

# Google Sheets
form_import_connector(
  "sheets",
  ss = "https://docs.google.com/spreadsheets/d/...",
  sheet = 1
)

# Qualtrics
form_import_connector(
  "qualtrics",
  surveyID = "SV_xxxxx"
)

# REDCap
form_import_connector(
  "redcap",
  redcap_uri = "https://example.org/redcap/api/",
  token = Sys.getenv("REDCAP_TOKEN")
)

# ODK Central
form_import_connector(
  "odk",
  svc = "https://central.example.org/v1/projects/1/forms/form.svc"
)

# KoboToolbox
form_import_connector(
  "kobo",
  asset_uid = "aBCDef123",
  token = Sys.getenv("KOBO_TOKEN")
)

# LimeSurvey
form_import_connector(
  "limesurvey",
  url = "https://survey.example.org/index.php/admin/remotecontrol",
  username = Sys.getenv("LIMESURVEY_USER"),
  password = Sys.getenv("LIMESURVEY_PASSWORD")
)
```

### 12.1 Why connectors are wrappers rather than new statistical engines

The scientific analysis should not depend on whether a form was
collected in KoboToolbox, ODK, Qualtrics, REDCap, LimeSurvey, Google
Sheets, or a local spreadsheet. Source systems differ in authentication,
export format, and metadata conventions, but once the data are imported
and audited, the same categorical-analysis logic applies.

## 13. KoboToolbox and field-oriented agronomic surveys

KoboToolbox and ODK-style systems are especially relevant when data are
collected in farms with intermittent connectivity. A questionnaire may
include GPS, repeated groups, skip logic, photographs, and coded
choices. The flat analytical table should therefore be understood as a
projection of a richer form structure.

Before analysis:

1.  archive the original form definition if available;
2.  archive the original export;
3.  preserve choice labels and codes;
4.  document any repeated-group flattening;
5.  verify whether missing cells result from skip logic;
6.  check whether respondent identifiers are unique and de-identified as
    required.

The connector only solves acquisition. The dictionary and audit solve
interpretation.

## 14. Harmonizing multiple collection waves

Suppose a 2025 questionnaire used:

``` text
soil_test: No / Yes
```

and the 2026 questionnaire used:

``` text
soil_test: Never / Occasionally / Every season
```

The column name is the same, but the measurement scale changed.
Row-binding the two files without documentation would create a
misleading variable.

[`form_schema_diff()`](https://wep69.github.io/agriFormFlow/reference/form_schema_diff.md)
in the next vignette is designed to detect such changes before pooling
waves.

## 15. A complete preparation workflow

The following sequence is recommended for a new project.

``` r

library(agriFormFlow)

# 1. Import without overwriting the raw source.
raw <- form_import("raw/extension_survey_2026.xlsx", sheet = 1)

# 2. Build a questionnaire dictionary.
dict <- form_dictionary(
  raw$data,
  questions = question_text,
  blocks = thematic_blocks,
  units = measurement_units
)

# 3. Attach provenance.
obj <- form_data(
  raw$data,
  dictionary = dict,
  provenance = list(
    raw_file = "raw/extension_survey_2026.xlsx",
    preparation = "scripts/01_prepare.R"
  )
)

# 4. Apply explicit type declarations and recodes.
prepared <- form_prepare(
  obj$data,
  factors = nominal_variables,
  ordered = ordered_level_definitions,
  numeric = quantitative_variables,
  recode = declared_recodes
)

# 5. Audit the prepared object before analysis.
aud <- form_audit(prepared$data)
print(aud)
```

## 16. Interpretation checkpoint: when is preparation complete?

Preparation is complete enough for analysis when the following
statements are true:

- every analytical variable has a scientific meaning that can be stated
  in one sentence;
- factor levels correspond to questionnaire categories rather than
  accidental spreadsheet formatting;
- ordered variables have an explicit level sequence;
- physical measurements have correct units;
- special missing/nonresponse codes are documented;
- derived variables have reproducible definitions;
- the original raw file remains unchanged;
- external connector credentials are not embedded in analysis files;
- data from multiple waves have compatible schemas or documented
  harmonization rules.

If any of these statements is false, more preparation is usually more
valuable than a more advanced statistical method.

## 17. Common mistakes

### 17.1 Editing the raw spreadsheet by hand

This destroys reproducibility because the correction is invisible. Keep
the raw file read-only and express the correction in code.

### 17.2 Converting every character variable to a factor automatically

Some text fields are identifiers or free-text responses. They should not
automatically become analytical categories.

### 17.3 Converting every numeric field to quantitative data

Questionnaire codes are often numeric labels rather than measurements.

### 17.4 Dropping unused categories without checking the instrument

An absent category can mean no respondent selected it, or it can
indicate that an expected response option was lost during import.

### 17.5 Trimming whitespace without checking meaningful text

Trimming is generally useful for coded labels, but free-text responses
may require a different cleaning strategy.

### 17.6 Embedding API credentials in a vignette or script

Use environment variables or the authentication system of the source
package. Shared code should never expose private tokens.

## 18. Reporting preparation in a methods section

A concise methods description should state:

- the original data source and collection platform;
- the unit of observation;
- how questionnaire labels and units were preserved;
- which variables were treated as nominal, ordinal, or quantitative;
- how special missing codes and skip logic were handled;
- whether multiple waves were harmonized;
- whether any categories were collapsed or recoded;
- the software used for import and preparation.

A defensible sentence is more informative than “data were cleaned in R.”
For example:

> Questionnaire exports were archived unchanged. Variable labels,
> thematic blocks, response scales, and measurement units were encoded
> in an explicit data dictionary. Nominal and ordered fields were
> declared from the instrument rather than inferred from storage type,
> and all recodes were applied reproducibly before statistical analysis.

## 19. What this vignette does not cover

This vignette does not decide whether missing values should be imputed,
whether rare categories should be collapsed, or which inferential test
should be used. Those decisions depend on the structure discovered after
preparation.

Continue with `v02-data-audit.Rmd` to diagnose the prepared dataset,
semantic missingness, sparse categories, and schema changes. Then use
`v03-contingency-tables.Rmd` for inferential categorical analysis.

## 20. Starter script for a new project

``` r

library(agriFormFlow)

# Keep this path immutable.
raw_file <- "raw/questionnaire_export.csv"

# Import.
raw <- form_import(raw_file)

# Define metadata from the questionnaire.
dict <- form_dictionary(
  raw$data,
  questions = c(
    region = "Production region",
    adoption = "Adopted the recommended practice?"
  ),
  blocks = c(
    region = "farm profile",
    adoption = "technology adoption"
  )
)

# Attach provenance.
obj <- form_data(
  raw$data,
  dictionary = dict,
  provenance = list(
    raw_file = raw_file,
    script = "01_prepare.R"
  )
)

# Declare analytical types explicitly.
prepared <- form_prepare(
  obj$data,
  factors = c("region", "adoption")
)

# Hand off to the audit stage.
form_audit(prepared$data)
```

## 21. Applied exercise: reconstruct a defensible coding decision

Consider a new fertilizer-advice form exported with four fields:

``` text
farm_id       source_code       confidence       area
A01           1                 3                4,5
A02           3                 1                12,0
A03           2                 2                7,3
```

The codebook states that `source_code` uses `1 = public extension`,
`2 = cooperative`, and `3 = private consultant`; `confidence` uses
`1 = low`, `2 = moderate`, and `3 = high`; and `area` is cultivated area
in hectares, exported with a comma decimal separator.

A weak preparation would coerce every field to numeric and immediately
calculate correlations. That would create three errors. `farm_id` is an
identifier, `source_code` is nominal despite its numeric storage, and
`confidence` is ordinal. In addition, the area field requires a
locale-aware numeric conversion rather than treating the comma as
punctuation to delete indiscriminately.

A defensible plan is:

1.  retain `farm_id` for row traceability but exclude it from ordinary
    multivariate factor analysis;
2.  restore `source_code` to a factor with its original labels;
3.  restore `confidence` to an ordered factor using the
    instrument-defined progression;
4.  parse `area` as a quantitative variable measured in hectares;
5.  record all four decisions in the preparation script and dictionary.

This exercise illustrates a general rule: **a data type is not a
measurement scale**. The questionnaire defines the scale; R’s storage
class merely determines how the value is currently represented.

## 22. Data-dictionary review checklist

Before handing a prepared form to another analyst, verify that the
dictionary answers the following questions for every analytical field:

- What exact question or measurement does this column represent?
- Is the field nominal, ordered, binary, count, or quantitative?
- If ordered, what is the declared sequence of levels?
- If quantitative, what is the unit and valid range?
- Which special codes indicate refusal, don’t know, or
  non-applicability?
- Does the variable belong to a thematic block?
- Was the variable directly collected or derived?
- If derived, where is the transformation documented?
- Was the variable definition unchanged across survey waves?

A dictionary that only lists column names is a variable inventory, not
full analytical metadata.

## 23. Reproducibility exercise: separate correction from source

Suppose a raw export contains `sprikler` instead of `sprinkler` in seven
rows. Do not open the CSV and correct those cells manually. A
reproducible correction is conceptually:

``` r

prepared <- form_prepare(
  raw$data,
  factors = "irrigation",
  recode = list(
    irrigation = c(
      sprikler = "sprinkler"
    )
  )
)
```

The correction can now be reviewed, version-controlled, rerun after a
new export, and removed if the data provider later fixes the source
system. This distinction between **source preservation** and
**analytical correction** is one of the most important habits in
form-based research.

## 24. What to archive with a published dataset

If a questionnaire dataset is eventually deposited in a repository, the
analytical table alone is usually insufficient. Subject to privacy and
governance rules, archive or describe:

- the questionnaire or instrument version;
- the codebook/dictionary;
- the preparation script;
- the mapping of original to harmonized categories;
- the survey-wave identifier;
- units and value labels;
- a README describing de-identification;
- the package/session information used for preparation.

This information enables a future researcher to determine whether a
field called `adoption` means a binary yes/no response, an ordered
stage, or a derived classification. That distinction can materially
change the analysis.

## 21. Final perspective

The best preparation workflow is intentionally boring: preserve the raw
file, document the instrument, declare variable meaning explicitly,
record recodes, and make every transformation reproducible. That
discipline is what allows later statistical sophistication to be
trusted.

`agriFormFlow` treats metadata and provenance as part of the analytical
object because a categorical result is only as interpretable as the
coding that produced the categories. The next vignette begins where
preparation ends: checking whether the resulting analytical dataset is
coherent enough to support the intended scientific questions.

Agresti, Alan. 2018. *An Introduction to Categorical Data Analysis*. 3rd
ed. Wiley Series in Probability and Statistics. John Wiley & Sons.
