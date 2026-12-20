"""Independent formula checks, not execution or translation of the R adapter."""
import numpy as np

T = np.array([[24,3,7,2],[4,19,5,3],[6,8,25,4],[10,6,9,20]], dtype=float)

def geometry(tab):
    P = tab / tab.sum()
    r, c = P.sum(1), P.sum(0)
    E = np.outer(r,c)
    S = (P-E)/np.sqrt(E)
    return r,c,E,S

r,c,E,S = geometry(T)
U,s,Vt = np.linalg.svd(S,full_matrices=False)
U,s,Vt = U[:,:3],s[:3],Vt[:3,:]
lam = s**2
F = U*s / np.sqrt(r[:,None]); G = Vt.T*s/np.sqrt(c[:,None])
I = (S*S).sum(); row_I=(S*S).sum(1); col_I=(S*S).sum(0)
np.testing.assert_allclose([row_I.sum(),col_I.sum(),lam.sum()],I,rtol=1e-12)
np.testing.assert_allclose(r*(F*F).sum(1),row_I,atol=1e-14)
print('PASS full point inertia and cloud normalization')
ctr = r[:,None]*F**2/lam; cctr=c[:,None]*G**2/lam
np.testing.assert_allclose(ctr.sum(0),1,rtol=1e-12); np.testing.assert_allclose(cctr.sum(0),1,rtol=1e-12)
print('PASS contributions by axis')
axes=[2,0]; chosen=lam[axes]
np.testing.assert_allclose(ctr[:,axes]@chosen/chosen.sum(),r*(F[:,axes]**2).sum(1)/chosen.sum())
print('PASS selected-axis contribution weighted by eigenvalue')
cos2=F**2/(row_I/r)[:,None]
np.testing.assert_allclose(cos2.sum(1),1,rtol=1e-12); assert np.all(cos2[:,axes].sum(1)<=1+1e-12)
print('PASS full and selected cos2')
chi=(T-E*T.sum())**2/(E*T.sum())
np.testing.assert_allclose(chi,S*S*T.sum()); np.testing.assert_allclose(chi.sum()/T.sum(),I)
print('PASS Pearson cell components')
_,_,_,Sfrac=geometry(T/1000)
np.testing.assert_allclose(Sfrac*Sfrac/I,S*S/I)
print('PASS fractional frequency invariance')
B=S[:2,:2]; UB,sB,VB=np.linalg.svd(B,full_matrices=False); subI=(B*B).sum()
np.testing.assert_allclose((B*B/subI).sum(),1)
np.testing.assert_allclose((UB*sB)**2@np.ones(2),(B*B).sum(1))
assert subI < I
print('PASS subset reference and selected denominators')
rs,cs,Es,Ss=geometry(T[:3,:3]); Us,ss,Vts=np.linalg.svd(Ss,full_matrices=False)
prof=T[3,:3]/T[3,:3].sum(); fp=(prof-cs)@(Vts[:2].T/np.sqrt(cs[:,None])); dist=((prof-cs)**2/cs).sum()
np.testing.assert_allclose((fp*fp).sum()/dist,1,rtol=1e-12)
print('PASS supplementary representation against active geometry')
