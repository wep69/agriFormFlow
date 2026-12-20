"""Independent algebraic checks, not an R execution or engine benchmark."""
import numpy as np
from itertools import combinations
R=np.array([[1,.5,.2],[.5,1,.3],[.2,.3,1.]])
K=np.linalg.inv(R); W=-K/np.sqrt(np.outer(K.diagonal(),K.diagonal())); np.fill_diagonal(W,0)
assert np.allclose(W,W.T); print('PASS symmetric partial correlations')
assert np.allclose(np.diag(W),0); print('PASS zero diagonal')
assert np.isclose(W[0,1],(.5-.2*.3)/np.sqrt((1-.2**2)*(1-.3**2))); print('PASS analytic partial correlation')
assert np.all(np.abs(W)<=1); print('PASS correlation bounds')
assert np.isclose(np.abs(W).sum(),2*sum(abs(W[i,j]) for i,j in combinations(range(3),2))); print('PASS strength identity')
assert np.all(np.abs(W.sum(1))<=np.abs(W).sum(1)); print('PASS signed influence bound')
a=np.array([1,1,2,2]);b=np.array([5,5,9,9]);c=np.array([5,9,5,9]);m=lambda x:x[:,None]==x[None,:]
assert np.array_equal(m(a),m(b)); print('PASS label-invariant co-membership')
assert not np.array_equal(m(a),m(c)); print('PASS changed partition detection')
ref={0,1}; draw={0,2}; assert len(ref&draw)/len(ref|draw)==1/3; print('PASS neighborhood Jaccard')
