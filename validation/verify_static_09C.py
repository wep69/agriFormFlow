"""Static integrity against 09B archive; not a substitute for R parsing."""
from pathlib import Path
import zipfile, re, csv, sys
root=Path(__file__).resolve().parent.parent
old=Path(sys.argv[1]); z=zipfile.ZipFile(old)
prev={n.split('/',1)[1]:z.read(n) for n in z.namelist() if '/' in n and not n.endswith('/')}
current={str(p.relative_to(root)):p.read_bytes() for p in root.rglob('*') if p.is_file()}
exports=lambda b:set(re.findall(rb'^export\(([^)]+)\)',b,re.M))
new={'form_reliability','form_composite_reliability','form_plot_reliability'}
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
        elif c in '\"\'`': quote=c
        elif c in '([{': stack.append(c)
        elif c in ')]}':
            if not stack or stack.pop()!='([{ '[[')',']','}'].index(c)]: return False
    return not stack and not quote
checks={
'prior exports plus three':exports(current['NAMESPACE'])==exports(prev['NAMESPACE'])|{s.encode() for s in new},
'prior files retained':set(prev)<=set(current),
'prior numerical R source unchanged':all(current[k]==v for k,v in prev.items() if k.startswith('R/') and k not in allowed),
'legacy form_scale unchanged':current['R/extensions.R']==prev['R/extensions.R'],
'new R and test delimiters balanced (not R parser)':all(balanced(current[k].decode()) for k in ['R/reliability.R','tests/testthat/test-reliability-09C.R']),
'15 vignettes retained':len(list((root/'vignettes').glob('*.Rmd')))==15,
'10 new test blocks':current['tests/testthat/test-reliability-09C.R'].count(b'test_that(')==10,
'Rd and pkgdown entries':all('man/'+s+'.Rd' in current and s.encode() in current['_pkgdown.yml'] for s in new),
'version updated':b'Version: 0.2.0.9020' in current['DESCRIPTION'],
'new engines optional':b'lavaan, semTools (>= 0.5-6)' in current['DESCRIPTION'] and b'lavaan' not in re.search(rb'Imports:.*',current['DESCRIPTION']).group(),
'no non-ASCII R code':current['R/reliability.R'].isascii(),
}
with (root/'validation/STATIC_CHECKS_09C.csv').open('w',newline='') as f:
    w=csv.writer(f);w.writerow(['check','status']);w.writerows((k,'PASS' if v else 'FAIL') for k,v in checks.items())
print(checks); assert all(checks.values())
