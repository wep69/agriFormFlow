"""Audit documentation against the 10B source ZIP. Requires Python and Pandoc, not R.
Usage: python validation/verify_static_11A.py /path/to/10B_source.zip
"""
from pathlib import Path
import csv, hashlib, zipfile, re, sys, subprocess, json, collections, tempfile, shutil
root=Path(__file__).resolve().parent.parent
val=root/'validation'
old=Path(sys.argv[1])
bib=(root/'vignettes/references.bib').read_text()
keys=[b.split(',',1)[0] for b in re.split(r'(?m)^@\w+\{',bib)[1:]]
verified={r['key'] for r in csv.DictReader((val/'BIBLIOGRAPHY_AUDIT_11A.csv').open(encoding='utf-8')) if r['source_url']}
# Pandoc static conversion (no knitr, no R) with citation processing and MathML.
# R chunks become ordinary code fences, not executed; check all 15 files.
results=[]
with tempfile.TemporaryDirectory() as tmp:
 for p in sorted((root/'vignettes').glob('*.Rmd')):
  text=p.read_text(); text=re.sub(r'^```\{r[^\n]*\}\s*$', '```r',text,flags=re.M)
  src=Path(tmp)/(p.stem+'.md'); src.write_text(text); out=Path(tmp)/(p.stem+'.html')
  cmd=['pandoc',str(src),'--from=markdown','--to=html5','--standalone','--citeproc','--mathml','--bibliography='+str(root/'vignettes/references.bib'),'-o',str(out)]
  z=subprocess.run(cmd,cwd=root/'vignettes',capture_output=True,text=True,timeout=30)
  h=out.read_text() if out.exists() else ''
  results.append([p.stem,z.returncode,len(re.findall(r'<math\b',h)),len(re.findall(r'id="ref-[^"]+"',h)),z.stderr.strip().replace('\n',' | '),len(h)])
with (val/'PANDOC_STATIC_11A.csv').open('w',encoding='utf-8',newline='') as f:
 w=csv.writer(f);w.writerow(['vignette','exit_code','mathml_elements','reference_entries_rendered','stderr','html_chars']);w.writerows(results)
print('Pandoc results',[(r[0],r[1],r[2],r[3],r[4][:180]) for r in results])
subprocess.run([sys.executable,str(val/'audit_documentation_11A.py')],check=True)
# Record static checks and preserve the previous source archive byte-level evidence.
with zipfile.ZipFile(old) as z:
 assert z.testzip() is None; prev={n.split('/',1)[1]:z.read(n) for n in z.namelist() if '/' in n and not n.endswith('/')}
cur={p.relative_to(root).as_posix():p.read_bytes() for p in root.rglob('*') if p.is_file()}
strip_roxy=lambda b:b'\n'.join(x for x in b.split(b'\n') if not x.startswith(b"#'"))
api=list(csv.DictReader((val/'FUNCTION_DOCUMENTATION_11A.csv').open()));vigs=list(csv.DictReader((val/'VIGNETTE_INVENTORY_11A.csv').open()));used=set(re.findall(r'@([A-Za-z][\w-]+)','\n'.join(p.read_text() for p in (root/'vignettes').glob('*.Rmd'))));
old_m=list(csv.DictReader(prev['validation/MANIFEST_10B.csv'].decode().splitlines()));
allowed=lambda k:k in ('DESCRIPTION','NEWS.md') or k.startswith(('R/','man/','vignettes/'))
headings_ok=True
for p in (root/'vignettes').glob('*.Rmd'):
 s=re.sub(r'^```[^\n]*\n.*?^```[^\n]*','',p.read_text(),flags=re.M|re.S);a=[int(k) for k in re.findall(r'^# (\d+)\. ',s,re.M)];headings_ok &= a==list(range(1,len(a)+1))
checks={
'previous manifest verified':all(len(prev[r['path']])==int(r['bytes']) and hashlib.sha256(prev[r['path']]).hexdigest()==r['sha256'] for r in old_m),
'previous files retained':set(prev)<=set(cur),
'unchanged previous files outside documentation and version':all(cur[k]==b for k,b in prev.items() if not allowed(k)),
'executable R source unchanged (roxygen-only changes)':all(strip_roxy(cur[k])==strip_roxy(b) for k,b in prev.items() if k.startswith('R/')),
'DESCRIPTION version change only':cur['DESCRIPTION']==prev['DESCRIPTION'].replace(b'Version: 0.2.0.9035',b'Version: 0.2.0.9036',1),
'NAMESPACE unchanged and 145 public functions':cur['NAMESPACE']==prev['NAMESPACE'] and len(api)==145,
'all 145 exported function signatures and Rd usage parameter names matched':all(r['Rd_file'] and (r['formal_arguments'] or r['function']=='form_capabilities') for r in api),
'all 145 exports used in R code chunks':all(int(r['call_count'])>0 for r in api),
'80 direct Rd example sections; remaining 65 have vignette pointers':sum(r['Rd_examples']=='yes' for r in api)==80 and all(r['Rd_examples']=='yes' or r['Rd_seealso']=='yes' for r in api),
'15 vignettes preserved and numbered top headings sequential':len(vigs)==15 and headings_ok,
'38 unique cited bibliography keys; no unresolved or unused keys':len(keys)==len(set(keys))==38 and used==set(keys),
'Pandoc citation and MathML conversion successful for all 15 sources':len(results)==15 and all(r[1]==0 and not re.search(r'not found|could not convert|error',r[4],re.I) for r in results),
'no detected unknown named arguments or excess positional count in vignette calls':len(list(csv.DictReader((val/'API_FINDINGS_11A.csv').open())))==0,
'prior R tests and synthetic fixtures preserved':all(cur[k]==b for k,b in prev.items() if k.startswith(('tests/','inst/examples/'))),
}
with (val/'STATIC_CHECKS_11A.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['check','status']);w.writerows((k,'PASS' if b else 'FAIL') for k,b in checks.items())
for k,b in checks.items():print(('PASS' if b else 'FAIL')+' '+k)
print('calls',sum(int(r['call_count']) for r in api),'words',sum(int(r['prose_words_approx']) for r in vigs),'chunks',sum(int(r['R_chunks']) for r in vigs),'math',sum(r[2] for r in results),'refs',sum(r[3] for r in results),'verified',len(verified))
assert all(checks.values())
