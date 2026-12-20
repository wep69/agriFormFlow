"""Independent mathematical checks, not an execution of R code."""
import numpy as np
from itertools import permutations
from scipy.special import softmax
from scipy.optimize import minimize
from scipy.stats import norm
rng=np.random.default_rng(42)
X=rng.normal(size=(150,3,2)); b=np.array([-0.8,0.9]); u=X@b
P=softmax(u,axis=1)
y=np.array([rng.choice(3,p=p) for p in P]); i=np.arange(len(y))
checks={}
checks['softmax sums to one']=np.allclose(P.sum(1),1)
checks['additive within-task constants cancel']=np.allclose(P,softmax(u+1000,axis=1))
checks['row permutations preserve probabilities']=np.allclose(P[:,::-1],softmax(u[:,::-1],axis=1))
C=X-X.mean(1,keepdims=True)
checks['within-task rank detects constants']=np.linalg.matrix_rank(np.c_[C.reshape(-1,2),np.zeros(450)])==2
f=lambda v:-np.log(softmax(X@v,axis=1)[i,y]).sum()
g=lambda v:(np.einsum('ij,ijk->ik',softmax(X@v,axis=1),X)-X[i,y]).sum(0)
h=1e-5; fd=np.array([(f(b+np.eye(2)[j]*h)-f(b-np.eye(2)[j]*h))/(2*h) for j in range(2)])
checks['conditional likelihood gradient']=np.allclose(fd,g(b),rtol=1e-6,atol=1e-6)
util=np.array([0.,.7,-.3]); pairs=list(permutations(range(3),2)); diff=np.array([util[j]-util[k] for j,k in pairs]); probs=softmax(diff)
checks['MaxDiff ordered pairs exhaust probability']=len(pairs)==6 and np.isclose(probs.sum(),1)
checks['opposite MaxDiff pair odds']=np.isclose(probs[0]/probs[pairs.index(pairs[0][::-1])],np.exp(2*diff[0]))
wtp=lambda b:-b[1]/b[0]; grad=np.array([b[1]/b[0]**2,-1/b[0]])
fd=np.array([(wtp(b+np.eye(2)[j]*h)-wtp(b-np.eye(2)[j]*h))/(2*h) for j in range(2)])
checks['WTP delta gradient']=np.allclose(fd,grad,rtol=1e-6)
V=np.array([[.02,.004],[.004,.03]])
checks['WTP delta variance positive']=grad@V@grad>0
checks['range importance sums to one']=np.isclose((np.abs(b)*[7,4]/sum(np.abs(b)*[7,4])).sum(),1)
w=np.exp(util); checks['Bradley-Terry equals two-item Plackett-Luce']=np.isclose(w[0]/(w[0]+w[1]),1/(1+np.exp(util[1]-util[0])))
for k,v in checks.items(): print(('PASS' if v else 'FAIL')+' '+k)
assert all(checks.values())
print(f'{sum(checks.values())}/{len(checks)} checks passed. R not executed.')
