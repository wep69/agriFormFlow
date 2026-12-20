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
check('prior exports plus four',set(re.findall(rb'^export\(.*\)',before('NAMESPACE'),re.M)) < set(re.findall(rb'^export\(.*\)',now('NAMESPACE'),re.M)) and len(re.findall(rb'^export\(',now('NAMESPACE'),re.M))==72)
check('prior numerical code unchanged',all(now(n.removeprefix('agriFormFlow/'))==old.read(n) for n in old.namelist() if n.startswith('agriFormFlow/R/') and n.endswith('.R') and n.rsplit('/',1)[-1] not in ['publication-tables.R','report.R']))
check('prior files retained',all((root/n.removeprefix('agriFormFlow/')).exists() for n in old.namelist() if not n.endswith('/')))
check('R and tests delimiters balanced (not R parser)',all(balance(p.read_text()) for p in list((root/'R').glob('*.R'))+list((root/'tests').rglob('*.R'))))
check('15 vignettes retained',len(list((root/'vignettes').glob('*.Rmd')))==15)
check('10 new testthat blocks',len(re.findall(rb'^test_that\(',now('tests/testthat/test-response-quality-09B.R'),re.M))==10)
check('Rd help and pkgdown entries',all((root/('man/'+n+'.Rd')).exists() and n.encode() in now('_pkgdown.yml') for n in ['form_response_quality','form_response_style','form_consistency','form_quality_sensitivity']))
check('no new dependencies',now('DESCRIPTION').replace(b'0.2.0.9019',b'0.2.0.9018')==before('DESCRIPTION'))
check('semantic masking and no automatic thresholds',all(q in now('R/response-quality.R') for q in [b'.aff_missing_map(x)',b'd[[v]][hit] <- NA',b'thresholds=list()',b'if(is.null(t)) return']))
check('individual exports require opt-in',all(q in now('R/publication-tables.R') for q in [b'if(include_individuals) {add("quality_metrics"',b'if(include_individuals) add("consistency_flags"']))
check('explicit sensitivity and survey protection',all(q in now('R/response-quality.R') for q in [b'!is.logical(exclude)',b'!is.null(data$design)',b'analysis(data)',b'analysis(sub)']))
with (root/'validation/STATIC_CHECKS_09B.csv').open('w') as f:
    w=csv.writer(f);w.writerow(['check','status']);w.writerows(checks)
for n,s in checks: print(s,n)
assert all(s=='PASS' for n,s in checks)
