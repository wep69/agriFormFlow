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
check('prior exports plus two',set(re.findall(rb'^export\(.*\)',before('NAMESPACE'),re.M)) < set(re.findall(rb'^export\(.*\)',now('NAMESPACE'),re.M)) and len(re.findall(rb'^export\(',now('NAMESPACE'),re.M))==68)
check('prior fit and bootstrap kernels unchanged',all(now('R/'+p)==before('R/'+p) for p in ['ca.R','mca.R','boot-metrics.R','ca-resampling.R','mca-resampling.R','ca-plots.R','mca-plots.R','interactive-plots.R','association.R']))
check('prior files retained',all((root/n.removeprefix('agriFormFlow/')).exists() for n in old.namelist() if not n.endswith('/')))
check('R and test delimiters balanced (not R parser)',all(balance(p.read_text()) for p in list((root/'R').glob('*.R'))+list((root/'tests').rglob('*.R'))))
check('15 vignettes retained',len(list((root/'vignettes').glob('*.Rmd')))==15)
check('10 new testthat blocks',len(re.findall(rb'^test_that\(',now('tests/testthat/test-high-dimensional-09A.R'),re.M))==10)
check('Rd help and pkgdown entries',all((root/('man/'+n+'.Rd')).exists() and n.encode() in now('_pkgdown.yml') for n in ['form_indicator','form_assoc_batch']))
check('only optional Matrix added',now('DESCRIPTION').replace(b'0.2.0.9018',b'0.2.0.9017').replace(b'Suggests: Matrix, ca,',b'Suggests: ca,')==before('DESCRIPTION'))
check('full family adjustment and memory budget',all(q in now('R/high-dimensional.R') for q in [b'n=planned',b'max_pairs',b'max_cells',b'.aff_memory_budget']))
check('both Gram routes and dense reference',all(q in now('R/mca-dimensions.R') for q in [b'Matrix::crossprod',b'Matrix::tcrossprod',b'svd(S',b'if(J<=n)']))
check('mixed MFA explicit opt-in',all(q in now('R/mixed-typology.R') for q in [b'allow_mixed = FALSE',b'.aff_validate_blocks',b'if(any(types=="m")&&!allow_mixed)']))
with (root/'validation/STATIC_CHECKS_09A.csv').open('w') as f:
    w=csv.writer(f);w.writerow(['check','status']);w.writerows(checks)
for n,s in checks: print(s,n)
assert all(s=='PASS' for n,s in checks)
