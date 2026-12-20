"""Independent numerical checks of MCA resampling formulae, not execution of R."""
import numpy as np
rng=np.random.default_rng(82)
x=rng.integers(0,3,(300,4)); n,q=x.shape
z=np.concatenate([(x[:,i,None]==np.arange(3)).astype(float) for i in range(q)],axis=1)
p=z/z.sum(); r=p.sum(1); c=p.sum(0)
s=(p-r[:,None]*c)/np.sqrt(r[:,None]*c)
u,d,vt=np.linalg.svd(s,full_matrices=False); k=3
f=u[:,:k]*d[:k]/np.sqrt(r[:,None]); g=vt[:k,:].T*d[:k]/np.sqrt(c[:,None]); standard=f/d[:k]
assert np.allclose(z.T@standard/z.sum(0)[:,None],g); print('PASS indicator centroid identity')
idx=rng.integers(0,n,n); zb=z[idx]; partial=zb.T@standard[idx]/zb.sum(0)[:,None]
assert np.allclose(partial,np.stack([standard[idx[zb[:,j]==1]].mean(0) for j in range(z.shape[1]) ])); print('PASS fixed-axis projection with resampled multiplicities')
assert np.allclose((z.T@standard[:,0]/z.sum(0)),g[:,0]); print('PASS one-dimensional projection')
rot,_=np.linalg.qr(rng.normal(size=(k,k))); draw=g@rot; w=c
u2,_,v2=np.linalg.svd((draw*np.sqrt(w[:,None])).T@(g*np.sqrt(w[:,None]))); Q=u2@v2
assert np.allclose(Q.T@Q,np.eye(k)) and np.allclose(draw@Q,g); print('PASS weighted Procrustes recovery')
sign=np.array([-1,1,-1]); dd=g*sign; M=(dd*np.sqrt(w[:,None])).T@(g*np.sqrt(w[:,None])); assert np.allclose(dd*np.where(np.diag(M)<0,-1,1),g); print('PASS sign alignment')
perm=np.column_stack([rng.permutation(x[:,j]) for j in range(q)]); assert all(np.array_equal(np.bincount(x[:,j]),np.bincount(perm[:,j])) for j in range(q)); print('PASS permutation margins')
assert np.allclose(np.sum(d**2),(z.shape[1]-q)/q); print('PASS total indicator inertia')
assert np.allclose((1+np.sum(np.array([.2,.4,.5,.8])>=.5))/5,.6); print('PASS Monte Carlo correction with ties')
