"""Independent arithmetic reference; does not run R or reproduce topic fitting."""
import numpy as np
from scipy import sparse
# rows are documents, columns solo, agua, adubo, irrigacao, chuva
X=np.array([[2,1,0,0,0],[1,0,1,0,0],[0,1,0,1,0],[0,1,0,1,0],[1,0,1,0,0],[0,1,0,0,1]],dtype=float)
M=sparse.csr_matrix(X); D=X.shape[0]; doc=(X>0).sum(0); freq=X.sum(0)
T=X*np.log10(D/doc); B=(X>0).astype(float); C=B.T@B
G=np.array([[1,1,0,0,1,0],[0,0,1,1,0,1]])
A=G@X; P=A/A.sum(); r=P.sum(1); c=P.sum(0); S=(P-np.outer(r,c))/np.sqrt(np.outer(r,c)); E=np.linalg.svd(S,compute_uv=False)**2
U=T/np.linalg.norm(T,axis=1)[:,None]; dis=1-U@U.T
checks={
'count totals':freq.tolist()==[4,4,2,2,1],
'document frequency':doc.tolist()==[3,4,2,2,1],
'document proportion':np.isclose(doc[0]/D,.5),
'mean count TF-IDF':np.isclose(T[:,0].mean(),4*np.log10(2)/6),
'cooccurrence sparse equivalent':np.array_equal(C,(M.astype(bool).astype(int).T@M.astype(bool).astype(int)).toarray()),
'Jaccard solo/adubo':np.isclose(C[0,2]/(C[0,0]+C[2,2]-C[0,2]),2/3),
'group token conservation':A.sum()==X.sum() and np.array_equal(A.sum(0),freq),
'lexical CA inertia':np.isclose(E.sum(),((P-np.outer(r,c))**2/np.outer(r,c)).sum()),
'cosine distance geometry':np.allclose(dis,dis.T) and np.allclose(np.diag(dis),0) and np.isclose(dis[2,3],0),
}
for k,v in checks.items(): print(('PASS ' if v else 'FAIL ')+k)
assert all(checks.values())
