import numpy as np
A=np.array([[52,11,7,4],[12,46,9,8],[8,13,48,12],[4,7,13,39]],float)
P=A/A.sum();r=P.sum(1);c=P.sum(0);E=np.outer(r,c);S=(P-E)/np.sqrt(E)
U,s,Vt=np.linalg.svd(S,full_matrices=False);U=U[:,:3];V=Vt.T[:,:3];s=s[:3]
R=U/np.sqrt(r[:,None]);C=V/np.sqrt(c[:,None]);F=R*s;G=C*s
checks={
'row contribution coordinate square':np.allclose((R*np.sqrt(r[:,None]))**2,r[:,None]*F**2/s**2),
'column contribution coordinate square':np.allclose((C*np.sqrt(c[:,None]))**2,c[:,None]*G**2/s**2),
'asymmetric reconstruction':np.allclose(F@C.T,(P-E)/E),
'reverse asymmetric reconstruction':np.allclose(R@G.T,(P-E)/E),
'cell shares sum to one':np.isclose((S**2/np.sum(S**2)).sum(),1),
'cumulative inertia':np.isclose(np.cumsum(s**2/np.sum(s**2))[-1],1),
'nonconsecutive axes preserve contribution coordinates':np.allclose((C[:,[0,2]]*np.sqrt(c[:,None]))**2,c[:,None]*G[:,[0,2]]**2/s[[0,2]]**2),
}
# An ellipse generated with a covariance eigenbasis has the stated Mahalanobis radius.
cv=np.array([[.2,.07],[.07,.1]]);v,Q=np.linalg.eigh(cv);t=np.linspace(0,2*np.pi,101);L=Q@np.diag(np.sqrt(v*5.991464547));xy=L@np.array([np.cos(t),np.sin(t)])
checks['ellipse radius']=np.allclose(np.einsum('ij,ji->i',xy.T@np.linalg.inv(cv),xy),5.991464547)
for k,v in checks.items():print('PASS' if v else 'FAIL',k)
assert all(checks.values())
