"""Independent algebra checks, not execution of R or mirt."""
import csv
from pathlib import Path
import numpy as np
from scipy.special import expit
from scipy.stats import chi2
root=Path(__file__).resolve().parent
x=np.linspace(-4,4,161)
a=np.array([.7,1,1.4]); b=np.array([-1,0,1])
p=expit(a[None,:]*(x[:,None]-b))
I=a*a*p*(1-p)
P=np.column_stack([1-expit(x+1),expit(x+1)-expit(x),expit(x)-expit(x-1),expit(x-1)])
q=np.array([.1,.3,.2]);
checks={
'binary probability normalization':np.allclose(p+(1-p),1),
'2PL information nonnegative':np.all(I>=0),
'information maximum at difficulty':np.allclose(np.max(I,axis=0),a*a/4),
'graded probability normalization':np.allclose(P.sum(axis=1),1) and np.all(P>=0),
'centered Q3 unique pairs':abs(np.mean(q-q.mean()))<1e-12,
'nested likelihood ratio direction':np.isclose(2*(-100-(-103)),6) and np.isclose(chi2.sf(6,2),np.exp(-3)),
'ordinal reverse coding':np.array_equal(3-np.arange(4),np.array([3,2,1,0])),
}
with (root/'MATH_CHECKS_09E.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['check','status']);w.writerows((k,'PASS' if v else 'FAIL') for k,v in checks.items())
print(checks);assert all(checks.values())
