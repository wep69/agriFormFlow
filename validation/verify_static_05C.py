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
check('prior exports preserved, one new export',set(re.findall(rb'^export\(.*\)',before('NAMESPACE'),re.M)) < set(re.findall(rb'^export\(.*\)',now('NAMESPACE'),re.M)) and len(re.findall(rb'^export\(',now('NAMESPACE'),re.M))==59)
check('prior CA MCA numerical core unchanged',all(now('R/'+p)==before('R/'+p) for p in ['ca.R','mca.R','ca-resampling.R','mca-resampling.R','mca-dimensions.R']))
check('prior files retained',all((root/n.removeprefix('agriFormFlow/')).exists() for n in old.namelist() if not n.endswith('/')))
check('R and test delimiters balanced (not R parser)',all(balance(p.read_text()) for p in list((root/'R').glob('*.R'))+list((root/'tests').rglob('*.R'))))
check('15 vignettes retained',len(list((root/'vignettes').glob('*.Rmd')))==15)
check('8 new testthat blocks',len(re.findall(rb'^test_that\(',now('tests/testthat/test-boot-metrics-05C.R'),re.M))==8)
check('documentation arguments present',all(x.encode() in now('man/form_boot_metrics.Rd') for x in ['workers','strata','psu','gap_tol','min_alignment','keep_draws','min_success']))
check('parallel declared and explicit replicate streams',b'parallel' in now('DESCRIPTION') and b'parallel::nextRNGStream' in now('R/boot-metrics.R'))
check('new R source ASCII',now('R/boot-metrics.R').isascii())
check('S3 and report registration',b'S3method(interpret,agri_boot_metrics)' in now('NAMESPACE') and b'agri_boot_metrics' in now('R/report.R'))
with (root/'validation/STATIC_CHECKS_05C.csv').open('w') as f:
    w=csv.writer(f);w.writerow(['check','status']);w.writerows(checks)
for n,s in checks: print(s,n)
assert all(s=='PASS' for n,s in checks)
