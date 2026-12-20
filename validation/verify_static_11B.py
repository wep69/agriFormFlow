"""Static guide and package integrity checks; does not run R."""
from pathlib import Path
import csv,json,re,zipfile,sys,hashlib,xml.etree.ElementTree as ET
from html.parser import HTMLParser
from PIL import Image
import fitz
root=Path(__file__).resolve().parents[1]
current=root/'cheatsheets/current'
def mask(s):
    out=list(s); q=None; esc=False; comment=False
    for i,c in enumerate(s):
        if comment:
            if c=='\n':comment=False
            else:out[i]=' '
        elif q:
            if c!='\n':out[i]=' '
            if esc:esc=False
            elif c=='\\':esc=True
            elif c==q:q=None
        elif c in "'\"`":q=c;out[i]=' '
        elif c=='#':comment=True;out[i]=' '
    return ''.join(out)
def args(s, start):
    m=mask(s[start:]); depth=0; last=1; out=[]
    for i,c in enumerate(m):
        if c in '([{':depth+=1
        elif c in ')]}':
            depth-=1
            if depth==0:
                if s[start+last:start+i].strip():out.append(s[start+last:start+i].strip())
                return out
        elif c==',' and depth==1:
            out.append(s[start+last:start+i].strip());last=i+1
    return None
def names(xs):return [re.split(r'\s*=',x,maxsplit=1)[0].strip() for x in xs]

exports=set(re.findall(r'^export\(([^)]+)\)',(root/'NAMESPACE').read_text(),re.M))
G=json.loads((current/'guide_content_11B.json').read_text())
api={r['function']:r for r in csv.DictReader((root/'validation/FUNCTION_DOCUMENTATION_11A.csv').open())}
names_list=[f['name'] for g in G for f in g['functions']]
issues=[]; calls=0
for g in G:
 code=g['example']; m=mask(code)
 for hit in re.finditer(r'\b([A-Za-z][\w.]*)\s*(\()',m):
  fn=hit[1]
  if fn not in exports: continue
  calls+=1; aa=args(code,hit.start(2)); formals=api[fn]['formal_arguments'].split('; ') if api[fn]['formal_arguments'] else []
  if aa is None: issues.append((fn,'unclosed call')); continue
  named=[k[1] for a in aa if (k:=re.match(r'^([\w.]+)\s*=(?!=)',a))]
  if '...' not in formals and (set(named)-set(formals) or len(aa)>len(formals)):issues.append((fn,str(aa)))
class Links(HTMLParser):
 def __init__(self):super().__init__();self.links=[];self.ids=set()
 def handle_starttag(self,tag,attrs):
  a=dict(attrs)
  if 'id' in a:self.ids.add(a['id'])
  if tag=='a' and 'href' in a:self.links.append(a['href'])
checks={};pdf_ok=True; bounds_ok=True; svg_ok=True; png_ok=True; high_ok=True; html_ok=True; vector_ok=True; counts=[]
for lang,stem in [('en','agriFormFlow_guide_en'),('pt','agriFormFlow_guia_pt-BR')]:
 d=fitz.open(current/(stem+'.pdf'));pdf_ok &=len(d)==20 and len(d.get_toc())==20
 for i,page in enumerate(d):
  txt=page.get_text(); expected=G[i-1]['functions'] if i else []
  pdf_ok &= all(f['name'] in txt for f in expected) and '0.2.0.9037' in txt and '\ufffd' not in txt
  bounds_ok &= all(0<=b[0]<=b[2]<=page.rect.width+.01 and 0<=b[1]<=b[3]<=page.rect.height+.01 for b in page.get_text('blocks'))
  vector_ok &= len(page.get_images())==0
  n=f'{i+1:02d}_'+('selection' if i==0 else G[i-1]['key']); folder=current/'infographics'/lang
  svg=ET.parse(folder/(n+'.svg'));svg_ok &= svg.getroot().tag.endswith('svg')
  with Image.open(folder/(n+'.png')) as im:png_ok &= abs(im.info['dpi'][0]-300)<1 and im.width>=2480 and im.height>=3507;im.verify()
 with Image.open(current/(stem+'_selection_600dpi.png')) as im:high_ok &= abs(im.info['dpi'][0]-600)<1 and im.width>=4960 and im.height>=7014;im.verify()
 h=current/(stem+'.html');ht=h.read_text();p=Links();p.feed(ht)
 html_ok &= all(('#'+l[1:] == l and l[1:] in p.ids) if l.startswith('#') else (h.parent/l).is_file() for l in p.links)
 html_ok &= all('<code>'+fn+'</code>' in ht for fn in exports) and len(p.ids.intersection({g['key'] for g in G}))==19
 counts.append((lang,len(d),len(d.get_toc())))
with zipfile.ZipFile(sys.argv[1]) as z:
 assert z.testzip() is None
 prev={n.split('/',1)[1]:z.read(n) for n in z.namelist() if '/' in n and not n.endswith('/')}
cur={p.relative_to(root).as_posix():p.read_bytes() for p in root.rglob('*') if p.is_file()}
old_manifest=list(csv.DictReader(prev['validation/MANIFEST_11A.csv'].decode().splitlines()))
index=list(csv.DictReader((current/'api_index_11B.csv').open(encoding='utf-8-sig')))
checks={
 'prior manifest verified':all(len(prev[r['path']])==int(r['bytes']) and hashlib.sha256(prev[r['path']]).hexdigest()==r['sha256'] for r in old_manifest),
 'all previous files retained':set(prev)<=set(cur),
 'only DESCRIPTION NEWS README changed among previous files':all(cur[k]==b for k,b in prev.items() if k not in ('DESCRIPTION','NEWS.md','README.md')),
 'DESCRIPTION version only':cur['DESCRIPTION']==prev['DESCRIPTION'].replace(b'Version: 0.2.0.9036',b'Version: 0.2.0.9037',1),
 '145 exports exactly once in 19 families':len(names_list)==len(set(names_list))==len(exports)==145 and set(names_list)==exports and len(G)==19,
 'complete bilingual CSV index and valid vignette references':len(index)==145 and {r['function'] for r in index}==exports and all(r['purpose_en'] and r['purpose_pt'] and (root/'vignettes'/(r['vignette_with_example']+'.Rmd')).is_file() for r in index),
 '19 workflows and example snippets, no detected argument mismatch':not issues and calls>19 and all(len(g['flow_en'])==len(g['flow_pt'])==3 and g['example'] for g in G),
 '20 searchable bookmarked PDF pages per language with all expected functions':pdf_ok,
 'PDF text bounds within page':bounds_ok,
 'PDF vector-only pages, including mathematical notation':vector_ok and sum(bool(g['equation']) for g in G)==10,
 '40 parseable SVG pages':svg_ok and len(list((current/'infographics').rglob('*.svg')))==40,
 '40 page PNGs at 300 dpi':png_ok and len(list((current/'infographics').rglob('*.png')))==40,
 '2 overview PNGs at 600 dpi':high_ok,
 'two offline HTML guides with valid links and all exports':html_ok,
 '15 unchanged vignettes and unchanged R tests':len(list((root/'vignettes').glob('*.Rmd')))==15 and all(cur[k]==v for k,v in prev.items() if k.startswith(('R/','tests/','vignettes/','man/'))),
}
with (root/'validation/STATIC_CHECKS_11B.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['check','status']);w.writerows((k,'PASS' if b else 'FAIL') for k,b in checks.items())
for k,b in checks.items():print(('PASS' if b else 'FAIL')+' '+k)
print('Example calls:',calls,'issues:',issues,'PDF counts:',counts)
assert all(checks.values())
