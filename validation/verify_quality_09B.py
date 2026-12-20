"""Independent arithmetic checks only, not an execution of R functions."""
from pathlib import Path
import csv, itertools, math, statistics, sys
root=Path(sys.argv[1]); checks=[]
def check(label,ok): checks.append((label,'PASS' if ok else 'FAIL'))
def longest(row):
    runs=[len(list(g)) for key,g in itertools.groupby(row) if key is not None]
    return max(runs,default=None)
def metrics(row,minimum=3,k=3):
    x=[v for v in row if v is not None]
    if len(x)<minimum:return (None,)*5
    l=longest(row)
    return l,l/len(x),statistics.stdev(x)/(k-1),sum(v in (1,k) for v in x)/len(x),sum(v==k for v in x)/len(x)
a,b,c,d=[metrics(z) for z in [[1,1,1,1],[1,None,1,1],[1,3,2,1],[None]*4]]
check('constant run and zero variability',a==(4,1,0,1,0))
check('missing separates runs',b[:3]==(2,2/3,0))
check('mixed run and sample standard deviation',c[0]==1 and math.isclose(c[2],math.sqrt(11/12)/2))
check('raw extreme and agreement proportions',c[3:]==(.75,.25))
check('all missing not assessed',d==(None,)*5)
rows=[[1,2,3],[1,2,3],[1,None,3],[2,2,3]]
dups=[None if None in x else sum(y==x for y in rows)>1 for x in rows]
check('complete duplicate candidates only',dups==[True,True,None,False])
flags=[True,False,None]
check('rule denominator excludes unavailable',sum(x is True for x in flags)/sum(x is not None for x in flags)==.5)
check('floor and ceiling use observed anchors',sum(x==1 for x in [1,None,3,None])/2==.5 and sum(x==3 for x in [1,None,3,None])/2==.5)
with (root/'validation/MATH_CHECKS_09B.csv').open('w') as f:
    w=csv.writer(f);w.writerow(['check','status']);w.writerows(checks)
for n,s in checks:print(s,n)
assert all(s=='PASS' for n,s in checks)
