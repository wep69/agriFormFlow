"""Generate synthetic teaching fixtures only; no external data. NumPy PCG64."""
import csv
from pathlib import Path
import numpy as np
ROOT=Path(__file__).resolve().parents[1]/'inst/examples/agronomy'

def write(name,fields,rows):
    with (ROOT/name).open('w',encoding='utf-8',newline='') as f:
        w=csv.writer(f,lineterminator='\n');w.writerow(fields);w.writerows(rows)

def farms(n,seed,tag,name):
    rng=np.random.Generator(np.random.PCG64(seed)); c=rng.binomial(1,.48,n)
    region=rng.choice(['brejo','agreste','sertao'],n,p=[.34,.33,.33])
    area=np.round(rng.lognormal(2.1,.65,n),2)
    exp=np.round(rng.uniform(1,35,n),1)
    items=np.column_stack([rng.binomial(1,np.where(c,p1,p0)) for p0,p1 in [(0.20,.80),(.28,.84),(.23,.74),(.30,.83),(.22,.78)]])
    ext=np.where(items[:,0]==0,'none',np.where(rng.random(n)<.55,'public','private'))
    soil=np.array(['never','occasional','regular'])[(items[:,1]+rng.binomial(1,.55,n))]
    plan=np.where(items[:,2]==0,'fixed',np.where(rng.random(n)<.65,'soil_based','mixed'))
    p=1/(1+np.exp(-(-1.2+.65*(ext!='none')+.55*(soil=='regular')+.035*area+.018*exp)))
    adopt=rng.binomial(1,p)
    yn=lambda x:'yes' if x else 'no'
    rows=[(f'{tag}{i+1:04}',region[i],f'{area[i]:.2f}',f'{exp[i]:.1f}',ext[i],soil[i],plan[i],yn(adopt[i]),*[yn(v) for v in items[i]]) for i in range(n)]
    write(name,['farm_id','region','area_ha','experience_years','extension','soil_testing','fertilizer_plan','adoption','advice','soil_test','nutrient_plan','cover_crop','erosion_control'],rows)

def scale(n,seed,tag,name):
    rng=np.random.Generator(np.random.PCG64(seed)); z=rng.multivariate_normal([0,0],[[1,.35],[.35,1]],n)
    loads=np.array([.72,.78,.75,.68,.73,.80,.71,.69]); latent=z[:,[0]*4+[1]*4]*loads+rng.normal(size=(n,8))*np.sqrt(1-loads**2)
    y=np.digitize(latent,[-1.1,-.35,.35,1.1])+1
    y[:,3]=6-y[:,3]; y[:,7]=6-y[:,7]
    write(name,['respondent_id']+[f'q{i}' for i in range(1,9)],[(f'{tag}{i+1:04}',*row) for i,row in enumerate(y)])

if __name__=='__main__':
    farms(240,10401,'T','farm_development.csv');farms(160,10402,'V','farm_validation.csv')
    scale(320,10403,'E','scale_exploration.csv');scale(320,10404,'C','scale_confirmation.csv')
