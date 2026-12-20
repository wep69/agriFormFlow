"""Static verification only, not an R parser or R execution."""
from pathlib import Path
import zipfile,sys,re,csv,hashlib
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
new_r=['tools/simulation_scenarios_09P.R','tools/validate_methodology_09P.R','tools/run_validation_09P.R','tests/testthat/test-integrated-validation-09P.R']
scenarios=re.findall(rb'^    (\w+)=S\(',cur[new_r[0]],re.M)
old_manifest=list(csv.DictReader(cur['validation/MANIFEST_09O.csv'].decode().splitlines()))
checks={
 'prior files retained':set(prev)<=set(cur),
 'all prior files byte-identical except DESCRIPTION and NEWS':all(cur[k]==v for k,v in prev.items() if k not in {'DESCRIPTION','NEWS.md'}),
 'prior manifest agrees with previous archive':all(r['path'] in prev and len(prev[r['path']])==int(r['bytes']) and hashlib.sha256(prev[r['path']]).hexdigest()==r['sha256'] for r in old_manifest),
 '145 exports exactly preserved':exp(cur['NAMESPACE'])==exp(prev['NAMESPACE']) and len(exp(cur['NAMESPACE']))==145,
 'all previous R files preserved':all(cur[k]==v for k,v in prev.items() if k.startswith('R/')),
 '15 source vignettes preserved':len(list((root/'vignettes').glob('*.Rmd')))==15 and all(cur[k]==v for k,v in prev.items() if k.startswith('vignettes/')),
 'version only in DESCRIPTION':cur['DESCRIPTION']==prev['DESCRIPTION'].replace(b'Version: 0.2.0.9032',b'Version: 0.2.0.9033',1),
 'new R source delimiters balanced (not R parser)':all(balanced(cur[k].decode()) for k in new_r),
 '13 named scenarios':len(scenarios)==len(set(scenarios))==13,
 '7 new testthat blocks':cur[new_r[-1]].count(b'test_that(')==7,
 '18 independent reference result rows':len(list(csv.DictReader(cur['validation/REFERENCE_SIMULATION_09P.csv'].decode().splitlines())))==18,
 '11 independent reference assertions pass':sum(x.startswith('PASS ') for x in cur['validation/MATH_CHECKS_09P.txt'].decode().splitlines())==11 and b'FAIL ' not in cur['validation/MATH_CHECKS_09P.txt']
}
with (root/'validation/STATIC_CHECKS_09P.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['check','status']);w.writerows((k,'PASS' if v else 'FAIL') for k,v in checks.items())
for k,v in checks.items():print(('PASS' if v else 'FAIL')+' '+k)
assert all(checks.values())
