"""Rebuild current bilingual guides from curated JSON. Python dependencies: reportlab,
matplotlib, svglib, PyMuPDF. Does not execute R or require R.
Run from package root: python tools/generate_guides_11B.py
Set AFF_GUIDE_PNG_DPI=300 (default) or 600 for page PNGs.
"""
from pathlib import Path
import os,json,io,html,re,csv
import fitz
from reportlab.pdfgen import canvas
from reportlab.lib.colors import HexColor
from reportlab.lib.pagesizes import A4
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import Paragraph
from reportlab.lib.styles import ParagraphStyle
from matplotlib.mathtext import math_to_image
from svglib.svglib import svg2rlg
from reportlab.graphics import renderPDF
ROOT=Path(__file__).resolve().parents[1]; OUT=ROOT/'cheatsheets'/'current'
G=json.loads((OUT/'guide_content_11B.json').read_text()); W,H=A4
FONTS=Path(os.environ.get('AFF_GUIDE_FONTS','/usr/share/fonts/truetype/dejavu'))
for n,p in [('Sans','DejaVuSans.ttf'),('Bold','DejaVuSans-Bold.ttf'),('Mono','DejaVuSansMono.ttf')]: pdfmetrics.registerFont(TTFont(n,str(FONTS/p)))
INK='#142C3A'; MUTED='#465C67'; GREEN='#11675F'; PALE='#EAF5F2'; BLUE='#185985'; LINE='#D4E0E3'; PAPER='#F5F8F9'; GOLD='#8E4D19'; CREAM='#FFF3E4'
VERSION='0.2.0.9037'; DPI=int(os.environ.get('AFF_GUIDE_PNG_DPI','300'))
assert DPI>=150

def para(c,s,x,y,w,fs=10,leading=None,color=INK,font='Sans'):
    style=ParagraphStyle('p',fontName=font,fontSize=fs,leading=leading or fs*1.32,textColor=HexColor(color),spaceBefore=0,spaceAfter=0)
    p=Paragraph(html.escape(s),style);_,h=p.wrap(w,900); p.drawOn(c,x,y-h); return y-h

def rect(c,x,y,w,h,color): c.setFillColor(HexColor(color));c.rect(x,y,w,h,fill=1,stroke=0)
def label(c,s,x,y,fs=9,color=GREEN): return para(c,s,x,y,W-x-36,fs,color=color,font='Bold')
def code(c,s,x,y,w):
    lines=s.splitlines(); fs=min(9.5, (w-20)/(max(len(t) for t in lines)*0.602)); assert fs>=7.5,(s,fs)
    h=18+len(lines)*12.2;rect(c,x,y-h,w,h,PAPER);c.setFillColor(HexColor(INK));c.setFont('Mono',fs)
    for i,t in enumerate(lines):c.drawString(x+10,y-13-i*12.2,t)
    return y-h

def base(c,lang,i,title,subtitle):
    pt=lang=='pt';rect(c,0,H-10,W,10,GREEN)
    c.setFillColor(HexColor(GREEN));c.setFont('Bold',11);c.drawString(36,H-34,'agriFormFlow')
    c.setFont('Sans',8.5);c.setFillColor(HexColor(MUTED));c.drawRightString(W-36,H-34,VERSION+'  |  '+('REFERÊNCIA RÁPIDA' if pt else 'QUICK REFERENCE'))
    y=para(c,title,36,H-53,W-72,22,26,font='Bold');y=para(c,subtitle,36,y-7,W-72,9,12,color=MUTED)
    c.setStrokeColor(HexColor(LINE));c.line(36,42,W-36,42);c.setFont('Sans',8);c.setFillColor(HexColor(MUTED));c.drawString(36,27,'11B  |  '+('Exemplos R: validação local pendente' if pt else 'R examples: local validation pending'))
    c.drawRightString(W-36,27,f'{i:02d} / {len(G)+1:02d}');return y-16

SETUP='''library(agriFormFlow)
source(system.file("examples","agronomy","load_cases.R",
                   package="agriFormFlow",mustWork=TRUE))
source(system.file("examples","agronomy","advanced","load_advanced.R",
                   package="agriFormFlow",mustWork=TRUE))
train <- case_data("farm_development")
test <- case_data("farm_validation")
train$farm_id <- test$farm_id <- NULL'''
FLOW=[('01','Audit data and define question','Auditar dados e definir a pergunta','prepare, plan'),('02','Probability or voluntary survey?','Amostra probabilística ou voluntária?','survey, nonprob, small, missing'),('03','Association, profiles or measurement?','Associação, perfis ou mensuração?','association, ca, mca, typology, scales, factor, network'),('04','Outcome, text, choice or repeated visits?','Resposta, texto, escolha ou visitas repetidas?','regression, text, choice, longitudinal'),('05','Predict and validate independently','Predizer e validar de forma independente','prediction'),('06','Communicate results and uncertainty','Comunicar resultados e incerteza','report')]

