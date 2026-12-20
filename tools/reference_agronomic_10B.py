"""Independent Python calculations on fixed teaching fixtures; not R validation."""
from pathlib import Path
from collections import Counter
import csv
import numpy as np
import pandas as pd
from scipy.stats import fisher_exact, hypergeom
from scipy.optimize import minimize
from scipy.special import logsumexp
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import log_loss,roc_auc_score,brier_score_loss
ROOT=Path(__file__).resolve().parents[1]; A=ROOT/'inst/examples/agronomy/advanced'; base=A.parent
rows=[]; checks=[]
def put(case,metric,value):rows.append((case,metric,float(value)));return float(value)
def check(name,condition):
    checks.append(('PASS ' if condition else 'FAIL ')+name);assert condition,name
p=pd.read_csv(A/'probability.csv'); v=pd.read_csv(A/'voluntary.csv'); pop=pd.read_csv(A/'population_totals.csv')
check('finite-frame sample design and weights',len(p)==360 and p.groupby('region').psu.nunique().tolist()==[6,4,8] and np.allclose(p.groupby('region').weight.sum(),240) and p.farm_id.is_unique and v.farm_id.is_unique)
truth=put('survey','finite_population_mean',pop.adopters.sum()/pop.N.sum())
mean=put('survey','weighted_mean',np.average(p.adoption01,weights=p.weight)); ess=put('survey','kish_ess',p.weight.sum()**2/(p.weight**2).sum())
var=0
for g,x in p.groupby('region'):
    t=x.groupby('psu').adoption01.sum(); h=len(t);var+=12**2*(1-h/12)*t.var(ddof=1)/h
se=put('survey','design_se',np.sqrt(var)/pop.N.sum())
check('design mean equals equal-stratum average and design variance positive',np.isclose(mean,p.groupby('region').adoption01.mean().mean()) and se>0 and 0<ess<len(p))
w=v.region.map(pop.set_index('region').N/v.groupby('region').size()); ps=put('voluntary','poststratified',np.average(v.adoption01,weights=w));put('voluntary','unweighted',v.adoption01.mean());put('voluntary','kish_ess',w.sum()**2/(w**2).sum())
check('poststratification restores population cell totals',np.allclose(w.groupby(v.region).sum(),pop.set_index('region').N.sort_index()) and np.isclose(ps,v.groupby('region').adoption01.mean().mean()))
# fixed 2x2; conditional two-sided Fisher p-value enumerated independently
m=np.array([[8,2],[1,7]]); exact=fisher_exact(m).pvalue; observed=hypergeom.pmf(8,18,9,10)
# Support is 1..9 (include all).
probs=hypergeom.pmf(np.arange(1,10),18,9,10)
put('small','fisher_p',exact);check('Fisher exact enumeration',np.isclose(exact,probs[probs<=observed+1e-12].sum()))
txt=pd.read_csv(A/'open_responses.csv'); docs=[s.split() for s in txt.response.dropna()]; freq=Counter(w for s in docs for w in s); df=Counter(w for s in docs for w in set(s)); retained=[w for w in freq if freq[w]>=2 and df[w]>=2]; put('text','retained_documents',len(docs));put('text','agua_frequency',freq['agua']);put('text','agua_docfreq',df['agua']);put('text','agua_mean_tfidf',freq['agua']*np.log10(len(docs)/df['agua'])/len(docs))
check('text counts and retained vocabulary',len(docs)==88 and all(any(w in retained for w in doc) for doc in docs) and len(retained)>=10 and df['agua']==freq['agua'])
pa=pd.read_csv(A/'panel.csv'); wide=pa.pivot(index='id',columns='wave',values='adoption'); counts=np.zeros((2,2),int)
for j in range(1,4):
    t=pd.crosstab(wide[j],wide[j+1]).reindex(index=['no','yes'],columns=['no','yes'],fill_value=0).to_numpy(); counts+=t;put('panel',f'pairs_{j}_{j+1}',t.sum())
