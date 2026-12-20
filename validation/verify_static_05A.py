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
check('NAMESPACE identical; 58 exports',now('NAMESPACE')==before('NAMESPACE') and len(re.findall(rb'^export\(',now('NAMESPACE'),re.M))==58)
check('DESCRIPTION only version changed',now('DESCRIPTION').replace(b'0.2.0.9011',b'0.2.0.9010')==before('DESCRIPTION'))
check('all prior R files except ca unchanged',all(now(n.removeprefix('agriFormFlow/'))==old.read(n) for n in old.namelist() if n.startswith('agriFormFlow/R/') and n.endswith('.R') and not n.endswith('/ca.R')))
check('R and test delimiters balanced (not R parser)',all(balance(p.read_text()) for p in list((root/'R').glob('*.R'))+list((root/'tests').rglob('*.R'))))
check('prior files retained',all((root/n.removeprefix('agriFormFlow/')).exists() for n in old.namelist() if not n.endswith('/')))
check('15 vignettes retained',len(list((root/'vignettes').glob('*.Rmd')))==15)
check('10 new testthat blocks',len(re.findall(rb'^test_that\(',now('tests/testthat/test-ca-resampling-05A.R'),re.M))==10)
check('all new arguments in Rd',all(x.encode() in now('man/ca_stability.Rd') for x in ['nd','type','alignment','resampling','min_success']))
check('cabootcrs explicit level',b'crpercent=round(100*conf_level)' in now('R/ca.R'))
check('new R source ASCII',now('R/ca-resampling.R').isascii())
with (root/'validation/STATIC_CHECKS_05A.csv').open('w') as f:
    w=csv.writer(f);w.writerow(['check','status']);w.writerows(checks)
for n,s in checks: print(s,n)
assert all(s=='PASS' for n,s in checks)
