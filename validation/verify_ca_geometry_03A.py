"""Independent NumPy reference checks, not execution of the R implementation.
Run with Python 3 and NumPy. Fixed deterministic inputs; no dependencies in R package.
"""
import numpy as np


def ca_reference(tab):
    n = tab.sum()
    p = tab / n
    r, c = p.sum(1), p.sum(0)
    s = (p - np.outer(r, c)) / np.sqrt(np.outer(r, c))
    u, d, vt = np.linalg.svd(s, full_matrices=False)
    k = min(s.shape) - 1
    d, u, vt = d[:k], u[:, :k], vt[:k, :]
    a, b = u / np.sqrt(r[:, None]), vt.T / np.sqrt(c[:, None])
    return p, r, c, s, d, a, b


def eq(a, b):
    np.testing.assert_allclose(a, b, rtol=1e-10, atol=1e-12)


t = np.array([[24., 3, 7], [4, 19, 5], [6, 8, 25]])
p, r, c, s, d, a, b = ca_reference(t)
f, g = a*d, b*d
E = t.sum()*np.outer(r,c)
eq(np.sum(d*d), np.sum((t-E)**2/E)/t.sum())
print('PASS ordinary CA chi-square / n identity')
eq((f*f*r[:,None]/(d*d)).sum(0), np.ones(2))
eq((g*g*c[:,None]/(d*d)).sum(0), np.ones(2))
eq((np.sqrt(r[:,None])*f) @ (np.sqrt(c[:,None])*b).T, s)
print('PASS reconstruction and row/column contributions')
p2, r2, c2, s2, d2, a2, b2 = ca_reference(t/1000)
eq(r2,r); eq(c2,c); eq(d2,d)
eq((t/1000)/(t/1000).sum(1)[:,None],t/t.sum(1)[:,None])
print('PASS scale invariance and fractional profiles')
eq((f*f / ((s*s).sum(1)/r)[:,None]).sum(1), np.ones(3))
print('PASS full-distance cos2')
q = np.array([10.,6,9]); q /= q.sum()
projection = (q-c) @ b
eq(projection,q @ b)
eq(np.sum(projection**2),np.sum((q-c)**2/c))
print('PASS supplementary projection and distance')
sub=s[:2,:2]
eq(np.sum(np.linalg.svd(sub,compute_uv=False)**2),np.sum(sub**2))
assert not np.isclose(np.sum(sub**2),np.sum(s**2))
print('PASS subset inertia is distinct from reference inertia')
_,_,_,s0,d0,_,_=ca_reference(np.outer([2.,4,8],[3.,5,7]))
assert np.max(d0) <= max(s0.shape)*np.finfo(float).eps
print('PASS independent table has numerical rank zero')
# Analytic 2 x 2 result: squared phi coefficient.
z = np.array([[30.,10],[12,28]])
_,_,_,_,dz,_,_=ca_reference(z)
phi2=np.linalg.det(z)**2/(np.prod(z.sum(0))*np.prod(z.sum(1)))
eq(dz[0]**2,phi2)
print('PASS analytic 2 x 2 eigenvalue')