def overview(c,lang):
    pt=lang=='pt'; c.bookmarkPage('selection'); c.addOutlineEntry('Seleção' if pt else 'Selection','selection'); y=base(c,lang,1,'Guia de seleção dos métodos' if pt else 'Method selection guide', '145 funções públicas  |  19 famílias  |  15 vinhetas' if pt else '145 exported functions  |  19 families  |  15 vignettes')
    page={g['key']:i+2 for i,g in enumerate(G)}
    for no,en,br,keys in FLOW:
        h=43;rect(c,36,y-h, W-72,h-3,PALE if int(no)%2 else PAPER);rect(c,36,y-h,33,h-3,GREEN)
        c.setFont('Bold',11);c.setFillColor(HexColor('#FFFFFF'));c.drawCentredString(52.5,y-24,no)
        para(c,br if pt else en,79,y-5,W-117,11,font='Bold');para(c,('Páginas: ' if pt else 'Pages: ')+', '.join(str(page[k.strip()]) for k in keys.split(',')),79,y-22,W-117,8.5,color=MUTED)
        y-=h+3
    y=label(c,'PREPARAÇÃO DOS EXEMPLOS' if pt else 'EXAMPLE SETUP',36,y-8);y=code(c,SETUP,36,y-6,W-72)
    y=para(c,'Os exemplos usam bases sintéticas, não resultados de campo. Consulte form_capabilities() e a ajuda de cada função para dependências e argumentos. Cada página é independente após a preparação. Os códigos não foram executados em R nesta etapa.' if pt else 'Examples use synthetic data, not field findings. Consult form_capabilities() and function help for dependencies and arguments. Each page is independent after setup. R code has not been executed in this phase.',36,y-11,W-72,9.5,color=MUTED)
    assert y>54,y;c.showPage()

def family(c,g,lang,i):
    pt=lang=='pt'; c.bookmarkPage(g['key']); c.addOutlineEntry(g[lang],g['key']); y=base(c,lang,i,g[lang],('VINHETAS: ' if pt else 'VIGNETTES: ')+g['vignette']); y=label(c,'FUNÇÃO / FINALIDADE' if pt else 'FUNCTION / PURPOSE',36,y)
    for j,f in enumerate(g['functions']):
        y-=3; col=205; desc_w=W-72-col-13
        # measure description before drawing the row
        p=Paragraph(html.escape(f[lang]),ParagraphStyle('measure',fontName='Sans',fontSize=10,leading=13)); _,dh=p.wrap(desc_w,500)
        rh=max(23,dh+9);rect(c,36,y-rh,W-72,rh,PAPER if j%2==0 else '#FFFFFF')
        fs=min(9.3,(col-10)/(len(f['name'])*.602));c.setFont('Mono',fs);c.setFillColor(HexColor(BLUE));c.drawString(43,y-15,f['name'])
        para(c,f[lang],36+col,y-4,desc_w,10,13);y-=rh
    y-=12; y=label(c,'FLUXO DE ANÁLISE' if pt else 'ANALYSIS FLOW',36,y); y-=5
    step_w=(W-72-34)/3; h=49
    for j,step in enumerate(g['flow_'+lang]):
        x=36+j*(step_w+17);rect(c,x,y-h,step_w,h,PALE);para(c,f'{j+1:02d}',x+8,y-5,step_w-16,8,color=GREEN,font='Bold');para(c,step,x+8,y-17,step_w-16,9.3,11.4,font='Bold')
        if j<2:
            c.setStrokeColor(HexColor(GREEN));c.setLineWidth(1.2); ax=x+step_w+3; ay=y-h/2; c.line(ax,ay,ax+10,ay); c.line(ax+10,ay,ax+6,ay+3); c.line(ax+10,ay,ax+6,ay-3)
    y-=h
    y-=12;y=label(c,'EXEMPLO R  /  APÓS A PREPARAÇÃO (P. 1)' if pt else 'R EXAMPLE  /  AFTER SETUP (P. 1)',36,y);s=g['example'] if pt else g['example'].replace('language="pt-BR"','language="en"'); y=code(c,s,36,y-5,W-72)
    if g['equation']:
        y-=10; buf=io.BytesIO();math_to_image('$'+g['equation']+'$',buf,format='svg',dpi=200,color=INK);buf.seek(0);drawing=svg2rlg(buf); scale=min(2.0, (W-100)/drawing.width, 48/drawing.height);drawing.scale(scale,scale)
        h=drawing.height*scale;rect(c,36,y-h-18,W-72,h+18,PALE);renderPDF.draw(drawing,c,(W-drawing.width*scale)/2,y-h-9);y-=h+18; y=para(c,g['eq_note_'+lang],36,y-4,W-72,8.4,color=MUTED)
    y-=12; y=label(c,'CUIDADOS DE INTERPRETAÇÃO' if pt else 'INTERPRETATION CHECK',36,y,color=GOLD); y=para(c,g['warning_'+lang],36,y-5,W-72,10,13.5,color=INK)
    y-=10; y=para(c,'Ajuda: ?'+g['functions'][0]['name']+'  |  Consulte as vinhetas para hipóteses, opções e exemplos completos.' if pt else 'Help: ?'+g['functions'][0]['name']+'  |  See vignettes for assumptions, options and full examples.',36,y,W-72,8.6,color=MUTED)
    assert y>53,(g['key'],lang,y);c.showPage()

