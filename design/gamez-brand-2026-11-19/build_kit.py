from pathlib import Path
import io,json,math,shutil,zipfile,hashlib
import cv2,numpy as np
from PIL import Image,ImageDraw
import pymupdf as fitz
import resvg_py
from fontTools.ttLib import TTFont as Font
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.reportLabPen import ReportLabPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.svgLib.path import parse_path
from fontTools.fontBuilder import FontBuilder
from fontTools.varLib.instancer import instantiateVariableFont
from reportlab.pdfgen import canvas
from reportlab.pdfgen.pathobject import PDFPathObject
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor

ROOT=Path(__file__).resolve().parents[2]
PORTABLE=Path(__file__).parent.name=='05-Source'
OUT=Path(__file__).resolve().parents[1] if PORTABLE else ROOT/'output/GAMEZ-Logo-Brand-Kit'
TMP=OUT/'05-Source/review' if PORTABLE else ROOT/'tmp/pdfs/gamez-brand'
SOURCE=Path('C:/Users/admin/AppData/Local/Temp/codex-clipboard-31a2c509-8d2d-4103-8b10-7a95a5c457a9.png')
if PORTABLE or not SOURCE.exists():SOURCE=OUT/'05-Source/Original-reference.png'
for p in [OUT,TMP,*[OUT/s for s in ['01-Guide','02-Wordmark','03-Symbols','04-Fonts','05-Source']]]:p.mkdir(parents=True,exist_ok=True)
PURPLE='#500589';INK='#210C38';WHITE='#FFFFFF';CYAN='#00D9F5';BLUE='#2865FF';VIOLET='#873AFF';PINK='#F05AF5';PAPER='#F6F2FA';MUTED='#71647F';LINE='#DDD4E5'
rgb=np.array(Image.open(SOURCE).convert('RGB'))
mask=((rgb[:,:,1]>40)|(rgb[:,:,0]>150)).astype('uint8')*255
cs,h=cv2.findContours(mask,cv2.RETR_TREE,cv2.CHAIN_APPROX_NONE)

def smooth(co):
    p=co.reshape(-1,2).astype(float)
    p=(np.roll(p,2,axis=0)+2*np.roll(p,1,axis=0)+3*p+2*np.roll(p,-1,axis=0)+np.roll(p,-2,axis=0))/9
    tangent=np.roll(p,-3,axis=0)-np.roll(p,3,axis=0)
    normal=np.stack([-tangent[:,1],tangent[:,0]],axis=1)
    normal/=np.maximum(np.linalg.norm(normal,axis=1,keepdims=True),.001)
    # Contours follow pixel centres. Preserve the half-pixel edge footprint;
    # reversed hole winding naturally moves the boundary into the counter.
    p+=.5+.5*normal
    p=cv2.approxPolyDP(p.astype(np.float32),.28,True).reshape(-1,2)
    mid=(p[-1]+p[0])/2;d=f'M{mid[0]:.3f},{mid[1]:.3f}'
    for i,a in enumerate(p):
        e=(a+p[(i+1)%len(p)])/2;d+=f' Q{a[0]:.3f},{a[1]:.3f} {e[0]:.3f},{e[1]:.3f}'
    return d+' Z'