put('panel','pooled_pairs',counts.sum());put('panel','wave4_retention',(pa.wave==4).sum()/100)
for i in range(2):
    for j in range(2):put('panel',f'count_{i}_{j}',counts[i,j])
check('no gap bridging, positive pooled margins',counts.sum()==sum((wide[j].notna()&wide[j+1].notna()).sum() for j in range(1,4)) and (counts.sum(axis=1)>0).all() and not pa.duplicated(['id','wave']).any())
P=counts/counts.sum(axis=1)[:,None]; initial=np.array([(wide[1]=='no').mean(),(wide[1]=='yes').mean()]); pr=initial@np.linalg.matrix_power(P,3);put('panel','step3_yes',pr[1]);check('Markov scenario probability conserved',np.isclose(pr.sum(),1) and (pr>=0).all())
d=pd.read_csv(A/'choice.csv')
# scale cost for numerical stability without mutating input
X=d[['cost_brl','benefit']].to_numpy(dtype=float).reshape(-1,3,2);X[:,:,0]/=100;y=d.chosen.to_numpy().reshape(-1,3)
check('choice tasks one selection, design identified',np.all(y.sum(axis=1)==1) and np.linalg.matrix_rank((X-X.mean(axis=1,keepdims=True)).reshape(-1,2))==2 and d.groupby('id').task.nunique().eq(4).all())
def objective(b):
    u=X@b; logp=u-logsumexp(u,axis=1,keepdims=True);return -(y*logp).sum(),np.einsum('ij,ijk->k',np.exp(logp)-y,X)
fit=minimize(objective,[0.,0.],jac=True,method='BFGS',options={'gtol':1e-8});b=fit.x;check('conditional choice likelihood stationary',np.linalg.norm(objective(b)[1])<1e-5 and b[0]<0)
put('choice','cost_coefficient',b[0]/100);put('choice','benefit_coefficient',b[1]);put('choice','wtp_brl',-b[1]/(b[0]/100));put('choice','log_likelihood',-objective(b)[0]); u=np.array([[1,1],[2,2],[3,4]])@b;pchoice=np.exp(u-logsumexp(u));put('choice','scenario_c',pchoice[2]);check('choice scenario probabilities normalized',np.isclose(pchoice.sum(),1) and np.all(pchoice>0))
tr=pd.read_csv(base/'farm_development.csv');te=pd.read_csv(base/'farm_validation.csv'); hit=np.flatnonzero(tr.extension.eq('none'))[::3];put('missing','area_missing',len(hit));check('imputation mask restricted and holdout independent',len(hit)>0 and tr.iloc[hit].extension.eq('none').all() and not set(tr.farm_id)&set(te.farm_id))
# independent one-hot reference for the fixed, unpenalized logistic model
cols=['extension','soil_testing','area_ha','experience_years']; a=pd.get_dummies(tr[cols],columns=cols[:2],drop_first=True,dtype=float); bte=pd.get_dummies(te[cols],columns=cols[:2],drop_first=True,dtype=float)[a.columns];model=LogisticRegression(penalty=None,solver='lbfgs',max_iter=10000,tol=1e-11).fit(a,tr.adoption.eq('yes'));pred=model.predict_proba(bte)[:,1];yte=te.adoption.eq('yes');put('ml','external_auc',roc_auc_score(yte,pred));put('ml','external_logloss',log_loss(yte,pred));put('ml','external_brier',brier_score_loss(yte,pred));check('external probabilities and metric domains',len(pred)==160 and np.all((pred>0)&(pred<1)) and 0<roc_auc_score(yte,pred)<1)
with (ROOT/'validation/REFERENCE_AGRONOMY_10B.csv').open('w',newline='') as f:
    w=csv.writer(f);w.writerow(['case','metric','value']);w.writerows(rows)
(ROOT/'validation/MATH_CHECKS_10B.txt').write_text('\n'.join(checks)+'\n');print('\n'.join(checks));print(len(rows),'reference values')