for lang in ('en','pt'):
    stem='agriFormFlow_guia_pt-BR' if lang=='pt' else 'agriFormFlow_guide_en'; p=OUT/(stem+'.pdf');c=canvas.Canvas(str(p),pagesize=A4,pageCompression=1);c.setTitle('agriFormFlow '+VERSION+' | '+lang);c.setAuthor('agriFormFlow documentation');overview(c,lang)
    for i,g in enumerate(G,2): family(c,g,lang,i)
    c.save();d=fitz.open(p); assert len(d)==20
    img=OUT/'infographics'/lang;img.mkdir(parents=True,exist_ok=True)
    for i,pg in enumerate(d):
        name=f'{i+1:02d}_'+('selection' if i==0 else G[i-1]['key']);(img/(name+'.svg')).write_text(pg.get_svg_image(text_as_path=True));pg.get_pixmap(dpi=DPI,alpha=False).save(img/(name+'.png'))
        if i==0: pg.get_pixmap(dpi=600,alpha=False).save(OUT/(stem+'_selection_600dpi.png'))
    # Responsive searchable offline HTML with no remote assets or JS.
    pt=lang=='pt'; E=html.escape; title='Guia de referência rápida' if pt else 'Quick reference guide'; parts=[f'<!doctype html><html lang="{"pt-BR" if pt else "en"}"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>{title}</title><style>body{{font:16px/1.55 system-ui,sans-serif;color:#142c3a;max-width:980px;margin:auto;padding:20px}}h1,h2{{color:#11675f}}a{{color:#185985}}code,pre{{font-family:monospace}}pre{{background:#f5f8f9;padding:12px;overflow:auto}}table{{border-collapse:collapse;width:100%}}td,th{{padding:8px;text-align:left;border-bottom:1px solid #d4e0e3;overflow-wrap:anywhere}}tr:nth-child(even){{background:#f5f8f9}}section{{margin:2rem 0;border-top:2px solid #11675f}}.warn{{background:#fff3e4;padding:12px}}img{{max-width:100%}}@media(max-width:560px){{td{{font-size:13px}}}}</style><body><h1>agriFormFlow | {title}</h1><p>{VERSION} · {"145 funções · 19 famílias" if pt else "145 functions · 19 families"}</p><p><a href="{stem}.pdf">PDF</a> · <a href="../README.md">README</a></p><h2>{"Preparação" if pt else "Setup"}</h2><pre>{E(SETUP)}</pre><p>{"Dados sintéticos. Validação R pendente." if pt else "Synthetic data. R validation pending."}</p><h2>{"Índice" if pt else "Contents"}</h2><ol>']
    for g in G:parts.append(f'<li><a href="#{g["key"]}">{E(g[lang])}</a></li>')
    parts.append('</ol>')
    for i,g in enumerate(G,2):
        parts.append(f'<section id="{g["key"]}"><h2>{E(g[lang])}</h2><p>{E(g["vignette"])}</p><p><a href="infographics/{lang}/{i:02d}_{g["key"]}.svg">SVG</a> · <a href="infographics/{lang}/{i:02d}_{g["key"]}.png">PNG</a></p><table><thead><tr><th>{"Função" if pt else "Function"}</th><th>{"Finalidade" if pt else "Purpose"}</th></tr></thead><tbody>')
        for f in g['functions']: parts.append(f'<tr><td><code>{E(f["name"])}</code></td><td>{E(f[lang])}</td></tr>')
        parts.append('</tbody></table><p>'+E(' → '.join(g['flow_'+lang]))+'</p><pre>'+E(g['example'] if pt else g['example'].replace('language="pt-BR"','language="en"'))+'</pre>')
        if g['equation']:
            b=io.BytesIO();math_to_image('$'+g['equation']+'$',b,format='svg',dpi=200,color=INK);math=b.getvalue().decode();math=math[math.index('<svg'):];parts.append(f'<div role="img" aria-label="{E(g["equation"],quote=True)}">{math}</div><p>{E(g["eq_note_"+lang])}</p>')
        parts.append(f'<p class="warn">{E(g["warning_"+lang])}</p></section>')
    parts.append('</body></html>');(OUT/(stem+'.html')).write_text('\n'.join(parts),encoding='utf-8')
with (OUT/'api_index_11B.csv').open('w',encoding='utf-8-sig',newline='') as f:
    writer=csv.writer(f);writer.writerow(['function','family_en','family_pt','purpose_en','purpose_pt','page','vignette_with_example']);
    for i,g in enumerate(G,2):
        for r in g['functions']:writer.writerow([r['name'],g['en'],g['pt'],r['en'],r['pt'],i,r['vignette']])
print('Generated 2 PDFs, 2 HTML guides, 40 SVG/PNG pairs and 2 selection PNGs.')
