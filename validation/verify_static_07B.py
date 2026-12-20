from pathlib import Path
import csv, re, sys, zipfile
root=Path(sys.argv[1]); old=zipfile.ZipFile(sys.argv[2]); checks=[]
def check(n,x): checks.append((n,'PASS' if x else 'FAIL'))
def balance(s):
    stack=[]; quote=None; i=0; pairs={')':'(',']':'[','}':'{'}
    while i<len(s):
        c=s[i]
        if quote:
            if c=='\\': i+=2;continue
            if c==quote: quote=None
        elif c=='#':
            i=s.find('\n',i)
            if i<0: break
        elif c in "\"'`": quote=c
        elif c in '([{': stack.append(c)
        elif c in ')]}':
            if not stack or stack.pop()!=pairs[c]:return False
        i+=1
    return not stack and quote is None
def before(p): return old.read('agriFormFlow/'+p)
def now(p):return (root/p).read_bytes()
check('prior exports plus one',set(re.findall(rb'^export\(.*\)',before('NAMESPACE'),re.M)) < set(re.findall(rb'^export\(.*\)',now('NAMESPACE'),re.M)) and len(re.findall(rb'^export\(',now('NAMESPACE'),re.M))==64)
check('numerical and CA graphic sources unchanged',all(now('R/'+p)==before('R/'+p) for p in ['ca.R','mca.R','boot-metrics.R','ca-resampling.R','mca-resampling.R','mca-dimensions.R','ca-plots.R']))
check('prior files retained',all((root/n.removeprefix('agriFormFlow/')).exists() for n in old.namelist() if not n.endswith('/')))
check('R and test delimiters balanced (not R parser)',all(balance(p.read_text()) for p in list((root/'R').glob('*.R'))+list((root/'tests').rglob('*.R'))))
check('15 vignettes retained',len(list((root/'vignettes').glob('*.Rmd')))==15)
check('12 new testthat blocks',len(re.findall(rb'^test_that\(',now('tests/testthat/test-mca-plots-07B.R'),re.M))==12)
check('Rd help and pkgdown entry',(root/'man/form_plot_mca.Rd').exists() and b'form_plot_mca' in now('_pkgdown.yml'))
check('dependencies unchanged',now('DESCRIPTION').replace(b'0.2.0.9016',b'0.2.0.9015')==before('DESCRIPTION'))
check('new R source ASCII',now('R/mca-plots.R').isascii())
check('legacy MCA and other dispatch preserved',now('R/plots.R').split(b'  if(inherits(object,"agri_mca"))')[1]==before('R/plots.R').split(b'  if(inherits(object,"agri_mca"))')[1])
check('visual validation script and snapshot opt-in',(root/'tools/validate_visual_mca_07B.R').exists() and b'AFF_REVIEW_MCA_SNAPSHOTS' in now('tests/testthat/test-mca-plots-07B.R'))
with (root/'validation/STATIC_CHECKS_07B.csv').open('w') as f:
    w=csv.writer(f);w.writerow(['check','status']);w.writerows(checks)
for n,s in checks: print(s,n)
assert all(s=='PASS' for n,s in checks)
