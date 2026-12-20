"""Independent mathematical reference checks, not execution of the R package."""
import numpy as np
q=np.array([.9,1.0,1.2,1.1]); u=np.array([.04,.05,.06,.05]); m=len(q)
bar=q.mean(); within=u.mean(); between=q.var(ddof=1); total=within+(1+1/m)*between
checks={'pooled mean':np.isclose(bar,1.05),'within variance':np.isclose(within,.05),'between variance':np.isclose(between,1/60),'total variance':np.isclose(total,.05+1.25/60),'nonnegative variance':total>=within,'permutation invariance':np.isclose(total,u[::-1].mean()+(1+1/m)*q[::-1].var(ddof=1)),'zero between variance':np.isclose(within+(1+1/m)*np.repeat(1.,m).var(ddof=1),within),'delta only missing':np.array_equal(np.where([False,True,False],np.array([1.,2.,3.])+.5,[1.,2.,3.]),[1.,2.5,3.])}
for name,ok in checks.items():print(('PASS' if ok else 'FAIL'),name)
assert all(checks.values())
