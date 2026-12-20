"""Independent mathematical checks, not R execution."""
import numpy as np
from itertools import product

def calc(d):
    Q=d.shape[1]; blocks=[np.eye(int(d[:,j].max())+1)[d[:,j]] for j in range(Q)]
    Z=np.column_stack(blocks); n,J=Z.shape;p=Z.mean(0)
    S=(Z-p)/np.sqrt(n*Q*p); l=np.linalg.svd(S,compute_uv=False)[:min(n-1,J-Q)]**2
    a=(Q/(Q-1)*np.maximum(l-1/Q,0))**2
    G=Q/(Q-1)*(np.sum(l*l)-(J-Q)/Q**2)
    B=Z.T@Z; P=B/B.sum(); m=P.sum(0); H=(P-np.outer(m,m))/np.sqrt(np.outer(m,m))
    return l,a,G,H,blocks

def check(label,truth):
    assert truth,label
    print('PASS',label)
D=np.array(list(product(range(3),range(2),range(3))))
l,a,G,H,b=calc(D)
check('factorial independence: spectrum equals 1/Q',np.allclose(l,1/3))
check('factorial independence: adjusted numerator and denominator vanish',np.allclose(a,0) and abs(G)<1e-12)
D=np.column_stack([np.repeat([0,1],10)]*2);l,a,G,H,b=calc(D)
check('perfect association: one positive dimension and full adjusted fit',np.allclose(l,[1,0]) and np.allclose(a,[1,0]) and np.isclose(G,1))
rng=np.random.default_rng(78);D=np.column_stack([rng.integers(k,size=130) for k in [3,2,4,3]])
l,a,G,H,b=calc(D); Q=D.shape[1];J=sum(z.shape[1] for z in b)
check('ordinary inertia trace',np.isclose(l.sum(),(J-Q)/Q))
check('Burt inertia equals squared indicator spectrum',np.isclose(np.sum(H**2),sum(l*l)))
starts=np.cumsum([0]+[z.shape[1] for z in b]); off=0
for i in range(Q):
    for j in range(Q):
        if i!=j: off+=np.sum(H[starts[i]:starts[i+1],starts[j]:starts[j+1]]**2)
check('Greenacre denominator equals scaled off-diagonal inertia',np.isclose(G,Q/(Q-1)*off))
check('Benzecri sums to 100 percent',np.isclose(sum(100*a/a.sum()),100))
check('Greenacre sum is bounded without renormalizing',0<sum(100*a/G)<=100+1e-10)
x=np.arange(-3.,4.); y=x*x; w=np.arange(1.,8.); A=np.column_stack([np.ones(len(x)),x,x*x]); beta=np.linalg.lstsq(A*np.sqrt(w[:,None]),y*np.sqrt(w),rcond=None)[0]
check('weighted quadratic arch fits exactly',np.allclose(A@beta,y))
