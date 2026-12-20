"""Independent NumPy checks of reference formulas; no R code executed."""
import numpy as np
rng=np.random.default_rng(20261216)
t=np.array([[45,7,8,5],[8,40,6,9],[6,5,48,7],[9,8,7,43]])
p=t/t.sum(); r=p.sum(1); c=p.sum(0)
s=(p-np.outer(r,c))/np.sqrt(np.outer(r,c)); u,d,vh=np.linalg.svd(s,full_matrices=False)
a=u[:,:3]/np.sqrt(r[:,None]); b=vh.T[:,:3]/np.sqrt(c[:,None]); f=a*d[:3]; g=b*d[:3]
A=np.vstack([np.sqrt(r[:,None])*f,np.sqrt(c[:,None])*g]); Q=np.linalg.qr(rng.normal(size=(3,3)))[0]; D=A@Q
U,_,V=np.linalg.svd(D.T@A); H=U@V
checks={
 'reference row profile projection':np.allclose((p/r[:,None]-c)@b,f),
 'reference column profile projection':np.allclose((p.T/c[:,None]-r)@a,g),
 'joint Procrustes recovery':np.allclose(D@H,A),
 'orthogonal rotation':np.allclose(H.T@H,np.eye(3)),
 'rotation preserves point squared norms':np.allclose(np.sum((D@H)**2,1),np.sum(D**2,1)),
 'whole multinomial total':rng.multinomial(t.sum(),p.ravel()).sum()==t.sum(),
 'row-fixed multinomial':all(rng.multinomial(row.sum(),row/row.sum()).sum()==row.sum() for row in t),
 'column-fixed multinomial':all(rng.multinomial(col.sum(),col/col.sum()).sum()==col.sum() for col in t.T),
 'inertia identity':np.allclose(np.sum(d*d),np.sum((t-t.sum()*np.outer(r,c))**2/(t.sum()*np.outer(r,c)))/t.sum()),
}
for name,ok in checks.items(): print(f'{"PASS" if ok else "FAIL"}: {name}')
assert all(checks.values())
print(f'{len(checks)}/{len(checks)} independent formula checks; R runtime not tested.')
