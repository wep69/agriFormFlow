"""Independent reference calculations; no R execution or model validation."""
import numpy as np
from scipy.special import expit
from sklearn.metrics import roc_auc_score, average_precision_score, log_loss, brier_score_loss
from pathlib import Path
from scipy.stats import rankdata
Y=np.array([0,1,1,0,1,0]);P=np.array([.2,.7,.7,.7,.9,.1]);n1=Y.sum();n0=len(Y)-n1
auc=(rankdata(P)[Y==1].sum()-n1*(n1+1)/2)/(n1*n0)
o=np.argsort(-P,kind='stable');end=np.r_[np.flatnonzero(np.diff(P[o])!=0),len(Y)-1];tp=np.cumsum(Y[o])[end];fp=np.cumsum(1-Y[o])[end];rec=tp/n1;prec=tp/(tp+fp);ap=np.sum(np.diff(np.r_[0,rec])*prec)
loss=-np.mean(Y*np.log(P)+(1-Y)*np.log1p(-P));brier=np.mean((Y-P)**2)
W=len(Y)/(2*np.bincount(Y)[Y]);X=np.array([[.2,-.1,.4],[.1,.3,-.2]]);bias=np.array([.05,.05]);agg=np.column_stack([X[:,0],X[:,1:].sum(1)])
checks={'ROC AUC with ties':np.isclose(auc,roc_auc_score(Y,P)),'average precision with ties':np.isclose(ap,average_precision_score(Y,P)),'log loss':np.isclose(loss,log_loss(Y,P)),'Brier score':np.isclose(brier,brier_score_loss(Y,P)),'constant predictions AUC':np.isclose(roc_auc_score(Y,np.full(len(Y),.5)),.5),'constant predictions AP':np.isclose(average_precision_score(Y,np.full(len(Y),.5)),Y.mean()),'balanced weight totals':np.isclose(W[Y==0].sum(),W[Y==1].sum()),'SHAP aggregation preserves margin':np.allclose(agg.sum(1)+bias,X.sum(1)+bias),'event reversal probability':np.allclose(expit(-X.sum(1)),1-expit(X.sum(1))), 'calibration counts':sum(np.histogram(P,bins=np.linspace(0,1,11))[0])==len(Y)}
lines=[f'{"PASS" if v else "FAIL"} {k}' for k,v in checks.items()];print('\n'.join(lines));Path(__file__).with_name('MATH_CHECKS_09O.txt').write_text('\n'.join(lines)+'\n');assert all(checks.values())
