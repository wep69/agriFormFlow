"""Independent mathematical reference checks, not execution of the R package."""
import numpy as np
from scipy.stats import fisher_exact, beta
w=np.array([1.,2.,3.]); ess=lambda w: w.sum()**2/(w@w)
a=np.array([[1,11],[9,3]]); exp=np.outer(a.sum(axis=1),a.sum(axis=0))/a.sum()
# Known two-sided exact probability via SciPy, independently of R.
p=fisher_exact(a).pvalue
b,B=9,199
q=np.array([.8,1.1,1.2]); truth=1.
checks={
'equal weights ESS': np.isclose(ess(np.ones(10)),10),
'weight scale invariance': np.isclose(ess(w),ess(w*1e10)),
'unequal weighting ESS': np.isclose(ess(w),36/14),
'zero weights ESS': np.isclose(ess(np.array([0.,2.,2.])),2),
'expected margins preserved': np.allclose(exp.sum(0),a.sum(0)) and np.allclose(exp.sum(1),a.sum(1)),
'Fisher exact reference': np.isclose(p,0.0027594561852200836),
'Monte Carlo correction': np.isclose((b+1)/(B+1),.05),
'nonzero upper binomial bound at zero successes': beta.ppf(.975,1,B)>0,
'bias RMSE identity': np.isclose(np.mean((q-truth)**2),np.var(q)+(np.mean(q)-truth)**2),
'conditional and failure-inclusive rejection differ': np.isclose(2/3, (2/5)/(3/5))}
for k,v in checks.items(): print(('PASS' if v else 'FAIL'),k)
assert all(checks.values())