def fit_grad(region):
    inner=cv2.erode(region,np.ones((5,5),np.uint8));yy,xx=np.where(inner>0)
    step=max(1,len(xx)//9000);xx=xx[::step];yy=yy[::step];values=rgb[yy,xx].astype(float);best=None
    for deg in range(0,180,2):
        a=math.radians(deg);vx,vy=math.cos(a),math.sin(a);pr=xx*vx+yy*vy;lo,hi=pr.min(),pr.max();t=(pr-lo)/(hi-lo);stops=np.linspace(0,1,12);cols=[]
        for st in stops:
            sel=np.abs(t-st)<.055;cols.append(np.mean(values[sel],axis=0) if sel.any() else values[np.argmin(np.abs(t-st))])
        cols=np.array(cols);pred=np.array([np.interp(t,stops,cols[:,k]) for k in range(3)]).T;err=float(np.mean((pred-values)**2))
        if best is None or err<best[0]:best=(err,vx,vy,lo,hi,cols)
    err,vx,vy,lo,hi,cols=best
    return {'xy':[vx*lo,vy*lo,vx*hi,vy*hi],'stops':[[float(t),'#'+''.join(f'{int(round(v)):02X}' for v in col)] for t,col in zip(np.linspace(0,1,12),cols)],'rmse':round(math.sqrt(err),2)}

external=sorted([i for i,c in enumerate(cs) if h[0,i,3]==-1 and cv2.contourArea(c)>100],key=lambda i:cv2.boundingRect(cs[i])[0])
assert len(external)==7
pieces=[]
for name,i in zip(['G','A','M','E','Z-upper','Z-spine','Z-lower'],external):
    d=smooth(cs[i]);region=np.zeros(mask.shape,np.uint8);cv2.drawContours(region,cs,i,255,-1)
    if name=='A':
        children=[j for j in range(len(cs)) if h[0,j,3]==i and cv2.contourArea(cs[j])>100]
        assert len(children)==2
        for j in children:d+=' '+smooth(cs[j]);cv2.drawContours(region,cs,j,0,-1)
    p={'id':name,'path':d}
    if name=='A' or name.startswith('Z'):p['gradient']=fit_grad(region)
    pieces.append(p)
buttons=[j for j,c in enumerate(cs) if cv2.contourArea(c)>100 and 330<cv2.boundingRect(c)[0]<480 and 630<cv2.boundingRect(c)[1]<680]
assert len(buttons)==5
for k,j in enumerate(buttons):pieces.append({'id':'button-'+str(k),'path':smooth(cs[j])})
controller=next(j for j,c in enumerate(cs) if cv2.boundingRect(c)[0]==313 and cv2.contourArea(c)>10000)
controller_path=smooth(cs[controller])

def selected(kind):
    return [p for p in pieces if kind=='wordmark' or (kind=='z' and p['id'].startswith('Z')) or (kind=='a' and (p['id']=='A' or p['id'].startswith('button')))]

def bounds(kind,pad=True):
    b={'wordmark':(88,490,1082,264),'z':(898,490,272,264),'a':(277,509,249,232)}[kind];x,y,w,hh=b
    q=66 if pad else 0
    return x-q,y-q,w+2*q,hh+2*q

def solid_for(p,theme):
    if theme in ['black','white','purple']:return {'black':'#000000','white':WHITE,'purple':PURPLE}[theme]
    if 'gradient' in p:return None
    if p['id'].startswith('button'):return WHITE
    return WHITE if theme=='primary' else PURPLE

def svg(kind,theme,bg=None,pad=True):
    x,y,w,hh=bounds(kind,pad);defs='';body=''
    if bg:body+=f'<path d="M{x},{y}h{w}v{hh}h{-w}Z" fill="{bg}"/>'
    # The dark controller is an independent vector layer; mono versions leave it open.
    if kind!='z' and theme in ['primary','light']:body+=f'<path id="controller" d="{controller_path}" fill="{PURPLE}"/>'
    for p in selected(kind):
        fill=solid_for(p,theme);pid=p['id']
        if fill is None:
            g=p['gradient'];xx=g['xy'];st=''.join(f'<stop offset="{off:.6f}" stop-color="{col}"/>' for off,col in g['stops'])
            defs+=f'<linearGradient id="g-{pid}" gradientUnits="userSpaceOnUse" x1="{xx[0]}" y1="{xx[1]}" x2="{xx[2]}" y2="{xx[3]}">{st}</linearGradient>';fill=f'url(#g-{pid})'
        body+=f'<path id="{pid}" d="{p["path"]}" fill="{fill}" fill-rule="evenodd"/>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{hh}" viewBox="{x} {y} {w} {hh}"><title>GAMEZ / {kind} / {theme}</title><desc>Traced from supplied reference. Editable native paths and reconstructed gradients; no embedded raster or live text.</desc><defs>{defs}</defs>{body}</svg>'

def path_obj(d):
    p=PDFPathObject();p.closePath=p.close;parse_path(d,ReportLabPen(None,path=p));return p

def native(c,kind,theme,x,top,width,pad=True):
    bx,by,bw,bh=bounds(kind,pad);sc=width/bw;c.saveState();c.translate(x,top);c.scale(sc,-sc);c.translate(-bx,-by)
    if kind!='z' and theme in ['primary','light']:
        c.setFillColor(HexColor(PURPLE));c.drawPath(path_obj(controller_path),stroke=0,fill=1,fillMode=0)
    for p in selected(kind):
        c.saveState();col=solid_for(p,theme)
        if col:
            c.setFillColor(HexColor(col));c.drawPath(path_obj(p['path']),stroke=0,fill=1,fillMode=0)
        else:
            c.clipPath(path_obj(p['path']),stroke=0,fill=0,fillMode=0);g=p['gradient'];c.linearGradient(*g['xy'],[HexColor(col) for _,col in g['stops']],[t for t,_ in g['stops']])
        c.restoreState()
    c.restoreState();return bh*sc

exports=[]
for kind,themes in [('wordmark',['primary','light','black','white','purple']),('z',['primary','black','white','purple']),('a',['primary','black','white','purple'])]:
    for theme in themes:
        dest=OUT/('02-Wordmark' if kind=='wordmark' else '03-Symbols');name=f'GAMEZ-{kind}-{theme}';s=svg(kind,theme)
        (dest/(name+'.svg')).write_text(s,encoding='utf-8');(dest/(name+'.png')).write_bytes(resvg_py.svg_to_bytes(svg_string=s,width=3600 if kind=='wordmark' else 1600))
        bx,by,bw,bh=bounds(kind);pw=720;ph=pw*bh/bw;c=canvas.Canvas(str(dest/(name+'.pdf')),pagesize=(pw,ph));native(c,kind,theme,0,ph,pw);c.save();exports.append(name)
s=svg('wordmark','primary',PURPLE);dest=OUT/'02-Wordmark';name='GAMEZ-wordmark-purple-background'
(dest/(name+'.svg')).write_text(s,encoding='utf-8');(dest/(name+'.png')).write_bytes(resvg_py.svg_to_bytes(svg_string=s,width=3600))
bx,by,bw,bh=bounds('wordmark');c=canvas.Canvas(str(dest/(name+'.pdf')),pagesize=(720,720*bh/bw));c.setFillColor(HexColor(PURPLE));c.rect(0,0,720,720*bh/bw,fill=1,stroke=0);native(c,'wordmark','primary',0,720*bh/bw,720);c.save();exports.append(name)

# Fonts are bundled from existing licensed project assets.
base=ROOT/'output/Net-Z-Vector-Logo-Brand-Kit/05-Fonts'
if not PORTABLE:
    for family in ['Sora','Manrope']:shutil.copytree(base/family,OUT/'04-Fonts'/family,dirs_exist_ok=True)
for name in ['Sora400','Sora500','Sora600','Sora700','Manrope400','Manrope500','Manrope600']:
    family=name[:-3];weight=int(name[-3:]);f=instantiateVariableFont(Font(OUT/'04-Fonts'/family/(family+'-Variable.ttf')),{'wght':weight},inplace=True)
    for rec in f['name'].names:
        if rec.nameID in [1,4,6]:rec.string=name.encode(rec.getEncoding())
        elif rec.nameID==2:rec.string='Regular'.encode(rec.getEncoding())
    fp=TMP/(name+'.ttf');f.save(fp);pdfmetrics.registerFont(TTFont(name,str(fp)))

# Limited custom display font: only the actual traced brand letters and full lockup.
order=['.notdef','space','G','A','M','E','Z','signature'];fb=FontBuilder(2048,isTTF=True);fb.setupGlyphOrder(order);glyphs={};metrics={}
for name in order:
    pen=TTGlyphPen(None)
    if name not in ['.notdef','space']:
        group=selected('wordmark') if name=='signature' else [p for p in pieces if p['id']==name or (name=='A' and p['id'].startswith('button')) or (name=='Z' and p['id'].startswith('Z'))]
        start,adv={'G':(88,229),'A':(277,269),'M':(517,217),'E':(727,180),'Z':(898,292),'signature':(88,1102)}[name]
        q=Cu2QuPen(TransformPen(pen,(5,0,0,-5,-start*5,754*5)),max_err=.5,reverse_direction=True)
        for p in group:parse_path(p['path'],q)
        metrics[name]=(adv*5,0)
    else:metrics[name]=(400,0)
    glyphs[name]=pen.glyph()
fb.setupCharacterMap({32:'space',71:'G',65:'A',77:'M',69:'E',90:'Z',0xE000:'signature'});fb.setupGlyf(glyphs);fb.setupHorizontalMetrics(metrics);fb.setupHorizontalHeader(ascent=1600,descent=-300)
fb.setupNameTable({'familyName':'GAMEZ Signature','styleName':'Regular','uniqueFontIdentifier':'GAMEZSignature-20261119','fullName':'GAMEZ Signature Regular','psName':'GAMEZSignature-Regular','version':'Version 1.0'})
fb.setupOS2(sTypoAscender=1600,sTypoDescender=-300,usWinAscent=1600,usWinDescent=300);fb.setupPost();fb.setupMaxp();fb.save(OUT/'04-Fonts/GAMEZ-Signature-Regular.ttf')
(OUT/'04-Fonts/READ-ME.txt').write_text('Sora: supporting headings, 600/700. Manrope: supporting body copy, 400/500. Original license files included.\nGAMEZ Signature is a limited custom monochrome display font traced from the supplied logo. Only G A M E Z, space and U+E000 (complete original lockup) exist. It is NOT a full alphabet or the identified source font. Type the U+E000 glyph to preserve original spacing. Use SVG/PDF artwork for official logos and gradient colour. No trademark clearance is asserted.\n',encoding='utf-8')

manifest={'source_sha256':hashlib.sha256(SOURCE.read_bytes()).hexdigest(),'source_dimensions':[1254,1254],'method':'Smoothed quadratic contour trace; source-fitted linear gradients; white letters normalized; no raster embedding','art_bounds':[88,490,1082,264],'pieces':pieces,'controller_path':controller_path,'exports':exports}
(OUT/'05-Source/trace-master.json').write_text(json.dumps(manifest,indent=2),encoding='utf-8')
if SOURCE.resolve()!=(OUT/'05-Source/Original-reference.png').resolve():shutil.copy2(SOURCE,OUT/'05-Source/Original-reference.png')
print('Assets and fonts complete',flush=True)

# Logo-only guide, all displayed brand artwork drawn as native PDF paths.
W,H=1120,790;c=canvas.Canvas(str(OUT/'01-Guide/GAMEZ-Logo-Brand-Guide.pdf'),pagesize=(W,H));c.setTitle('GAMEZ | Logo Brand Guide');c.setAuthor('GAMEZ')
def rect(x,y,w,h,col,r=0):
    c.setFillColor(HexColor(col));c.setStrokeColor(HexColor(col))
    if r:c.roundRect(x,H-y-h,w,h,r,fill=1,stroke=0)
    else:c.rect(x,H-y-h,w,h,fill=1,stroke=0)
def txt(t,x,y,size=14,font='Manrope400',col=INK):
    c.setFillColor(HexColor(col));c.setFont(font,size);c.drawString(x,H-y-size*.82,t)
def para(t,x,y,width,size=16,col=MUTED,font='Manrope400',leading=1.5):
    words=t.split();line='';yy=y
    for word in words:
        trial=(line+' '+word).strip()
        if pdfmetrics.stringWidth(trial,font,size)>width and line:txt(line,x,yy,size,font,col);yy+=size*leading;line=word
        else:line=trial
    if line:txt(line,x,yy,size,font,col)
    return yy+size*leading
def line(x1,y1,x2,y2,col=LINE,dash=None):
    c.setStrokeColor(HexColor(col));c.setLineWidth(1);c.setDash(dash or []);c.line(x1,H-y1,x2,H-y2);c.setDash([])
def logo(x,y,w,kind='wordmark',theme='primary',pad=True):return native(c,kind,theme,x,H-y,w,pad)
def page(num,kicker,title,desc=None,dark=False):
    rect(0,0,W,H,INK if dark else PAPER);txt('GAMEZ / LOGO STANDARDS',48,32,11,'Sora600',WHITE if dark else PURPLE);txt(f'{num:02d} / {kicker.upper()}',820,32,11,'Sora500',WHITE if dark else MUTED);line(48,60,1072,60,'#503B63' if dark else LINE)
    txt(title,48,90,36,'Sora600',WHITE if dark else INK)
    if desc:para(desc,50,148,940,15,'#CABED4' if dark else MUTED)
def footer(num,dark=False):
    line(48,736,1072,736,'#503B63' if dark else LINE);txt('GAMEZ  /  Traced identity system  /  November 2026',48,753,10,'Manrope400','#CABED4' if dark else MUTED);txt(f'{num:02d}',1047,752,11,'Sora600',WHITE if dark else PURPLE);c.showPage()
def label(t,x,y):txt(t,x,y,11,'Sora600',PURPLE)

rect(0,0,W,H,PURPLE);txt('G A M E Z',52,42,12,'Sora600',WHITE);txt('LOGO BRAND GUIDE / 01',820,42,11,'Sora500',WHITE)
logo(48,218,1024);line(52,585,1068,585,'#9060AC');txt('Original character.',52,623,36,'Sora600',WHITE);txt('Professional precision.',52,669,36,'Sora600',WHITE);txt('TRACED VECTOR EDITION',805,641,11,'Sora600',WHITE);txt('19 NOVEMBER 2026',805,667,11,'Manrope400',WHITE);c.showPage()

page(2,'Identity','One logo. Every detail retained.','A faithful restoration of the supplied GAMEZ reference, with practical standards for consistent reproduction.')
rect(48,218,1024,310,PURPLE,18);logo(78,239,964)
for x,n,t,b in [(48,'01','Rounded wordmark','The G, M and E retain the reference letterforms. They are custom artwork, not retyped text.'),(398,'02','Controller A','The A retains its triangular counter, controller silhouette, cross pad and four circular buttons.'),(748,'03','Three-piece Z','The separate upper stroke, curved spine and lower stroke preserve the supplied symbol.')]:
    txt(n,x,565,12,'Sora600',VIOLET);txt(t,x,591,21,'Sora600');para(b,x,629,310,14)
footer(2)

page(3,'Construction','Proportion & clear space','Use the supplied master as one locked group. The rules below are standards proposed for this traced edition.')
x,y,w=124,280,872;hh=w*264/1082;q=w*66/1082
rect(x-q,y-q,w+q*2,hh+q*2,WHITE,12);logo(x,y,w,theme='light',pad=False)
for yy in [y-q,y,y+hh,y+hh+q]:line(x-q,yy,x+w+q,yy,LINE,[4,4])
for xx in [x-q,x,x+w,x+w+q]:line(xx,y-q,xx,y+hh+q,LINE,[4,4])
txt('x',x-q+15,y+hh+15,16,'Sora600',PURPLE);txt('Artwork width : height = 4.10 : 1',124,570,23,'Sora600');para('Define x as one quarter of the full logo height. Keep at least x clear on every side. Clear space excludes other text, crop edges and graphic elements.',124,617,610,16)
txt('H = 264 units',800,570,14,'Sora600',PURPLE);txt('x = 66 units',800,600,14,'Sora600',PURPLE);txt('W = 1082 units',800,630,14,'Sora600',PURPLE);footer(3)

page(4,'Logo versions','The right version for the surface.','Use colour where reproduction permits. Use the one-colour masters when gradients are unsuitable.')
for x,y,bg,theme,title in [(48,218,PURPLE,'primary','01  Primary / purple or dark'),(572,218,WHITE,'light','02  Colour / light surfaces'),(48,468,WHITE,'black','03  Solid black / one colour'),(572,468,INK,'white','04  Solid white / reverse')]:
    rect(x,y,500,196,bg,14);logo(x+24,y+22,452,theme=theme);txt(title,x,y+210,14,'Sora500')
footer(4)

page(5,'Colour','Electric colour. Deep purple foundation.','The palette below is a practical sRGB specification derived from the reference. Master gradients retain fitted intermediate stops.')
swatches=[('Deep purple',PURPLE),('Cyan',CYAN),('Electric blue',BLUE),('Violet',VIOLET),('Pink',PINK),('White',WHITE)]
for i,(name,col) in enumerate(swatches):
    x=48+i*173;rect(x,228,159,156,col,10);txt(name,x,402,16,'Sora600');txt(col,x,432,14,'Manrope500');v=tuple(int(col[j:j+2],16) for j in [1,3,5]);txt('RGB '+', '.join(map(str,v)),x,458,11,'Manrope400',MUTED)
rect(48,518,1024,180,WHITE,14);logo(76,537,410,theme='light');label('GRADIENT HANDLING',547,548);para('Keep each gradient attached to its original shape. Scale the artwork proportionally; do not rotate, reverse or flatten the colour flow. The SVG and PDF masters are the colour authority.',547,579,478,15)
footer(5)

page(6,'Typography','Custom logo. Considered typography.','Keep the traced wordmark intact. Use the included supporting families for communication around the logo.')
rect(48,218,1024,147,PURPLE,14);logo(70,222,520);txt('GAMEZ Signature',655,254,24,'Sora600',WHITE);para('Custom display font included. Limited to G, A, M, E, Z and the complete logo glyph.',655,293,360,14,WHITE)
label('HEADINGS / SORA SEMIBOLD 600',48,408);txt('Ready to play.',48,447,49,'Sora600');txt('ABCDEFGHIJKLMNOPQRSTUVWXYZ',49,513,16,'Sora500');txt('0123456789',49,547,20,'Sora600')
label('BODY / MANROPE REGULAR 400',624,408);para('Clear information. Confident presentation. Use Manrope for supporting copy, captions and everyday communication.',624,449,425,21,INK);txt('Aa Bb Cc Dd Ee Ff Gg / 0123456789',624,560,17,'Manrope400')
para('Use Sora 600-700 for short headings and Manrope 400-500 for body copy. Both font families and their license files are included. The source logo font is unidentified; these are supporting font selections.',48,647,1018,14)
footer(6)

page(7,'Symbols','Two extracts. One identity.','These symbols come directly from the supplied logo. Use the full wordmark wherever first-time recognition matters.')
for x,kind,title,body in [(48,'z','Z / compact signature','Use for established brand contexts, avatars and compact placements. Preserve all three pieces as one group.'),(572,'a','Controller A / gaming accent','Use as a secondary gaming accent. It does not replace the primary GAMEZ wordmark in a first introduction.')]:
    rect(x,218,500,300,PURPLE,16);logo(x+120,228,260,kind=kind);txt(title,x,551,23,'Sora600');para(body,x,594,472,16)
footer(7)

page(8,'Scale','Small enough to fit. Clear enough to read.','Suggested minimum artwork sizes, excluding clear space. Inspect the final medium before production.')
label('FULL WORDMARK',48,226);rect(48,259,570,120,PURPLE,10);logo(82,296,300,pad=False);txt('240 px / 45 mm wide',48,405,24,'Sora600');para('Below this size, controller detail loses clarity. For a restricted space, use the Z symbol and provide the brand name nearby.',48,450,520,16)
label('COMPACT SYMBOLS',704,226);rect(704,259,368,120,PURPLE,10);logo(746,286,58,kind='z',pad=False);logo(903,286,58,kind='a',pad=False);txt('Z: 32 px / 8 mm',704,405,18,'Sora600');txt('A: 64 px / 12 mm',704,441,18,'Sora600');para('At smaller sizes, choose a one-colour Z. Check the A buttons and counter carefully.',704,486,356,15)
rect(48,598,1024,99,WHITE,12);label('OUTPUT-SPECIFIC CHECK',72,619);para('These are starting standards, not universal production limits. For embroidery, engraving or textured stock, ask the supplier to proof the one-colour version at actual size.',72,647,960,14)
footer(8)

page(9,'Backgrounds','Keep the silhouette unmistakable.','The primary mark is white and gradient colour on deep purple. Choose the version that gives every component sufficient separation.')
for x,y,bg,theme,title in [(48,220,PURPLE,'primary','Preferred: deep purple + primary'),(572,220,WHITE,'light','Light surfaces: purple lettering + colour'),(48,461,'#17121D','white','Dark or busy placements: solid reverse'),(572,461,'#E9E1F2','purple','Quiet light surfaces: solid purple')]:
    rect(x,y,500,178,bg,12);logo(x+30,y+14,440,theme=theme);txt(title,x,y+191,14,'Sora500')
para('On photography, place the logo on a solid quiet panel with its full clear space. Avoid placing the gradient A or Z over similar cyan, violet or pink details.',48,681,1000,14)
footer(9)

page(10,'Integrity','Protect the original character.','Keep the wordmark, controller details and Z silhouette together exactly as supplied in the master files.')
rules=[('01','Do not stretch','Scale width and height together. Never compress the wordmark to fit a narrow slot.'),('02','Do not retype','Do not substitute a rounded font for the traced G, A, M or E.'),('03','Do not rearrange','Preserve the reference spacing and the three-piece Z arrangement.'),('04','Do not add effects','Avoid outlines, drop shadows, bevels and extra glow around the logo.'),('05','Do not recolour pieces','Use supplied colour, white, black or purple versions. Keep gradients in their original direction.'),('06','Do not lose detail','Keep the A counter, cross pad and four buttons. Never fill or merge these details.')]
for i,(n,title,body) in enumerate(rules):
    col=i%3;row=i//3;x=48+col*350;y=225+row*238;rect(x,y,324,211,WHITE,12);txt(n,x+20,y+21,13,'Sora600',VIOLET);txt(title,x+20,y+57,19,'Sora600');para(body,x+20,y+98,281,15)
footer(10)

page(11,'Production','Use the right master.','Every logo export is supplied as SVG, vector PDF and PNG. The logo files contain outlined artwork; no installed font is required.')
rows=[('SVG','Editable vector / digital master','Best for websites, design software and scaling. Paths and gradients remain editable.'),('PDF','Native vector / supplier handoff','Best for print workflows. Confirm colour conversion and proofs with the printer.'),('PNG','Transparent raster / quick use','Wordmarks: 3600 px wide. Symbols: 1600 px wide. Dimensions include the clear-space canvas.'),('TTF','Limited custom logo font','GAMEZ Signature is monochrome. Use U+E000 for original lockup spacing; use vectors for colour.')]
for i,(fmt,title,body) in enumerate(rows):
    y=226+i*106;txt(fmt,48,y+5,30,'Sora600',PURPLE);txt(title,211,y,20,'Sora600');para(body,211,y+35,829,15);line(48,y+89,1072,y+89)
para('Colour files use sRGB. CMYK and spot-colour matches are not assigned: bright screen gradients require substrate-specific print proofing. Keep the supplied vector master as the source.',48,682,1015,14)
footer(11)

page(12,'Delivery','Your complete logo toolkit.','A focused identity package built around the attached GAMEZ logo.',dark=True)
for i,(title,desc) in enumerate([('01 / Guide','12-page logo brand guide and visual overview.'),('02 / Wordmark','Primary, light-surface, black, white, purple and purple-background editions.'),('03 / Symbols','Z and controller A extracts in colour, black, white and purple.'),('04 / Fonts','Sora, Manrope, licenses and the custom limited GAMEZ Signature TTF.'),('05 / Source','Original reference, trace data and reproducible build source.')]):
    y=230+i*76;txt(title,50,y,20,'Sora600',WHITE);para(desc,341,y+3,687,15,'#CABED4')
line(48,631,1072,631,'#503B63');para('Restoration note: contours are traced from the supplied 1254 x 1254 image and smoothed for vector use. Gradients are reconstructed, and white letters are normalized. This is a faithful vector restoration, not a pixel-identical copy. Supporting standards and font choices are proposed in this guide.',50,654,1010,13,'#CABED4')
footer(12);c.save()

# Review renders and visual overview.
doc=fitz.open(OUT/'01-Guide/GAMEZ-Logo-Brand-Guide.pdf')
for i,p in enumerate(doc):p.get_pixmap(matrix=fitz.Matrix(1,1),alpha=False).save(TMP/f'page-{i+1:02d}.png')
thumbs=[]
for i in range(len(doc)):
    im=Image.open(TMP/f'page-{i+1:02d}.png');im.thumbnail((448,316));thumbs.append(im)
sheet=Image.new('RGB',(448*3,340*4),'#ddd4e5')
for i,im in enumerate(thumbs):sheet.paste(im,((i%3)*448,(i//3)*340))
sheet.save(TMP/'contact-sheet.png')

# Overview is an actual rendered page, not a mockup photograph.
doc[0].get_pixmap(matrix=fitz.Matrix(1.5,1.5),alpha=False).save(OUT/'01-Guide/GAMEZ-Guide-Preview.png')
preview=Image.open(io.BytesIO(resvg_py.svg_to_bytes(svg_string=svg('wordmark','primary',PURPLE),width=1600)))
preview.save(OUT/'01-Guide/GAMEZ-Logo-Preview.png')
(OUT/'START-HERE.md').write_text('''# GAMEZ logo brand kit

Start with `01-Guide/GAMEZ-Logo-Brand-Guide.pdf`.

The attached GAMEZ logo has been traced into native vector artwork. No source image is embedded in the logo SVGs or PDFs. The original is kept separately in 05-Source for reference. Contours were smoothed and gradients reconstructed; this is not a pixel-identical reproduction.

## Choose a file
- Dark / purple surface: wordmark-primary.
- White / light surface: wordmark-light.
- Single colour: black, white or purple.
- Ready purple panel: wordmark-purple-background.
- Small brand symbol: z-primary or z in one colour.
- Secondary gaming accent: a-primary or a in one colour.

14 variants, each in SVG, vector PDF and PNG. All files include clear-space padding. Transparent PNG wordmarks are 3600 px wide and symbols are 1600 px wide. The purple-background edition is intentionally opaque. SVG/PDF artwork has no font dependency. Colour is sRGB; printer-specific CMYK conversion should be proofed.

## Typography
The logo uses traced custom lettering; the original font is unidentified. Sora 600/700 is proposed for supporting headings and Manrope 400/500 for supporting body text. Font files and their licenses are included.

GAMEZ Signature is a custom monochrome TTF with ONLY G A M E Z, space and U+E000 (complete lockup). It is not a full alphabet. For exact original spacing use U+E000; for official colour artwork use SVG/PDF. The font is a convenience asset, not a substitute for the vector master.

## Rebuild
05-Source/build_kit.py is the authoring source. Run it with Python from the unpacked kit; it reads the included original reference and licensed fonts. Dependencies: numpy, opencv-python, Pillow, PyMuPDF, resvg-py, fonttools and reportlab. trace-master.json preserves the paths, gradients and source hash for independent reuse. Rebuilding overwrites the kit exports and places review renders under 05-Source/review.

The proposed guide rules apply to this standalone GAMEZ package. Net Z application branding is unchanged.
''',encoding='utf-8')
if Path(__file__).resolve()!=(OUT/'05-Source/build_kit.py').resolve():shutil.copy2(Path(__file__),OUT/'05-Source/build_kit.py')
print('Guide complete:',len(doc),'pages; variants:',len(exports),flush=True)
