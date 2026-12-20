"""Compare previous archive and current package, no R parsing or execution."""
from pathlib import Path
import zipfile,re,csv,sys
root=Path(__file__).resolve().parent.parent
with zipfile.ZipFile(sys.argv[1]) as z:
 prev={n.split('/',1)[1]:z.read(n) for n in z.namelist() if '/' in n and not n.endswith('/')}
current={str(p.relative_to(root)):p.read_bytes() for p in root.rglob('*') if p.is_file()}
exports=lambda b:set(re.findall(rb'^export\(([^)]+)\)',b,re.M))
new={'form_ml_fit','form_ml_predict','form_ml_validate','form_ml_folds','form_ml_cv','form_ml_importance','form_ml_shap','form_plot_ml'}
allowed={'R/publication-tables.R','R/report.R'}
def balanced(s):
 stack=[]; quote=None; esc=False; comment=False
 for c in s:
  if comment:
   if c=='\n': comment=False
  elif quote:
   if esc: esc=False
   elif c=='\\': esc=True
   elif c==quote: quote=None
  elif c=='#': comment=True
  elif c in '"\'`': quote=c
  elif c in '([{': stack.append(c)
  elif c in ')]}':
   if not stack or stack.pop()!='([{'[')]}'.index(c)]: return False
 return not stack and not quote
checks={
 'prior exports plus eight':exports(current['NAMESPACE'])==exports(prev['NAMESPACE'])|{s.encode() for s in new},
 'prior files retained':set(prev)<=set(current),
 'prior numerical R files unchanged':all(current[k]==v for k,v in prev.items() if k.startswith('R/') and k not in allowed),
 'source and tests delimiters balanced (not R parser)':all(balanced(current[k].decode()) for k in ['R/predictive.R','tests/testthat/test-predictive-09O.R','R/publication-tables.R','R/report.R']),
 '15 vignettes retained':len(list((root/'vignettes').glob('*.Rmd')))==15,
 '12 new test blocks':current['tests/testthat/test-predictive-09O.R'].count(b'test_that(')==12,
 'Rd and pkgdown entries':all('man/'+s+'.Rd' in current and s.encode() in current['_pkgdown.yml'] for s in new),
 'version updated':b'Version: 0.2.0.9032' in current['DESCRIPTION'],
 'only optional external dependencies added':prev['DESCRIPTION'].split(b'Imports:')[1]==current['DESCRIPTION'].split(b'Imports:')[1].replace(b' glmnet, ranger, partykit, xgboost,',b''),
 'S3 registration':all(('S3method(interpret,'+s+')').encode() in current['NAMESPACE'] for s in ['agri_ml_fit','agri_ml_validation','agri_ml_cv','agri_ml_importance','agri_ml_shap']),
 'no engine objects in new tables':b'x$fit' not in current['R/publication-tables.R'].split(b'if(inherits(x,"agri_ml_fit"))')[1].split(b'if(!length(raw))')[0],
}
with (root/'validation/STATIC_CHECKS_09O.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['check','status']);w.writerows((k,'PASS' if v else 'FAIL') for k,v in checks.items())
for k,v in checks.items():print(('PASS' if v else 'FAIL')+' '+k)
assert all(checks.values())
