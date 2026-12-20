"""Independent reference, not execution of agriFormFlow. Fixed seed, synthetic data."""
from pathlib import Path
import csv, platform
import numpy as np
import scipy
from scipy.stats import chi2_contingency, fisher_exact, beta, random_table
from itertools import product
root=Path(__file__).resolve().parent
rng=np.random.default_rng(20261217)
B=400; inner=199
P1=np.array([[30,3,2],[4,15,5],[2,8,31]],float);P1/=P1.sum()
P0=np.outer([.2,.3,.5],[.3,.3,.4]);Pr=P1.copy();Pr[2]*=.03;Pr/=Pr.sum()
def ca(t):
 p=t/t.sum();r=p.sum(1);c=p.sum(0)
 if min(r.min(),c.min())<=0: return None
 s=(p-np.outer(r,c))/np.sqrt(np.outer(r,c));u,d,v=np.linalg.svd(s,full_matrices=False)
 return d[:2]**2,u[:,0]**2

def rate(x):
 x=np.asarray(x,dtype=bool);n=len(x)
 if not n:return [0,np.nan,np.nan,np.nan,np.nan]
 k=x.sum();p=k/n
 return [n,p,np.sqrt(p*(1-p)/n),beta.ppf(.025,k,n-k+1) if k else 0,beta.ppf(.975,k+1,n-k) if k<n else 1]
rows=[]
for name,P in [('ca_association',P1),('ca_rare',Pr)]:
 truth=ca(P)[0][0] if name=='ca_association' else ca(P)[1][2]
 for n in [40,120,400]:
  est=[];covered=[];width=[];valid_inner=[]
  for _ in range(B):
   t=rng.multinomial(n,P.ravel()).reshape(3,3);f=ca(t)
   if f is None:continue
   get=lambda z:z[0][0] if name=='ca_association' else z[1][2]
   est.append(get(f)); boot=rng.multinomial(n,t.ravel()/n,size=inner).reshape(-1,3,3)
   values=[get(q) for u in boot if (q:=ca(u)) is not None];valid_inner.append(len(values))
   if len(values)>=np.ceil(.8*inner):
    lo,hi=np.quantile(values,[.025,.975]);covered.append(lo<=truth<=hi);width.append(hi-lo)
  a=np.array(est);cnt,cov,mcse,lo,hi=rate(covered)
  rows.append(dict(scenario=name,n=n,B=B,inner=inner,truth=truth,n_success=len(a),bias=(a-truth).mean(),rmse=np.sqrt(np.mean((a-truth)**2)),n_interval=cnt,coverage=cov,coverage_mcse=mcse,coverage_lower=lo,coverage_upper=hi,mean_width=np.mean(width) if width else np.nan,mean_inner_valid=np.mean(valid_inner),n_test=0,rejection_rate=np.nan,rejection_mcse=np.nan,rejection_lower=np.nan,rejection_upper=np.nan))
for name,P in [('ca_null',P0),('ca_power',P1)]:
 for n in [40,120,400]:
  reject=[];reject_asym=[];truth=ca(P)[0].sum();est=[]
  for _ in range(B):
   t=rng.multinomial(n,P.ravel()).reshape(3,3);f=ca(t)
   if f is None:continue
   chi=chi2_contingency(t,correction=False);v=chi.statistic;est.append(v/n)
   sims=random_table.rvs(t.sum(1),t.sum(0),size=inner,random_state=rng);expected=chi.expected_freq
   vv=((sims-expected)**2/expected).sum((1,2));reject.append((1+np.sum(vv>=v-1e-12))/(inner+1)<=.05);reject_asym.append(chi.pvalue<=.05)
  a=np.array(est)
  for meth,re in [('conditional',reject),('asymptotic',reject_asym)]:
   cnt,p,se,lo,hi=rate(re)
   rows.append(dict(scenario=name+'_'+meth,n=n,B=B,inner=inner if meth=='conditional' else 0,truth=truth,n_success=len(a),bias=(a-truth).mean(),rmse=np.sqrt(np.mean((a-truth)**2)),n_interval=0,coverage=np.nan,coverage_mcse=np.nan,coverage_lower=np.nan,coverage_upper=np.nan,mean_width=np.nan,mean_inner_valid=np.nan,n_test=cnt,rejection_rate=p,rejection_mcse=se,rejection_lower=lo,rejection_upper=hi))
with (root/'REFERENCE_SIMULATION_09P.csv').open('w',newline='') as f:
 w=csv.DictWriter(f,fieldnames=rows[0].keys());w.writeheader();w.writerows(rows)
# Exact population MCA spectrum, calculated two independent ways.
checks={}
for name,probs in [('ordinary',np.array([[.15,.20,.30,.25],[.85,.70,.75,.65]])),('rare',np.array([[.15,.20,.30,.005],[.85,.70,.75,.035]])),('null',np.full((2,4),.5))]:
 g=np.array(list(product([0,1],repeat=4)));p=np.mean([np.prod(np.where(g==1,q,1-q),axis=1) for q in probs],axis=0);Z=np.stack([1-g,g],axis=2).reshape(-1,8)
 A=Z*p[:,None]/4;r=A.sum(1);c=A.sum(0);S=(A-np.outer(r,c))/np.sqrt(np.outer(r,c));ev=np.linalg.svd(S,compute_uv=False)**2
 Burt=Z.T@(Z*p[:,None])/16;T=(Burt-np.outer(c,c))/np.sqrt(np.outer(c,c));b=np.linalg.svd(T,compute_uv=False)
 checks[name+'_spectrum']=np.allclose(ev,b,atol=1e-12)
 checks[name+'_inertia']=np.isclose(ev.sum(),1)
 if name=='null':checks['null_eigenvalues']=np.allclose(ev[:4],.25)
checks['CA_fractional_invariance']=np.allclose(ca(P1)[0],ca(P1*1e-6)[0])
checks['fisher_reference']=np.isclose(fisher_exact([[1,9],[11,3]]).pvalue,.0027594561852200836)
checks['finite_rates']=all(0<=r['coverage']<=1 for r in rows if r['n_interval']) and all(0<=r['rejection_rate']<=1 for r in rows if r['n_test'])
checks['conditional_denominators']=all(r['n_interval']<=r['n_success']<=B and r['n_test']<=r['n_success'] for r in rows)
with (root/'MATH_CHECKS_09P.txt').open('w') as f:
 f.write(f'Independent Python {platform.python_version()}, NumPy {np.__version__}, SciPy {scipy.__version__}; seed 20261217; B={B}, inner={inner}. Not R package execution.\n')
 for k,v in checks.items():f.write(f'{"PASS" if v else "FAIL"} {k}\n')
print(checks);assert all(checks.values())
print('rows:',len(rows))
for r in rows:
 if r['n']==120:print(r['scenario'],r['n_success'],r['n_interval'],round(r['coverage'],4),round(r['rejection_rate'],4))
