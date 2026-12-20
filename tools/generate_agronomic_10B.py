"""Synthetic advanced case fixtures. No real respondents. PCG64 seed 10501."""
from pathlib import Path
import numpy as np
import csv
ROOT=Path(__file__).resolve().parents[1]/'inst/examples/agronomy/advanced'
def generate(root=ROOT):
    root.mkdir(parents=True,exist_ok=True)
    r=np.random.Generator(np.random.PCG64(10501))
    def write(name,columns,rows):
        with (root/(name+'.csv')).open('w',encoding='utf-8',newline='') as f:
            w=csv.writer(f,lineterminator='\n');w.writerow(columns);w.writerows(rows)
    # Finite population: 3 strata, 12 PSUs each, 20 households per PSU.
    # Select 4, 6, 8 PSUs without replacement, census within selected PSU.
    pop=[];sample=[];vol=[]
    for region,h in zip(['brejo','agreste','sertao'],[4,6,8]):
        chosen=set(r.choice(12,h,replace=False));
        for j in range(12):
            u=r.normal(0,.45)
            for i in range(20):
                ext=int(r.random()<{'brejo':.72,'agreste':.48,'sertao':.27}[region]); area=round(float(r.lognormal(2,.6)),2)
                p=1/(1+np.exp(-(-1+.9*ext+.025*area+u))); y=int(r.random()<p)
                row=(f'{region}_{j:02}_{i:02}',region,f'{region}_{j:02}',ext,area,y)
                pop.append(row)
                if j in chosen:sample.append((*row,12/h))
                # selection depends on observed stratum and extension, not directly outcome
                if r.random()<{'brejo':.48,'agreste':.23,'sertao':.13}[region]+.19*ext:vol.append(row)
    cols=['farm_id','region','psu','extension','area_ha','adoption01']
    write('probability',cols+['weight'],sample);write('voluntary',cols,vol)
    write('population_totals',['region','N','adopters','extension_total'],[(g,sum(x[1]==g for x in pop),sum(x[5] for x in pop if x[1]==g),sum(x[3] for x in pop if x[1]==g)) for g in ['brejo','agreste','sertao']])
    # Fictional short replies, no names. Accent-free tokens make independent check transparent.
    themes=[['agua irrigacao custo','agua seca reservatorio','irrigacao energia agua'],['solo cobertura erosao','solo adubo analise','cobertura solo conservacao'],['credito assistencia acesso','assistencia treinamento credito','credito custo financiamento']]
    rows=[]
    for i in range(90):
        g=i%3; t=g if r.random()<.73 else int(r.integers(0,3)); s=themes[t][int(r.integers(0,3))]+' '+['manejo','producao','tecnologia'][int(r.integers(0,3))]
        if i in [4,17]:s=''
        rows.append((f'X{i+1:03}', ['brejo','agreste','sertao'][g],s))
    write('open_responses',['id','region','response'],rows)
    # Scheduled annual panel; intermittent missing visits and outcomes.
    rows=[]
    for i in range(100):
        ext=int(r.random()<.5); state=int(r.random()<.35)
        for wave in range(1,5):
            if wave>1:state=int(r.random()<(.78 if state else .20+.18*ext))
            if wave>1 and r.random()<.12:continue
            y='' if wave>1 and r.random()<.035 else ('yes' if state else 'no')
            rows.append((f'P{i+1:03}',wave,ext,y))
    write('panel',['id','wave','extension','adoption'],rows)
    # Independently generated attributes; repeated choice tasks per respondent.
    rows=[]
    for i in range(100):
        for task in range(1,5):
            cost=r.choice([100,200,300,400],3); benefit=r.choice([1,2,3,4],3)
            eta=-.007*cost+.65*benefit;p=np.exp(eta-eta.max());p/=p.sum();pick=r.choice(3,p=p)
            rows.extend((f'D{i+1:03}',task,chr(65+j),int(cost[j]),int(benefit[j]),int(j==pick)) for j in range(3))
    write('choice',['id','task','alternative','cost_brl','benefit','chosen'],rows)
if __name__=='__main__':generate()
