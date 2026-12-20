"""Independent calculations on fixed synthetic fixtures; not execution of R."""
from pathlib import Path
import csv
import numpy as np
from scipy.stats import chi2_contingency
import statsmodels.api as sm
ROOT=Path(__file__).resolve().parents[1]
DATA=ROOT/'inst/examples/agronomy'
OUT=ROOT/'validation'
def read(n):
    with (DATA/(n+'.csv')).open(newline='',encoding='utf-8') as f:return list(csv.DictReader(f))
train,test,efa,cfa=map(read,('farm_development','farm_validation','scale_exploration','scale_confirmation'))
rows=[]
def add(case,metric,value):rows.append((case,metric,format(float(value),'.15g')))
for n,d in zip(('development','validation','exploration','confirmation'),(train,test,efa,cfa)):add(n,'n',len(d))
a=['never','occasional','regular'];b=['fixed','soil_based','mixed']
tab=np.array([[sum(r['soil_testing']==x and r['fertilizer_plan']==y for r in train) for y in b]for x in a])
chi,p,df,ex=chi2_contingency(tab,correction=False);P=tab/tab.sum();r=P.sum(1);c=P.sum(0);S=(P-np.outer(r,c))/np.sqrt(np.outer(r,c));e=np.linalg.svd(S,compute_uv=False)**2
add('soil','chi_square',chi);add('soil','p_value',p);add('soil','df',df);add('soil','min_expected',ex.min());add('soil','CA_eigen1',e[0]);add('soil','CA_eigen2',e[1]);add('soil','CA_inertia',sum(e))
n=tab.sum();v2=max(0,chi/n-(tab.shape[0]-1)*(tab.shape[1]-1)/(n-1));r_adj=tab.shape[0]-(tab.shape[0]-1)**2/(n-1);c_adj=tab.shape[1]-(tab.shape[1]-1)**2/(n-1)
add('soil','cramers_v_bias_corrected',np.sqrt(v2/min(r_adj-1,c_adj-1)))
items=['advice','soil_test','nutrient_plan','cover_crop','erosion_control']
Z=np.column_stack([[int(row[j]==k) for row in train]for j in items for k in ('no','yes')]);P=Z/Z.sum();r=P.sum(1);c=P.sum(0);S=(P-np.outer(r,c))/np.sqrt(np.outer(r,c));eig=np.linalg.svd(S,compute_uv=False)**2
for i in range(3):add('MCA','indicator_eigen'+str(i+1),eig[i])
add('MCA','indicator_inertia',sum(eig))
def model_matrix(data):
    return np.array([[1,r['extension']=='public',r['extension']=='private',r['soil_testing']=='occasional',r['soil_testing']=='regular',float(r['area_ha']),float(r['experience_years'])]for r in data],float)
X=model_matrix(train); y=np.array([r['adoption']=='yes'for r in train],int);Xt=model_matrix(test);yt=np.array([r['adoption']=='yes'for r in test],int)
fit=sm.GLM(y,X,family=sm.families.Binomial()).fit();pred=fit.predict(Xt)
for k,v in zip(('intercept','extensionpublic','extensionprivate','soil_testingoccasional','soil_testingregular','area_ha','experience_years'),fit.params):add('adoption','coef_'+k,v)
add('adoption','external_Brier_multicategory',2*np.mean((pred-yt)**2));add('adoption','external_log_loss',-np.mean(yt*np.log(pred)+(1-yt)*np.log(1-pred)))
add('adoption','external_accuracy',np.mean((pred>.5)==yt));add('adoption','development_prevalence',y.mean());add('adoption','validation_prevalence',yt.mean())
x0=Xt.copy();x1=Xt.copy();x0[:,1:3]=0;x1[:,1]=1;x1[:,2]=0;add('adoption','scenario_public_minus_none',np.mean(fit.predict(x1)-fit.predict(x0)))
for title,d in [('EFA',efa),('CFA',cfa)]:
    z=np.array([[int(r['q'+str(i)])for i in range(1,9)]for r in d]);z[:,[3,7]]=6-z[:,[3,7]]
    for j,block in enumerate((z[:,:4],z[:,4:])):
        C=np.cov(block,rowvar=False);alpha=4/3*(1-np.trace(C)/C.sum());add(title,['alpha_raw_Access','alpha_raw_Usefulness'][j],alpha)
    add(title,'min_Pearson_eigenvalue',np.linalg.eigvalsh(np.corrcoef(z,rowvar=False)).min())
    assert all(set(z[:,i])==set(range(1,6))for i in range(8))
checks={
 'fixture dimensions':list(map(len,(train,test,efa,cfa)))==[240,160,320,320],
 'farm IDs unique and disjoint':len(set(r['farm_id']for r in train+test))==400,
 'scale IDs unique and disjoint':len(set(r['respondent_id']for r in efa+cfa))==640,
 'CA positive margins and rank two':np.all(tab.sum(0)>0) and np.all(tab.sum(1)>0) and e[1]>1e-8,
 'CA inertia equals chi-square/N':np.isclose(sum(e),chi/n,atol=1e-12),
 'MCA total inertia equals J/Q-1':np.isclose(sum(eig),1,atol=1e-12),
 'logistic full rank and convergence':np.linalg.matrix_rank(X)==X.shape[1] and fit.converged,
 'assessment probability range':np.all((pred>0)&(pred<1)),
 'both classes in both farm samples':len(set(y))==len(set(yt))==2,
 'all category counts positive in scale samples':all({r['q'+str(j)]for r in d}==set('12345')for d in (efa,cfa)for j in range(1,9)),
}
assert all(checks.values()),checks
with (OUT/'REFERENCE_AGRONOMY_10A.csv').open('w',newline='')as f:w=csv.writer(f);w.writerow(['case','metric','value']);w.writerows(rows)
with (OUT/'MATH_CHECKS_10A.txt').open('w')as f:
    for k,v in checks.items():f.write(('PASS 'if v else'FAIL ')+k+'\n')
    f.write('Python independent reference; numpy '+np.__version__+'; statsmodels '+sm.__version__+'\n')
for k,v in checks.items():print(('PASS 'if v else'FAIL ')+k)
print('reference rows:',len(rows));print('soil table:',tab.tolist())
