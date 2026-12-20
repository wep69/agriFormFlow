# Import form data from supported online services

Import form data from supported online services

## Usage

``` r
form_import_connector(
  source = c("sheets", "qualtrics", "redcap", "odk", "kobo", "limesurvey"),
  ...
)
```

## Arguments

- source:

  \`sheets\`, \`qualtrics\`, \`redcap\`, \`odk\`, \`kobo\`, or
  \`limesurvey\`.

- ...:

  Service-specific arguments. Google Sheets uses arguments of
  \`googlesheets4::read_sheet\`; Qualtrics uses
  \`qualtRics::fetch_survey\`; REDCap uses \`REDCapR::redcap_read\`; ODK
  uses \`ruODK::odata_submission_get\`; KoboToolbox uses
  \`robotoolbox::kobo_data\`; LimeSurvey uses
  \`limonaid::limer_get_responses\`.

## Value

An \`agri_form_data\` object with connector provenance.

## Examples

``` r
if(FALSE) form_import_connector("sheets",
  ss="https://docs.google.com/spreadsheets/d/...",sheet=1)
if(FALSE) form_import_connector("qualtrics",surveyID="SV_xxxxx")
if (FALSE) form_import_connector("redcap",
  redcap_uri="https://example.org/redcap/api/",
  token=Sys.getenv("REDCAP_TOKEN"))
```
