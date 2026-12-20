"""Static candidate checks. Run with the prior 11B source ZIP; no R execution."""
from pathlib import Path
import re,csv,zipfile,hashlib,sys,collections,subprocess,html,yaml
root=Path(__file__).resolve().parents[1]; val=root/'validation'
old=Path(sys.argv[1]); checks=[]
def check(name,ok):
 checks.append((name,'PASS' if ok else 'FAIL')); print(checks[-1]);
def sha(b):return hashlib.sha256(b).hexdigest()
with zipfile.ZipFile(old) as z:
 check('previous archive CRC',z.testzip() is None)
 prev={n.split('/',1)[1]:z.read(n) for n in z.namelist() if '/' in n and not n.endswith('/')}
cur={f.relative_to(root).as_posix():f.read_bytes() for f in root.rglob('*') if f.is_file()}
manifest=list(csv.DictReader(prev['validation/MANIFEST_11B.csv'].decode().splitlines()))
check('previous SHA256 manifest',all(sha(prev[x['path']])==x['sha256'] for x in manifest))
check('all old files retained',set(prev)<=set(cur))
check('all statistical R source, data, tests, help Rd unchanged',all(cur[k]==v for k,v in prev.items() if k.startswith(('R/','data/','tests/','man/','inst/'))))
check('all guides and infographics unchanged',all(cur[k]==v for k,v in prev.items() if k.startswith('cheatsheets/')))
exports=re.findall(r'^export\(([^)]+)\)',cur['NAMESPACE'].decode(),re.M)
check('145 exports and NAMESPACE unchanged',len(exports)==len(set(exports))==145 and cur['NAMESPACE']==prev['NAMESPACE'])
check('15 vignette files retained',len(list((root/'vignettes').glob('*.Rmd')))==15)
config=yaml.safe_load(cur['_pkgdown.yml']); ref=[x for g in config['reference'] for x in g['contents']]; art=[x for g in config['articles'] for x in g['contents']]
check('pkgdown reference exact coverage, no duplicates',set(exports)<=set(ref) and len(ref)==len(set(ref))==151 and len(config['reference'])==21)
check('pkgdown article exact coverage',set(art)=={x.stem for x in (root/'vignettes').glob('*.Rmd')} and len(art)==15)
for p in (root/'.github/workflows').glob('*.yaml'): yaml.safe_load(p.read_text())
check('workflow YAML parse',True)
# Literal lexical dependencies, not package availability or API execution.
dep=list(csv.DictReader((val/'DEPENDENCIES_11C.csv').open())); sym=list(csv.DictReader((val/'ENGINE_SYMBOLS_11C.csv').open())); roles=collections.Counter(x['role'] for x in dep)
check('declared dependency inventory, no new mandatory dependencies',roles=={'Depends':1,'Imports':7,'Suggests':77} and len(dep)==len({x['package'] for x in dep}) and all(x['package'] in {y['package'] for y in dep} for x in sym))
check('expanded engine symbol inventory, unique pairs',len(sym)==len({(x['package'],x['symbol']) for x in sym}) and len(sym)>300)
check('release version and optional pkgload',b'Version: 0.2.0.9038' in cur['DESCRIPTION'] and any(x['package']=='pkgload' and x['role']=='Suggests' for x in dep))
patterns=[re.compile(l,re.I) for l in cur['.Rbuildignore'].decode().splitlines() if l.strip()]
check('development artifacts excluded',all(any(p.search(k) for p in patterns) for k in ('cheatsheets','tools','validation','release','docs','_pkgdown.yml','.github')))
check('essential source roots not excluded',not any(p.search(k) for p in patterns for k in ('DESCRIPTION','NAMESPACE','R','man','data','inst','tests','vignettes')))
# Source scripts referenced by orchestration exist. Delimiter scan is not R parsing.
runner=cur['tools/validate_release_11C.R'].decode(); paths=re.findall(r"(?:script\('[^']+','([^']+\.R)'|file\.path\(stage,'tools','([^']+\.R)')",runner)
check('orchestration scripts available',all((root/'tools'/(a or b)).exists() for a,b in paths) and all((root/'tools'/('validate_'+x+'.R')).exists() for x in ['visual_ca_07A','visual_mca_07B','interactive_08A','longitudinal_09N','preference_09M','predictive_09O']))
def balanced(s):
 stack=[]; quote=None; esc=False; comment=False
 for c in s:
  if comment:
   if c=='\n':comment=False
   continue
  if quote:
   if esc:esc=False
   elif c=='\\':esc=True
   elif c==quote:quote=None
   continue
  if c in "'\"`":quote=c;continue
  if c=='#':comment=True;continue
  if c in '([{':stack.append(c)
  elif c in ')]}':
   if not stack or stack.pop()!= {')':'(',']':'[','}':'{'}[c]:return False
 return not stack and not quote
