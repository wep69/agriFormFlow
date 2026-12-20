"""Independent CA reference figure from synthetic CSV, not an R plot."""
from pathlib import Path
import csv
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
ROOT=Path(__file__).resolve().parents[1]
with (ROOT/'inst/examples/agronomy/farm_development.csv').open() as f:d=list(csv.DictReader(f))
a=['never','occasional','regular'];b=['fixed','soil_based','mixed']
T=np.array([[sum(r['soil_testing']==x and r['fertilizer_plan']==y for r in d)for y in b]for x in a]);P=T/T.sum();r=P.sum(1);c=P.sum(0)
U,s,Vt=np.linalg.svd((P-np.outer(r,c))/np.sqrt(np.outer(r,c)),full_matrices=False)
F=U[:,:2]*s[:2]/np.sqrt(r[:,None]);G=Vt.T[:,:2]*s[:2]/np.sqrt(c[:,None])
# Orient each axis to keep the largest absolute row coordinate positive.
for i in range(2):
    if F[np.argmax(abs(F[:,i])),i]<0:F[:,i]*=-1;G[:,i]*=-1
pct=100*s[:2]**2/s.dot(s)
fig,ax=plt.subplots(figsize=(7.8,5.6),layout='constrained')
ax.axhline(0,color='0.72',lw=.8);ax.axvline(0,color='0.72',lw=.8)
ax.scatter(*F.T,color='#0072B2',marker='o',s=65,label='Frequência de análise do solo',zorder=3)
ax.scatter(*G.T,color='#D55E00',marker='^',s=76,label='Planejamento da adubação',zorder=3)
for z,labs,offs in [(F,['Nunca','Ocasional','Regular'],[(7,8),(7,8),(7,8)]),(G,['Fixo','Baseado no solo','Misto'],[(7,-13),(7,-13),(7,-13)])]:
    for xy,t,o in zip(z,labs,offs):ax.annotate(t,xy,xytext=o,textcoords='offset points',fontsize=10)
allp=np.vstack([F,G]);lo=allp.min(0);hi=allp.max(0);pad=.17
ax.set_xlim(lo[0]-pad,hi[0]+pad);ax.set_ylim(lo[1]-pad,hi[1]+pad);ax.set_aspect('equal',adjustable='box')
ax.set_xlabel(f'Dimensão 1 ({pct[0]:.1f}%)'.replace('.',','));ax.set_ylabel(f'Dimensão 2 ({pct[1]:.1f}%)'.replace('.',','))
ax.legend(loc='upper center',bbox_to_anchor=(.5,-.14),frameon=False,ncol=1,fontsize=9)
ax.set_title('Manejo do solo: análise de correspondência\nReferência independente em Python · N = 240\nDados sintéticos; coordenadas principais, sem intervalos.',loc='left',fontsize=11,pad=12)
for ext in ['svg','png']:fig.savefig(ROOT/'validation'/f'REFERENCE_CA_10A.{ext}',dpi=600,bbox_inches='tight',facecolor='white')
plt.close(fig)
