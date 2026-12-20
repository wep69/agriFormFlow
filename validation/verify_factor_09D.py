"""Independent algebra checks for factor diagnostics. No R execution."""
import numpy as np,csv
from pathlib import Path
rng=np.random.default_rng(98)
L=np.array([[.7,.1],[.8,.03],[.65,-.05],[.1,.75],[.03,.8],[-.05,.65]])
Phi=np.array([[1,.4],[.4,1.]])
C=L@Phi@L.T; h=np.diag(C); R=C+np.diag(1-h)
smc=1-1/np.diag(np.linalg.inv(R)); A=R.copy(); np.fill_diagonal(A,smc)
checks={}
checks['pattern times Phi equals factor-indicator covariance']=np.allclose(L@Phi,np.c_[L[:,0]+.4*L[:,1],.4*L[:,0]+L[:,1]])
checks['oblique communalities include cross terms']=np.allclose(h,L[:,0]**2+L[:,1]**2+.8*L[:,0]*L[:,1])
checks['communalities and uniqueness reconstruct unit diagonal']=np.allclose(np.diag(R),1)
checks['SMC matches regression variance fraction']=all(np.isclose(smc[j],R[j,np.arange(6)!=j]@np.linalg.solve(R[np.ix_(np.arange(6)!=j,np.arange(6)!=j)],R[np.arange(6)!=j,j])) for j in range(6))
checks['reduced spectrum sums to SMC trace']=np.isclose(np.linalg.eigvalsh(A).sum(),smc.sum())
checks['reduced spectrum differs from PCA spectrum']=not np.allclose(np.linalg.eigvalsh(A),np.linalg.eigvalsh(R))
z=rng.integers(1,5,size=(600,6)); zp=np.column_stack([rng.permutation(z[:,j]) for j in range(6)])
checks['column permutations preserve category margins']=np.array_equal(np.sort(z,axis=0),np.sort(zp,axis=0))
checks['factor degrees of freedom for six items and two factors']=((6-2)**2-6-2)/2==4
checks['leading consecutive retention differs from counting all exceedances']=np.cumprod([True,False,True]).sum()==1
with (Path(__file__).parent/'MATH_CHECKS_09D.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['check','status']);w.writerows((k,'PASS' if v else 'FAIL') for k,v in checks.items())
assert all(checks.values());print(f'{len(checks)}/{len(checks)} algebra checks passed')
