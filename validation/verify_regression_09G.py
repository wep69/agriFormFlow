"""Independent algebraic checks; not execution or validation of R adapters."""
import numpy as np
from scipy.special import expit, softmax
x=np.array([-2.,-1.,0.,1.,2.]); p=expit(-.5+.8*x); P=np.c_[1-p,p]
y=np.array([0,1,0,1,1]); O=np.eye(2)[y]; actual=P[np.arange(len(y)),y]
Q=softmax(np.c_[np.zeros(len(x)),x,-.5*x],axis=1)
cum=expit(np.array([-1.,.7])[None,:]-.4*x[:,None]); ordp=np.diff(np.c_[np.zeros(len(x)),cum,np.ones(len(x))],axis=1)
w=np.arange(1,6);w=w/w.sum();alt=expit(-.5+.8*(x+1));A=np.c_[1-alt,alt]
checks={
'binary probabilities normalized':np.allclose(P.sum(1),1),
'multinomial softmax normalized':np.allclose(Q.sum(1),1),
'ordinal cumulative differences nonnegative and normalized':(ordp>=0).all() and np.allclose(ordp.sum(1),1),
'Brier convention twice standard binary Brier':np.isclose(((P-O)**2).sum(1).mean(),2*np.mean((1-actual)**2)),
'log loss nonnegative':-np.log(actual).mean()>=0,
'weighted scenario contrasts sum zero':np.isclose((w@(A-P)).sum(),0),
'identical scenario contrast zero':np.allclose(w@(P-P),0),
'calibration counts conserve denominator':sum(np.histogram(P[:,j],bins=np.linspace(0,1,11))[0].sum() for j in range(2))==2*len(x),
}
for k,v in checks.items():print(('PASS' if v else 'FAIL')+' '+k)
assert all(checks.values())
