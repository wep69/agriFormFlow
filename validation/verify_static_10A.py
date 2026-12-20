"""Static validation and fixture regeneration; does not parse or execute R."""
from pathlib import Path
import zipfile,sys,re,csv,hashlib,tempfile,runpy
root=Path(__file__).resolve().parent.parent
with zipfile.ZipFile(sys.argv[1]) as z:
    prev={n.split('/',1)[1]:z.read(n) for n in z.namelist() if '/' in n and not n.endswith('/')}
cur={p.relative_to(root).as_posix():p.read_bytes() for p in root.rglob('*') if p.is_file()}
exp=lambda b:set(re.findall(rb'^export\(([^)]+)\)',b,re.M))
def balanced(s):
    stack=[];quote=None;esc=False;comment=False
    for c in s:
        if comment:
            if c=='\n':comment=False
        elif quote:
            if esc:esc=False
            elif c=='\\':esc=True
            elif c==quote:quote=None
        elif c=='#':comment=True
        elif c in '\"\'`':quote=c
        elif c in '([{':stack.append(c)
        elif c in ')]}':
            if not stack or stack.pop()!='([{'[')]}'.index(c)]:return False
    return not stack and not quote
v='vignettes/v12-agronomic-case-studies.Rmd'
allowed={'DESCRIPTION','NEWS.md',v}
new_r=['tools/run_agronomic_10A.R','inst/examples/agronomy/load_cases.R','tests/testthat/test-agronomic-cases-10A.R']
old_manifest=list(csv.DictReader(prev['validation/MANIFEST_09P.csv'].decode().splitlines()))
labels=re.findall(rb'^```\{r\s+([^,}\s]+)',cur[v],re.M)
chunks=re.findall(rb'^```\{r case10a[^\n]*\}\n(.*?)^```',cur[v],re.M|re.S)
stages=re.findall(rb"(?:<-|^)stage\('([0-9]+_[^']+)'",cur[new_r[0]],re.M)
fixtures=['farm_development','farm_validation','scale_exploration','scale_confirmation']
with tempfile.TemporaryDirectory() as tmp:
    ns=runpy.run_path(str(root/'tools/generate_agronomic_10A.py'))
    ns['farms'].__globals__['ROOT']=Path(tmp)
    ns['farms'](240,10401,'T','farm_development.csv');ns['farms'](160,10402,'V','farm_validation.csv')
    ns['scale'](320,10403,'E','scale_exploration.csv');ns['scale'](320,10404,'C','scale_confirmation.csv')
    regenerated=all((Path(tmp)/(n+'.csv')).read_bytes()==cur['inst/examples/agronomy/'+n+'.csv'] for n in fixtures)
checks={
 'prior files retained':set(prev)<=set(cur),
 'prior files byte-identical except three declared changes':all(cur[k]==v for k,v in prev.items() if k not in allowed),
 'prior manifest agrees with previous archive':all(r['path'] in prev and len(prev[r['path']])==int(r['bytes']) and hashlib.sha256(prev[r['path']]).hexdigest()==r['sha256'] for r in old_manifest),
 '145 exports exactly preserved':exp(cur['NAMESPACE'])==exp(prev['NAMESPACE']) and len(exp(cur['NAMESPACE']))==145,
 'all previous R statistical source files preserved':all(cur[k]==v for k,v in prev.items() if k.startswith('R/')),
 'DESCRIPTION changes version only':cur['DESCRIPTION']==prev['DESCRIPTION'].replace(b'Version: 0.2.0.9033',b'Version: 0.2.0.9034',1),
 '15 source vignettes and prior agronomic vignette text preserved':len(list((root/'vignettes').glob('*.Rmd')))==15 and cur[v].startswith(prev[v]) and all(cur[k]==x for k,x in prev.items() if k.startswith('vignettes/') and k!=v),
 'new R source and appendix chunks delimiters balanced (not R parser)':all(balanced(cur[k].decode()) for k in new_r) and len(chunks)==5 and all(balanced(k.decode()) for k in chunks),
 'new chunk labels unique and appendix eval FALSE':len(set(re.findall(rb'^```\{r\s+(case10a[^,}\s]+)',cur[v],re.M)))==5 and cur[v].count(b'eval=FALSE}',len(prev[v]))==5 and all(labels.count(k)==1 for k in labels if k.startswith(b'case10a')),
 'four fixed CSVs regenerate byte-identically':regenerated,
 '22 named and unique runner stages':len(stages)==len(set(stages))==22,
 'six new testthat blocks':cur[new_r[-1]].count(b'test_that(')==6,
 '35 numerical reference rows and ten independent assertions':len(list(csv.DictReader(cur['validation/REFERENCE_AGRONOMY_10A.csv'].decode().splitlines())))==35 and sum(x.startswith('PASS ') for x in cur['validation/MATH_CHECKS_10A.txt'].decode().splitlines())==10 and b'FAIL ' not in cur['validation/MATH_CHECKS_10A.txt']
}
with (root/'validation/STATIC_CHECKS_10A.csv').open('w',newline='') as f:
    w=csv.writer(f);w.writerow(['check','status']);w.writerows((k,'PASS' if v else 'FAIL') for k,v in checks.items())
for k,v in checks.items():print(('PASS' if v else 'FAIL')+' '+k)
assert all(checks.values())
