"""Independent mathematical checks, not execution of R adapters."""
import numpy as np, scipy.sparse as sp, csv
from pathlib import Path
rng=np.random.default_rng(2026)
checks=[]
def check(name,x):
    checks.append((name,'PASS' if x else 'FAIL')); assert x,name
def indicator(codes,levels):
    n,Q=codes.shape; off=np.r_[0,np.cumsum(levels)[:-1]]
    return sp.csc_matrix((np.ones(n*Q),(np.tile(np.arange(n),Q),(codes+off).T.ravel())),shape=(n,sum(levels)))
for label,n,Q,L in [('column',120,5,4),('row',12,8,5)]:
    code=np.column_stack([rng.permutation(np.arange(n)%L) for _ in range(Q)])
    Z=indicator(code,[L]*Q); J=Z.shape[1]; p=np.asarray(Z.mean(axis=0)).ravel(); k=min(n-1,J-Q)
    S=(Z.toarray()-p)/np.sqrt(n*Q*p)
    e=np.linalg.svd(S,compute_uv=False)[:k]**2
    if J<=n:
        G=(Z.T@Z).toarray()/(n*Q*np.sqrt(np.outer(p,p)))-np.sqrt(np.outer(p,p))/Q
    else:
        W=Z@sp.diags(1/np.sqrt(p)); G=(W@W.T).toarray()/(n*Q)-1/n
    v=np.linalg.eigvalsh(G)[::-1][:k]
    check(label+' Gram equivalence',np.allclose(e,v,atol=1e-12))
    check(label+' total inertia',np.isclose(e.sum(),(J-Q)/Q))
    check(label+' indicator row sum',np.all(np.asarray(Z.sum(axis=1)).ravel()==Q))
    check(label+' positive semidefinite',np.linalg.eigvalsh(G).min()>-1e-12)
# Memory comparison in Python, no R timing claim.
n,Q,L=5000,100,10
codes=np.column_stack([rng.permutation(np.arange(n)%L) for _ in range(Q)])
Z=indicator(codes,[L]*Q)
bytes_=Z.data.nbytes+Z.indices.nbytes+Z.indptr.nbytes
dense=8*n*Q*L
check('sparse array bytes below dense',bytes_<dense)
root=Path(__file__).parent
with (root/'MATH_CHECKS_09A.csv').open('w') as f:
    w=csv.writer(f);w.writerow(['check','status']);w.writerows(checks)
with (root/'MEMORY_REFERENCE_09A.csv').open('w') as f:
    w=csv.writer(f);w.writerow(['n','Q','J','nnz','dense_numeric_bytes','scipy_csc_array_bytes','dense_over_sparse']);w.writerow([n,Q,Q*L,Z.nnz,dense,bytes_,dense/bytes_])
print(checks);print('dense',dense,'CSC arrays',bytes_,'ratio',dense/bytes_)
