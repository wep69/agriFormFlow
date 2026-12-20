"""Independent reference calculations, not R execution."""
import numpy as np
from pathlib import Path
z=np.array([[0,1,1],[0,np.nan,1],[np.nan,1,0],[1,np.nan,np.nan]])
present=~np.isnan(z)
counts=[]
for j in range(z.shape[1]-1):
 m=np.zeros((2,2),dtype=int)
 for a,b in z[:,j:j+2]:
  if np.isfinite(a) and np.isfinite(b):m[int(a),int(b)]+=1
 counts.append(m)
pool=sum(counts);P=pool/pool.sum(axis=1,keepdims=True)
checks={'wave visits':np.array_equal(present.sum(axis=0),[3,2,3]),'baseline retention':np.array_equal(present[present[:,0]].sum(axis=0),[3,1,2]),'adjacent denominators':list(map(np.sum,counts))==[1,2],'no gap bridge':np.array_equal(pool,[[0,1],[1,1]]),'undefined origin':counts[0][1].sum()==0,'stochastic rows':np.allclose(P.sum(axis=1),1),'two step scenario':np.allclose(np.array([1,0])@P@P,[.5,.5]),'probability mass conserved':all(np.isclose((np.array([1,0])@np.linalg.matrix_power(P,k)).sum(),1) for k in range(10))}
lines=[f'{"PASS" if v else "FAIL"} {k}' for k,v in checks.items()];print('\n'.join(lines));Path(__file__).with_name('MATH_CHECKS_09N.txt').write_text('\n'.join(lines)+'\n');assert all(checks.values())
