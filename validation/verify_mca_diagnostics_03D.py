"""Independent formula checks. This does not execute the R implementation."""
import numpy as np
from itertools import combinations
rng=np.random.default_rng(938)
n=180
blocks=[np.eye(k)[rng.integers(k,size=n)] for k in (3,2,3)]
Z=np.column_stack(blocks); Q=len(blocks)
results=[]
def check(name, cond):
    assert cond, name
    results.append(name)

def geometry(w, active):
    w=np.asarray(w,dtype=float);w/=w.sum()
    p=w@Z; h=(Z[:,active]-p[active])/np.sqrt(Q*p[active])
    U,s,Vt=np.linalg.svd(np.sqrt(w[:,None])*h,full_matrices=False)
    rank=np.sum(s>1e-10); s=s[:rank]; V=Vt[:rank].T
    F=h@V; C=V*s/np.sqrt(p[active,None]/Q)
    ctr=(p[active,None]/Q)*C**2/s**2
    ictr=w[:,None]*F**2/s**2
    cd2=1/p[active]-1; id2=np.sum(h*h,axis=1)
    ccos=C*C/cd2[:,None]; icos=F*F/id2[:,None]
    eta=np.vstack([np.sum((b.T@(w[:,None]*F))**2/(w@b)[:,None],axis=0)/s**2 for b in blocks])
    return w,p,F,C,ctr,ictr,ccos,icos,eta,s
w,p,F,C,c,i,cc,ic,eta,s=geometry(np.ones(n),np.arange(Z.shape[1]))
check('category axis shares sum to one', np.allclose(c.sum(axis=0),1))
check('respondent axis shares sum to one', np.allclose(i.sum(axis=0),1))
check('variable shares sum to one',np.allclose(np.stack([c[:3].sum(axis=0),c[3:5].sum(axis=0),c[5:].sum(axis=0)]).sum(axis=0),1))
check('ordinary eta2 equals Q * eigenvalue * variable contribution',np.allclose(eta,Q*s**2*np.stack([c[:3].sum(axis=0),c[3:5].sum(axis=0),c[5:].sum(axis=0)])))
check('full category and respondent cos2 sum to one',np.allclose(cc.sum(axis=1),1) and np.allclose(ic.sum(axis=1),1))
check('retained cos2 bounded by one',np.all(cc[:,:2].sum(axis=1)<=1+1e-10) and np.all(ic[:,:2].sum(axis=1)<=1+1e-10))
# finite-population variance of a random group mean, exact enumeration
x=np.array([-2.,-1.,0.,1.,4.]); m=2; N=len(x)
means=np.array([x[list(j)].mean() for j in combinations(range(N),m)])
check('v-test denominator matches exact random-group mean variance',np.allclose(means.var(),x.var()*(N-m)/(m*(N-1))))
# weighted specific geometry, one passive category
w2,p2,F2,C2,c2,i2,cc2,ic2,e2,s2=geometry(np.arange(1,n+1),np.arange(1,Z.shape[1]))
check('specific MCA weighted normalization and bounded eta2',np.allclose(c2.sum(axis=0),1) and np.allclose(i2.sum(axis=0),1) and np.all(e2<=1+1e-10))
check('weighted specific full distances match full squared coordinates',np.allclose(cc2.sum(axis=1),1) and np.allclose(ic2.sum(axis=1),1))
# Supplementary conditional profiles, no extra contribution to active fit
h=(Z-p)/np.sqrt(Q*p); group=rng.integers(2,size=n)==1
cond=h[group].mean(axis=0)
check('supplementary profile squared distance equals barycentre full score distance',np.allclose(np.sum(cond**2),np.sum(F[group].mean(axis=0)**2)))
for name in results: print('PASS:',name)
print(f'{len(results)}/{len(results)} independent formula checks; R code not executed.')
