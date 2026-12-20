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
check('prior exports plus two',set(re.findall(rb'^export\(.*\)',before('NAMESPACE'),re.M)) < set(re.findall(rb'^export\(.*\)',now('NAMESPACE'),re.M)) and len(re.findall(rb'^export\(',now('NAMESPACE'),re.M))==66)
check('numerical and static graphics unchanged',all(now('R/'+p)==before('R/'+p) for p in ['ca.R','mca.R','boot-metrics.R','ca-resampling.R','mca-resampling.R','mca-dimensions.R','ca-plots.R','mca-plots.R','publication-tables.R']))
check('prior files retained',all((root/n.removeprefix('agriFormFlow/')).exists() for n in old.namelist() if not n.endswith('/')))
check('R and test delimiters balanced (not R parser)',all(balance(p.read_text()) for p in list((root/'R').glob('*.R'))+list((root/'tests').rglob('*.R'))))
check('15 vignettes retained',len(list((root/'vignettes').glob('*.Rmd')))==15)
check('9 new testthat blocks',len(re.findall(rb'^test_that\(',now('tests/testthat/test-interactive-08A.R'),re.M))==9)
check('Rd help and pkgdown entries',all((root/('man/'+n+'.Rd')).exists() and n.encode() in now('_pkgdown.yml') for n in ['form_plot_interactive','form_export_html']))
check('only optional htmlwidgets added',now('DESCRIPTION').replace(b'0.2.0.9017',b'0.2.0.9016').replace(b'plotly, htmlwidgets, shiny',b'plotly, shiny')==before('DESCRIPTION'))
check('new R source ASCII',now('R/interactive-plots.R').isascii())
check('HTML export requests selfcontained and Pandoc',all(q in now('R/interactive-plots.R') for q in [b'selfcontained=TRUE',b'pandoc_available()',b'no external-resource fallback']))
check('Shiny has explicit event and stale result check',all(q in now('R/app.R') for q in [b'eventReactive(input$ip_run_boot',b'identical(b$spec,spec)',b'ip_html',b'ip_png',b'ip_table']))
with (root/'validation/STATIC_CHECKS_08A.csv').open('w') as f:
    w=csv.writer(f);w.writerow(['check','status']);w.writerows(checks)
for n,s in checks: print(s,n)
assert all(s=='PASS' for n,s in checks)
