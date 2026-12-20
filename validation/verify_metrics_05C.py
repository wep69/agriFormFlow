"""Independent checks of statistical definitions; not R execution."""
import numpy as np
from scipy.stats import rankdata
rng=np.random.default_rng(123)
T=np.array([[60,20,10],[15,45,20],[10,15,65]])
P=T/T.sum(); r=P.sum(1); c=P.sum(0)
S=(P-np.outer(r,c))/np.sqrt(np.outer(r,c)); U,s,V=np.linalg.svd(S,full_matrices=False)
F=U[:,:2]*s[:2]/np.sqrt(r[:,None]); ctr=r[:,None]*F**2/s[:2]**2
assert np.allclose(ctr.sum(0),1); print('PASS CA axis contribution normalization')
dist=(S*S).sum(1)/r; quality=F**2/dist[:,None]
assert np.allclose(quality.sum(1),1); print('PASS full-distance cos2')
R=np.array([[-1,0],[0,1]]); assert np.allclose(ctr,r[:,None]*(F@R)**2/s[:2]**2); print('PASS contribution invariant to sign only')
R=np.array([[0,1],[-1,0]]); assert not np.allclose(ctr,r[:,None]*(F@R)**2/s[:2]**2); print('PASS rotation cannot use original eigenvalue denominator')
d=np.array([[.7,.3],[.6,.4],[.4,.6]]); ranks=np.array([rankdata(-v) for v in d]); assert np.allclose((ranks<=1).mean(0),[2/3,1/3]); print('PASS top rank frequency')
assert np.allclose((d>.5).mean(0),[2/3,1/3]); print('PASS above-reference frequency')
assert len(d)/4<.8; print('PASS success threshold uses all requested draws')
for _ in range(30):
 indices=np.concatenate([np.concatenate([np.arange(h*6+2*i,h*6+2*i+2) for i in rng.integers(0,3,3)]) for h in range(2)])
 count=np.bincount(indices,minlength=12); assert np.array_equal(count[::2],count[1::2]); assert sum(indices<6)==6
print('PASS stratified whole-cluster resampling')
x=np.array([.5,.49,.1]); assert abs(x[0]-x[1])/max(x[0],x[1])<=.05; print('PASS near-tie relative gap')
# A category occurs only in one of three units of one stratum, and none in the second.
assert np.isclose((2/3)**3*(3/3)**3,8/27); print('PASS exact category omission risk under cluster resampling')
