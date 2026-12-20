"""Independent arithmetic only; not an execution of R or nonprobsvy."""
import numpy as np
s=np.array([0,0,0,1]); y=np.array([0,0,1,1]); N=np.array([30.,70.]); w=N[s]/np.bincount(s)[s]
wm=lambda x,z: np.average(x,weights=z)
cap=np.minimum(w,np.quantile(w,.5)); ess=lambda z:z.sum()**2/(z@z)
# Exact two-cell constructed population with unequal participation.
Y=np.array([.2,.8]); p=np.array([.5,.1]); counts=N*p
true=wm(Y,N); m=np.array([.1,.4]); mcorrect=Y.copy()
dr=lambda pp,mm: (N@mm+np.sum(counts/pp*(Y-mm)))/N.sum()
checks={
 'cell totals reproduced':np.allclose(np.bincount(s,weights=w),N),
 'adjusted mean':np.isclose(wm(y,w),.8),
 'unweighted mean':np.isclose(y.mean(),.5),
 'weight scale invariance':np.isclose(wm(y,w*7),wm(y,w)),
 'Kish scale invariance':np.isclose(ess(w),ess(w*7)),
 'cap mean':np.isclose(wm(y,cap),.5),
 'cap ESS':np.isclose(ess(cap),4),
 'calibration residual zero':np.allclose(np.array([np.ones(4),s])@w,[100,70]),
 'DR identity correct propensity':np.isclose(dr(p,m),true),
 'DR identity correct outcome':np.isclose(dr(np.array([.2,.3]),mcorrect),true),
}
for k,v in checks.items(): print(('PASS' if v else 'FAIL')+' '+k)
assert all(checks.values())
