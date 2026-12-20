"""Independent mathematical checks, not execution of R adapters."""
import numpy as np
rng=np.random.default_rng(331)
n=150
codes=[rng.integers(0,k,n) for k in [3,3,2]]
Z=np.column_stack([np.eye(k)[c] for k,c in zip([3,3,2],codes)])
Q=3
w=np.ones(n)/n
c=w@Z/Q
S=np.sqrt(w)[:,None]*(Z/Q-c)/np.sqrt(c)
u,s,vt=np.linalg.svd(S,full_matrices=False)
lam=s*s
B=S.T@S
lb=np.linalg.svd(B,compute_uv=False)**2
checks={}
checks['indicator total inertia']=np.isclose(lam.sum(),(Z.shape[1]-Q)/Q)
checks['Burt eigenvalues squared']=np.allclose(lb,lam**2)
checks['rank bound']=np.linalg.matrix_rank(S)<=Z.shape[1]-Q
checks['category contribution sums']=np.allclose((vt[:2,:]**2).sum(axis=1),1)
checks['individual contribution sums']=np.allclose((u[:,:2]**2).sum(axis=0),1)
ww=np.arange(1,n+1,dtype=float); ww/=ww.sum()
cm=ww@Z/Q
Sw=np.sqrt(ww)[:,None]*(Z/Q-cm)/np.sqrt(cm)
checks['weighted centering']=np.allclose(np.sqrt(ww)@Sw,0)
keep=np.arange(Z.shape[1])!=0
checks['specific passive subset has reduced inertia']=np.linalg.norm(Sw[:,keep])**2 < np.linalg.norm(Sw)**2
for name,ok in checks.items():
    print(f'{name}: {"PASS" if ok else "FAIL"}')
assert all(checks.values())
