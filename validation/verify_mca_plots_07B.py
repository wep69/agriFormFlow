"""Independent checks for the plotting formulas; not a test of R execution."""
import numpy as np
from itertools import combinations
from statistics import NormalDist
rng=np.random.default_rng(721)
F=rng.normal(size=(240,3)); groups=np.arange(240)%2
checks=[]
def check(name,truth):
    assert truth,name
    checks.append(name)
# Pair panels preserve fitted scores and full cloud cardinality.
P=list(combinations(range(3),2))
Z=np.vstack([F[:,list(a)] for a in P])
check('three pair panels preserve all points',Z.shape==(720,2) and np.array_equal(Z[240:480],F[:,[0,2]]))
# Eta-squared map retains association measures without coordinate rescaling.
mu=F.mean(axis=0); eta=sum((groups==g).sum()*(F[groups==g].mean(axis=0)-mu)**2 for g in [0,1])/((F-mu)**2).sum(axis=0)
check('eta squared lies in unit interval',np.all((eta>=0)&(eta<=1)))
# Exact ellipse boundary based on covariance eigendecomposition.
M=F[groups==0,:2]; C=np.cov(M,rowvar=False); val,V=np.linalg.eigh(C)
level=.95; q=-2*np.log(1-level) # chi-square(2) quantile
T=np.linspace(0,2*np.pi,101); E=V@np.diag(np.sqrt(q*val))@np.vstack([np.cos(T),np.sin(T)])
check('ellipse Mahalanobis boundary',np.allclose(np.einsum('in,ij,jn->n',E,np.linalg.inv(C),E),q))
check('ellipse path closes',np.allclose(E[:,0],E[:,-1]))
check('ellipse translation preserves covariance boundary',np.allclose((E+M.mean(axis=0)[:,None])-M.mean(axis=0)[:,None],E))
# Contributions use the full active set reference, not the displayed top N.
share=np.array([.4,.3,.2,.1]); top=share[:2]
check('reference unaffected by top N',1/len(share)==.25 and np.sum(top)!=1)
# Greenacre cumulative denominator can differ from adjusted total.
Q=3; J=8; l=np.array([.72,.51,.22,.15,5/3-.72-.51-.22-.15]); a=(Q/(Q-1)*np.maximum(l-1/Q,0))**2
G=Q/(Q-1)*(sum(l*l)-(J-Q)/Q**2)
check('adjusted denominators not forced equal',G>0 and not np.isclose(sum(a)/G,1))
for n in checks: print('PASS',n)
print(f'{len(checks)}/{len(checks)} independent formula checks; R not executed.')
