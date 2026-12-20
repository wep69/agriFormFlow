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
check('prior exports preserved plus two',set(re.findall(rb'^export\(.*\)',before('NAMESPACE'),re.M)) < set(re.findall(rb'^export\(.*\)',now('NAMESPACE'),re.M)) and len(re.findall(rb'^export\(',now('NAMESPACE'),re.M))==61)
check('resampling and inertia numerical code unchanged',all(now('R/'+p)==before('R/'+p) for p in ['boot-metrics.R','ca-resampling.R','mca-resampling.R','mca-dimensions.R']))
check('prior files retained',all((root/n.removeprefix('agriFormFlow/')).exists() for n in old.namelist() if not n.endswith('/')))
check('R and test delimiters balanced (not R parser)',all(balance(p.read_text()) for p in list((root/'R').glob('*.R'))+list((root/'tests').rglob('*.R'))))
check('15 vignettes retained',len(list((root/'vignettes').glob('*.Rmd')))==15)
check('10 new testthat blocks',len(re.findall(rb'^test_that\(',now('tests/testthat/test-publication-tables-06A.R'),re.M))==10)
check('both Rd help files and pkgdown entries',all((root/'man'/f'{n}.Rd').exists() and n.encode() in now('_pkgdown.yml') for n in ['form_table','form_export_table']))
check('Imports unchanged and export motors optional',re.search(rb'^Imports:.*',before('DESCRIPTION'),re.M).group()==re.search(rb'^Imports:.*',now('DESCRIPTION'),re.M).group() and b'withr, officer, openxlsx' in now('DESCRIPTION'))
check('new R source ASCII',now('R/publication-tables.R').isascii())
check('raw and display separate plus report support',b'raw=raw,display=lapply(raw' in now('R/publication-tables.R') and b'agri_form_tables' in now('R/report.R'))
with (root/'validation/STATIC_CHECKS_06A.csv').open('w') as f:
    w=csv.writer(f);w.writerow(['check','status']);w.writerows(checks)
for n,s in checks: print(s,n)
assert all(s=='PASS' for n,s in checks)
