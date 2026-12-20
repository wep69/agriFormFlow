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
check('prior exports plus two',set(re.findall(rb'^export\(.*\)',before('NAMESPACE'),re.M)) < set(re.findall(rb'^export\(.*\)',now('NAMESPACE'),re.M)) and len(re.findall(rb'^export\(',now('NAMESPACE'),re.M))==63)
check('numerical sources unchanged',all(now('R/'+p)==before('R/'+p) for p in ['ca.R','mca.R','boot-metrics.R','ca-resampling.R','mca-resampling.R','mca-dimensions.R']))
check('prior files retained',all((root/n.removeprefix('agriFormFlow/')).exists() for n in old.namelist() if not n.endswith('/')))
check('R and test delimiters balanced (not R parser)',all(balance(p.read_text()) for p in list((root/'R').glob('*.R'))+list((root/'tests').rglob('*.R'))))
check('15 vignettes retained',len(list((root/'vignettes').glob('*.Rmd')))==15)
check('10 new testthat blocks',len(re.findall(rb'^test_that\(',now('tests/testthat/test-ca-plots-07A.R'),re.M))==10)
check('both Rd help files and pkgdown entries',all((root/'man'/f'{n}.Rd').exists() and n.encode() in now('_pkgdown.yml') for n in ['form_plot_ca','form_export_figure']))
check('Imports unchanged and graphic engines optional',re.search(rb'^Imports:.*',before('DESCRIPTION'),re.M).group()==re.search(rb'^Imports:.*',now('DESCRIPTION'),re.M).group() and b'svglite, vdiffr' in now('DESCRIPTION'))
check('new R source ASCII',now('R/ca-plots.R').isascii())
check('CA dispatch and other dispatch preserved',b'return(form_plot_ca' in now('R/plots.R') and now('R/plots.R').split(b'  if(inherits(object,"agri_mca"))')[1]==before('R/plots.R').split(b'  if(inherits(object,"agri_mca"))')[1])
with (root/'validation/STATIC_CHECKS_07A.csv').open('w') as f:
    w=csv.writer(f);w.writerow(['check','status']);w.writerows(checks)
for n,s in checks: print(s,n)
assert all(s=='PASS' for n,s in checks)
