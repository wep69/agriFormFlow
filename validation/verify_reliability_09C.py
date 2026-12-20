"""Independent algebra checks, not execution of R code."""
import numpy as np, csv
from pathlib import Path
rng=np.random.default_rng(62)
x=rng.normal(size=(200,1))+rng.normal(scale=.8,size=(200,4))
s=np.cov(x,rowvar=False); r=np.corrcoef(x,rowvar=False)
def alpha(s):
    k=len(s); return k/(k-1)*(1-np.trace(s)/s.sum())
checks={}
checks['alpha covariance equals variance-of-sum formula']=np.isclose(alpha(s),4/3*(1-np.var(x,axis=0,ddof=1).sum()/np.var(x.sum(1),ddof=1)))
checks['standardized alpha equals mean interitem formula']=np.isclose(alpha(r),4*r[np.triu_indices(4,1)].mean()/(1+3*r[np.triu_indices(4,1)].mean()))
checks['alpha scale invariant']=np.isclose(alpha(s),alpha(s*100))
checks['alpha drop recomputed on subset']=np.isclose(alpha(s[1:,1:]),alpha(np.cov(x[:,1:],rowvar=False)))
checks['corrected item-total equals covariance expression']=np.isclose(np.corrcoef(x[:,0],x[:,1:].sum(1))[0,1],s[0,1:].sum()/np.sqrt(s[0,0]*s[1:,1:].sum()))
l=np.array([.6,.7,.8,.5]); u=1-l*l; model=np.outer(l,l)+np.diag(u)
w=l.sum()**2/(l.sum()**2+u.sum()); checks['omega equals true variance over model total']=np.isclose(w,l.sum()**2/model.sum())
checks['omega sign orientation invariant']=np.isclose(w,(-l).sum()**2/((-l).sum()**2+u.sum()))
checks['reverse coding recovers identical item']=np.array_equal(4-np.array([3,2,1]),np.array([1,2,3]))
checks['ordinal non-PD diagnostic detects indefinite matrix']=np.linalg.eigvalsh(np.array([[1,.9,.9],[.9,1,-.9],[.9,-.9,1]])).min()<0
with (Path(__file__).parent/'MATH_CHECKS_09C.csv').open('w',newline='') as f:
    w=csv.writer(f); w.writerow(['check','status']); w.writerows((k,'PASS' if v else 'FAIL') for k,v in checks.items())
assert all(checks.values()); print(f'{len(checks)}/{len(checks)} independent algebra checks passed')
