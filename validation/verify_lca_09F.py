"""Independent mathematical reference checks, not execution of package R code."""
import numpy as np, csv
from pathlib import Path
from itertools import permutations
from scipy.special import logsumexp
from sklearn.metrics import adjusted_rand_score
p1=np.array([[.8,.2],[.2,.8]]); p2=np.array([[.9,.1],[.1,.9]])
P=np.array([.5,.5]); n=100
E=n*p1.T@(p2*P[:,None]); results={}
results['pair expected counts sum']=np.isclose(E.sum(),n)
results['pair marginals']=np.allclose(E.sum(0),n*(P@p2)) and np.allclose(E.sum(1),n*(P@p1))
z=np.array([[0,0],[1,1],[0,1]]); lp=np.log(P)[None,:]+np.log(p1[:,z[:,0]].T)+np.log(p2[:,z[:,1]].T)
post=np.exp(lp-logsumexp(lp,axis=1,keepdims=True))
results['posterior row sums']=np.allclose(post.sum(1),1)
results['posterior direct Bayes']=np.isclose(post[0,0],.72/(.72+.02))
def entropy(q):
    a=q[q>0]; return 1+np.sum(a*np.log(a))/(q.shape[0]*np.log(q.shape[1]))
results['entropy deterministic and uniform']=np.isclose(entropy(np.eye(2)),1) and np.isclose(entropy(np.full((4,2),.5)),0)
ref=[p1,p2];draw=[v[::-1] for v in ref]; costs=[(sum(np.sum((a-b[list(idx)])**2) for a,b in zip(ref,draw))/len(ref),idx) for idx in permutations(range(2))]
results['label alignment']=min(costs)==(0.,(1,0))
results['ARI invariant and discordant']=np.isclose(adjusted_rand_score([1,1,2,2],[2,2,1,1]),1) and np.isclose(adjusted_rand_score([1,1,2,2],[1,2,1,2]),-.5)
ct=np.array([[30,20],[10,40]]); expected=np.outer(ct.sum(1),ct.sum(0))/ct.sum(); expected_lca=ct.sum()*np.outer(ct.sum(1)/ct.sum(),ct.sum(0)/ct.sum())
results['one-class Pearson independence']=np.allclose(expected,expected_lca)
# reference parameter count: five binary items, two classes and one covariate + intercept
# compute second formula independently rather than rounded constant
results['parameter count and SABIC']=2*5+1*2==12 and np.isclose(-2*(-200)+12*np.log((500+2)/24),400+12*(np.log(502)-np.log(24)))
with Path(__file__).with_name('MATH_CHECKS_09F.csv').open('w',newline='') as f:
    w=csv.writer(f);w.writerow(['check','status']);w.writerows((k,'PASS' if v else 'FAIL') for k,v in results.items())
print(results); assert all(results.values())