check('new R scripts balanced delimiters (not syntax validation)',all(balanced(p.read_text()) for p in (root/'tools').glob('*11C.R')))
# Static HTML with embedded citations and MathML. No knitr evaluation.
preview=root/'release/static-vignettes'; preview.mkdir(exist_ok=True)
rows=[]
for f in sorted((root/'vignettes').glob('*.Rmd')):
 text=f.read_text(); text=re.sub(r'^```\{r[^\n]*\}\s*$', '```r',text,flags=re.M)
 # Keep yaml title/bibliography; insert explicit visible status before first heading.
 i=text.find('\n---\n',4); assert i>=0
 text=text[:i+5]+'\n> **Static preview / Prévia estática.** R code has not been executed. This is not a knitted vignette or a validation result.\n\n'+text[i+5:]
 dest=preview/(f.stem+'.html'); cmd=['pandoc','--from=markdown','--to=html5','--standalone','--toc','--citeproc','--mathml','--bibliography='+str(root/'vignettes/references.bib'),'-o',str(dest)]
 z=subprocess.run(cmd,input=text,cwd=root/'vignettes',capture_output=True,text=True,timeout=30)
 h=dest.read_text() if dest.exists() else ''
 rows.append((f.stem,z.returncode,len(re.findall(r'<math\b',h)),len(re.findall(r'id="ref-[^"]+"',h)),z.stderr.strip().replace('\n',' | '),len(h)))
with (val/'PANDOC_PREVIEWS_11C.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['vignette','exit_code','mathml_elements','references','stderr','html_chars']);w.writerows(rows)
check('15 static HTML previews produced without warnings',len(rows)==15 and all(r[1]==0 and not r[4] and r[5]>1000 for r in rows))
check('preview disclaimer present',all('Static preview' in (preview/(r[0]+'.html')).read_text() for r in rows))
check('vignette titles without colon',all(':' not in re.search(r'^title: "(.*)"$',p.read_text(),re.M)[1] for p in (root/'vignettes').glob('*.Rmd')))
with (preview/'index.html').open('w') as f:
 f.write('<!doctype html><html lang="pt-BR"><meta charset="utf-8"><title>Vinhetas estáticas</title><style>body{max-width:820px;margin:3rem auto;padding:0 1rem;font:16px system-ui;line-height:1.65}a{color:#11675f}</style><h1>agriFormFlow | Vinhetas estáticas</h1><p>Versão candidata 0.2.0.9038. Código R não executado. Static previews, not knitted vignettes.</p><ol>')
 for row in rows: f.write(f'<li><a href="{html.escape(row[0])}.html">{html.escape(row[0])}</a></li>')
 f.write('</ol></html>')
with (val/'STATIC_CHECKS_11C.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['check','status']);w.writerows(checks)
print('STATIC',sum(s=='PASS' for _,s in checks),'/',len(checks),'R unavailable here; no dynamic validation')
print('R test blocks (lexical)',sum(len(re.findall(r'\btest_that\s*\(',p.read_text())) for p in (root/'tests/testthat').glob('*.R')),'files',len(list((root/'tests/testthat').glob('test-*.R'))),'symbols',len(sym))
if any(s!='PASS' for _,s in checks):sys.exit(1)
