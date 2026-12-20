"""Compare previous archive and current package, no R parsing or execution."""
from pathlib import Path
import zipfile,re,csv,sys
root=Path(__file__).resolve().parent.parent
with zipfile.ZipFile(sys.argv[1]) as z:
 prev={n.split('/',1)[1]:z.read(n) for n in z.namelist() if '/' in n and not n.endswith('/')}
current={str(p.relative_to(root)):p.read_bytes() for p in root.rglob('*') if p.is_file()}
exports=lambda b:set(re.findall(rb'^export\(([^)]+)\)',b,re.M))
new={'form_lca','form_lca_compare','form_lca_diagnostics','form_lca_boot','form_lca_typology','form_plot_lca'}
allowed={'R/agriFormFlow-package.R','R/publication-tables.R','R/report.R'}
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
 'prior exports plus six':exports(current['NAMESPACE'])==exports(prev['NAMESPACE'])|{s.encode() for s in new},
 'prior files retained':set(prev)<=set(current),
 'prior numerical R files unchanged':all(current[k]==v for k,v in prev.items() if k.startswith('R/') and k not in allowed),
 'source and tests balanced (not R parser)':all(balanced(current[k].decode()) for k in ['R/latent-class.R','tests/testthat/test-lca-09F.R','R/publication-tables.R','R/report.R']),
 '15 vignettes retained':len(list((root/'vignettes').glob('*.Rmd')))==15,
 '10 new test blocks':current['tests/testthat/test-lca-09F.R'].count(b'test_that(')==10,
 'Rd and pkgdown entries':all('man/'+s+'.Rd' in current and s.encode() in current['_pkgdown.yml'] for s in new),
 'version updated':b'Version: 0.2.0.9023' in current['DESCRIPTION'],
 'poLCA optional':b'psych, mirt, poLCA,' in current['DESCRIPTION'] and b'poLCA' not in re.search(rb'Imports:.*',current['DESCRIPTION']).group(),
 'new R source ASCII':current['R/latent-class.R'].isascii(),
 'five S3 registrations':all(('S3method(interpret,agri_form_'+s+')').encode() in current['NAMESPACE'] for s in ['lca','lca_compare','lca_diagnostics','lca_boot','lca_typology']),
}
with (root/'validation/STATIC_CHECKS_09F.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['check','status']);w.writerows((k,'PASS' if v else 'FAIL') for k,v in checks.items())
print(checks);assert all(checks.values())
