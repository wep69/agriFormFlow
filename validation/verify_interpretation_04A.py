"""Static checks only. No R parsing, execution, or numerical validation claimed."""
from pathlib import Path
import csv, re, sys, zipfile, hashlib
root=Path(sys.argv[1]); baseline=Path(sys.argv[2]); results=[]
def check(label, condition):
    results.append((label,'PASS' if condition else 'FAIL'))
    if not condition: print('FAIL:',label)
def lexical_balance(s):
    pairs={')':'(',']':'[','}':'{'}; stack=[]; quote=None; i=0
    while i<len(s):
        c=s[i]
        if quote:
            if c=='\\': i+=2; continue
            if c==quote: quote=None
        elif c=='#':
            j=s.find('\n',i)
            if j<0: break
            i=j; continue
        elif c in "'\"`": quote=c
        elif c in '([{': stack.append(c)
        elif c in ')]}':
            if not stack or stack.pop()!=pairs[c]: return False
        i+=1
    return not stack and quote is None
old=zipfile.ZipFile(baseline)
def before(rel): return old.read('agriFormFlow/'+rel).decode('utf-8')
def now(rel): return (root/rel).read_text(encoding='utf-8')
exports=lambda s:re.findall(r'^export\(([^)]+)\)',s,re.M)
check('public exports unchanged (58)',exports(before('NAMESPACE'))==exports(now('NAMESPACE')) and len(exports(now('NAMESPACE')))==58)
methods=re.findall(r'^S3method\(interpret,([^)]+)\)',now('NAMESPACE'),re.M)
rtext='\n'.join(p.read_text(encoding='utf-8') for p in (root/'R').glob('*.R'))
check('all registered interpretation methods defined, no duplicates',len(set(methods))==len(methods) and all(re.search(r'^interpret\.'+re.escape(x)+r'\s*<-\s*function\(',rtext,re.M) for x in methods))
check('seven new S3 methods',len(methods)-len(re.findall(r'^S3method\(interpret,([^)]+)\)',before('NAMESPACE'),re.M))==7)
# Remove only the additive class wrappers and new documentation text, then compare complete numerical source.
classes=['agri_ca_diagnostics','agri_mca_diagnostics','agri_mca_inertia','agri_form_arch','agri_form_catpca']
unchanged=True
for rel in ['R/ca.R','R/mca.R','R/mca-dimensions.R']:
    s=now(rel); s=re.sub(r'(?m)^#\x27 @return A list with class `[^`]+`, compatible with `interpret\(\)`. ',"#' @return ",s)
    s=re.sub(r',class=c\("(?:'+ '|'.join(classes)+r')","list"\)\)', '', s)
    # The return wrappers are the only added structure(list expressions in these files.
    for marker in ['eigen=data.frame','method=x$method,inertia=data.frame','spectrum=tab','cloud=cloud,axes=axes','method="CATPCA"']:
        s=s.replace('structure(list('+marker,'list('+marker)
    unchanged &= s==before(rel)
check('numerical source unchanged except five additive result classes and return docs',unchanged)
check('DESCRIPTION differs only in version',now('DESCRIPTION').replace('0.2.0.9010','0.2.0.9009')==before('DESCRIPTION'))
check('all R and test R delimiters balanced (lexical, not parser)',all(lexical_balance(p.read_text(encoding='utf-8')) for p in list((root/'R').glob('*.R'))+list((root/'tests').rglob('*.R'))))
check('new bilingual R source uses ASCII and Unicode escapes',all((root/f).read_bytes().isascii() for f in ['R/interpret-diagnostics.R','R/orchestration-interpret.R','R/report.R']))
check('15 vignette files preserved',len(list((root/'vignettes').glob('*.Rmd')))==15 and all((root/n.removeprefix('agriFormFlow/')).exists() for n in old.namelist() if n.startswith('agriFormFlow/vignettes/') and n.endswith('.Rmd')))
check('11 added testthat blocks',len(re.findall(r'^test_that\(',now('tests/testthat/test-interpretation-04A.R'),re.M))==11)
check('new report options documented in source and Rd',all(a in now('R/report.R') and a in now('man/form_report.Rd') for a in ['language','interpretation','top_n','adjusted_inertia']))
check('all prior archive files retained',all((root/n.removeprefix('agriFormFlow/')).is_file() for n in old.namelist() if not n.endswith('/')))
with (root/'validation/STATIC_CHECKS_04A.csv').open('w',newline='',encoding='utf-8') as f:
    w=csv.writer(f);w.writerow(['check','status']);w.writerows(results)
print(f'{sum(s=="PASS" for _,s in results)}/{len(results)} static checks passed')
if any(s=='FAIL' for _,s in results): sys.exit(1)
