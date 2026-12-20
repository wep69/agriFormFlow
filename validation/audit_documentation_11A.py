from pathlib import Path
import re, csv, collections, json, sys
root=Path(__file__).resolve().parent.parent
# Mask string literals and comments while preserving character positions.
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
exports=set(re.findall(r'^export\(([^)]+)\)',(root/'NAMESPACE').read_text(),re.M)); defs={}
for f in (root/'R').glob('*.R'):
    s=f.read_text();m=mask(s)
    for g in re.finditer(r'^\s*([\w.]+)\s*<-\s*function\s*(\()',m,re.M):
        if g[1] in exports:defs[g[1]]=(f.name,names(args(s,g.start(2))))
rd={}; usageissues=[]
for f in (root/'man').glob('*.Rd'):
    s=f.read_text();
    for a in re.findall(r'\\alias\{([^}]+)\}',s):
        if a not in exports:continue
        rd[a]=f
        match=re.search(r'\\usage\{\s*'+re.escape(a)+r'\s*(\()',s)
        if not match:usageissues.append((a,'usage not located'));continue
        ar=args(s,match.start(1)); ar=names(ar) if ar is not None else []
        if a in defs and ar!=defs[a][1]:usageissues.append((a,'Rd '+str(ar)+' vs source '+str(defs[a][1])))
print('source missing',exports-defs.keys(),'usage discrepancies',usageissues)
chunks={}; rows=[]; calls=collections.defaultdict(list); suspicious=[]
for f in sorted((root/'vignettes').glob('*.Rmd')):
    s=f.read_text(); cs=list(re.finditer(r'^```\{r([^\n]*)\}\s*\n(.*?)^```',s,re.M|re.S));chunks[f.stem]=cs
    for ch in cs:
        label=ch[1].strip().split(',')[0].strip();code=ch[2];masked=mask(code)
        for g in re.finditer(r'\b([A-Za-z][\w.]*)\s*(\()',masked):
            fn=g[1]
            if fn not in exports:continue
            calls[fn].append((f.stem,label or '(unnamed)'))
            aa=args(code,g.start(2));
            if aa is None or fn not in defs:continue
            formals=defs[fn][1];named=[];pos=0
            for a in aa:
                k=re.match(r'^([\w.]+)\s*=(?!=)',a)
                if k:named.append(k[1])
                else:pos+=1
            for k in named:
                if k not in formals and '...' not in formals:suspicious.append((f.stem,label,fn,k,'partial' if sum(x.startswith(k) for x in formals)==1 else 'unknown'))
            if '...' not in formals and pos+len(named)>len(formals):suspicious.append((f.stem,label,fn,str(pos+len(named)),'too many args'))
    prose=re.sub(r'^```[^\n]*\n.*?^```[^\n]*','',s,flags=re.M|re.S)
    rows.append([f.stem,len(s.splitlines()),len(prose.split()),len(cs),sum('eval=FALSE' in re.sub(r'\s','',ch[1]) for ch in cs),len(set(re.findall(r'@([A-Za-z][\w-]+)',prose)))])
print('vignette calls covered',len(calls),'missing',sorted(exports-calls.keys()));print('named issues',len(suspicious));print(*suspicious,sep='\n')
print('total chunks',sum(r[3] for r in rows))

# Persist evidence for each exported function and each vignette.
def save(name, header, data):
    with (root/'validation'/name).open('w',encoding='utf-8',newline='') as f:
        w=csv.writer(f);w.writerow(header);w.writerows(data)
save('FUNCTION_DOCUMENTATION_11A.csv',['function','R_source','formal_arguments','Rd_file','Rd_examples','Rd_seealso','vignettes_with_code','call_count','chunk_locations'],
    [[fn,defs[fn][0],'; '.join(defs[fn][1]),rd[fn].name,'yes' if '\\examples{' in rd[fn].read_text() else 'no','yes' if '\\seealso{' in rd[fn].read_text() else 'no','; '.join(dict.fromkeys(x[0] for x in calls[fn])),len(calls[fn]),'; '.join(dict.fromkeys('/'.join(x) for x in calls[fn]))] for fn in sorted(exports)])
save('VIGNETTE_INVENTORY_11A.csv',['vignette','lines','prose_words_approx','R_chunks','explicit_eval_false_chunks','citation_keys'],rows)
save('API_FINDINGS_11A.csv',['vignette','chunk','function','argument','finding'],suspicious)
assert exports==set(defs)==set(rd)==set(calls)
assert not usageissues and not suspicious
