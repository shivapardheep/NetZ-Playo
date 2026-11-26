"""Native-vector restoration of the supplied uppercase NET Z, plus two separate signatures.

No source raster is embedded in any SVG, PDF or guide. PNGs are renders of paths.
"""
from pathlib import Path
import io,json,math,shutil,zipfile,hashlib
import cv2,numpy as np
from PIL import Image
import pymupdf as fitz
import resvg_py
from fontTools.ttLib import TTFont as Font
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.reportLabPen import ReportLabPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.svgLib.path import parse_path
from fontTools.fontBuilder import FontBuilder
from reportlab.pdfgen import canvas
from reportlab.pdfgen.pathobject import PDFPathObject
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor,Color

ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'output/Net-Z-Vector-Logo-Brand-Kit'
TMP=ROOT/'tmp/pdfs/net-z-vector-brand'
FD=Path(__file__).parent/'exact-source-fonts'
SOURCE=Path('C:/Users/admin/AppData/Local/Temp/codex-clipboard-f8a0d584-1ae9-4c70-a930-799985c1de37.png')
if not SOURCE.exists():SOURCE=ROOT/'netz-mobile-prototype/assets/net-z-original-wordmark.png'
for p in [OUT,TMP,OUT/'01-Guide',OUT/'02-Net-Z-Pinnacle',OUT/'03-Net-Z-Academy',OUT/'04-Master-and-Symbol',OUT/'05-Fonts',OUT/'06-Editable-Source']:
    p.mkdir(parents=True,exist_ok=True)

INK='#111A52';BLUE='#006BFF';CYAN='#00ADFA';PURPLE='#A347F5';INDIGO='#2C2DFA'
PAPER='#F4F6FB';MUTED='#5E6980';LINE='#DDE3EE';WHITE='#FFFFFF'
rgb=np.array(Image.open(SOURCE).convert('RGB'))
mask=(rgb.min(axis=2)<180).astype(np.uint8)*255
cs,_=cv2.findContours(mask,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE)
cs=sorted([a for a in cs if cv2.contourArea(a)>100],key=lambda a:cv2.boundingRect(a)[0])
assert len(cs)==7

def smooth_path(contour):
    p=contour.reshape(-1,2).astype(np.float64)
    # Subpixel smoothing suppresses antialias stair-steps without replacing the shape.
    p=(np.roll(p,2,axis=0)+2*np.roll(p,1,axis=0)+3*p+2*np.roll(p,-1,axis=0)+np.roll(p,-2,axis=0))/9
    tangent=np.roll(p,-3,axis=0)-np.roll(p,3,axis=0)
    outward=np.stack([-tangent[:,1],tangent[:,0]],axis=1)
    if cv2.contourArea(contour,oriented=True)>0:outward=-outward
    outward/=np.maximum(np.linalg.norm(outward,axis=1,keepdims=True),.001)
    # OpenCV traces pixel centres; SVG edges need the half-pixel footprint.
    p+=.5+.5*outward
    p=cv2.approxPolyDP(p.astype(np.float32),.32,True).reshape(-1,2)
    mid=(p[-1]+p[0])/2
    d=f'M{mid[0]:.3f},{mid[1]:.3f}'
    for i,a in enumerate(p):
        e=(a+p[(i+1)%len(p)])/2
        d+=f' Q{a[0]:.3f},{a[1]:.3f} {e[0]:.3f},{e[1]:.3f}'
    return d+' Z'

def contour_mask(co):
    m=np.zeros(mask.shape,np.uint8);cv2.drawContours(m,[co],-1,255,-1);return m

piece_masks=[contour_mask(co) for co in cs]
# Retain the original N ribbon boundary as its own editable shape.
chroma=rgb[:,:,2].astype(float)-rgb[:,:,0].astype(float)
rm=((chroma>95)&(rgb[:,:,2]>130)&(piece_masks[0]>0)).astype(np.uint8)*255
rm=cv2.morphologyEx(rm,cv2.MORPH_CLOSE,np.ones((3,3),np.uint8))
rcs,_=cv2.findContours(rm,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE)
rc=max(rcs,key=cv2.contourArea)
ribbon_mask=contour_mask(rc)

def gradient_fit(region,steps=12):
    inner=cv2.erode(region,np.ones((7,7),np.uint8))
    yy,xx=np.where(inner>0)
    every=max(1,len(xx)//9000);xx=xx[::every];yy=yy[::every]
    values=rgb[yy,xx].astype(float)
    best=None
    for degrees in range(0,180,3):
        a=math.radians(degrees);vx,vy=math.cos(a),math.sin(a)
        proj=xx*vx+yy*vy;lo,hi=proj.min(),proj.max();t=(proj-lo)/(hi-lo)
        stops=np.linspace(0,1,steps)
        cols=[]
        for st in stops:
            sel=np.abs(t-st)<.065
            cols.append(np.mean(values[sel],axis=0) if sel.any() else values[np.argmin(np.abs(t-st))])
        cols=np.array(cols)
        pred=np.array([np.interp(t,stops,cols[:,k]) for k in range(3)]).T
        err=float(np.mean((pred-values)**2))
        if best is None or err<best[0]:best=(err,vx,vy,lo,hi,cols)
    err,vx,vy,lo,hi,cols=best
    return {'xy':[vx*lo,vy*lo,vx*hi,vy*hi],'stops':[[float(t),'#'+''.join(f'{int(round(v)):02X}' for v in col)] for t,col in zip(np.linspace(0,1,steps),cols)],'fit_rmse':round(math.sqrt(err),3)}

names=['N-outline','E-outer','E-middle','T','Z-upper','Z-spine','Z-lower']
pieces=[]
for i,(name,co,m) in enumerate(zip(names,cs,piece_masks)):
    region=m if i else cv2.bitwise_and(m,cv2.bitwise_not(cv2.dilate(ribbon_mask,np.ones((7,7),np.uint8))))
    pieces.append({'id':name,'path':smooth_path(co),'gradient':gradient_fit(region)})
pieces.insert(1,{'id':'N-fold-ribbon','path':smooth_path(rc),'gradient':gradient_fit(ribbon_mask),'clip':'N-outline'})

# Use the higher resolution attached colour logo for all seven original silhouettes.
X0,Y0=198,109
LOGOW,LOGOH=1789,515
PAD=LOGOH*.20
TAG_BASE=Y0+LOGOH+109
ACADEMY_BASE=TAG_BASE

fonts={}
for family,source,weights in [('Sora',FD/'Sora.ttf',[400,500,600,700]),('Manrope',ROOT/'netz-mobile-prototype/assets/fonts/Manrope.ttf',[300,400,500,600])]:
    for wt in weights:
        f=instantiateVariableFont(Font(source),{'wght':wt},inplace=True);name=f'{family}{wt}'
        for rec in f['name'].names:
            if rec.nameID in [1,4,6]:rec.string=name.encode(rec.getEncoding())
            elif rec.nameID==2:rec.string='Regular'.encode(rec.getEncoding())
        path=TMP/f'{name}.ttf';f.save(path);fonts[name]=f
        pdfmetrics.registerFont(TTFont(name,str(path)))
for wt,sty in [(400,'Regular'),(500,'Medium')]:
    path=FD/f'IBMPlexMono-{sty}.ttf';name=f'Plex{wt}';fonts[name]=Font(path)
    pdfmetrics.registerFont(TTFont(name,str(path)))

def outline(txt,fname,size,tracking=0):
    f=fonts[fname];gs=f.getGlyphSet();cm=f.getBestCmap();sc=size/f['head'].unitsPerEm
    pen=SVGPathPen(gs);x=0
    for ch in txt:
        glyph=cm[ord(ch)];gs[glyph].draw(TransformPen(pen,(sc,0,0,-sc,x,0)))
        x+=f['hmtx'][glyph][0]*sc+tracking
    return pen.getCommands(),x-tracking

tag_path,tagw=outline('Pinnacle of Badminton','Manrope300',91,11.5)
academy_path,academyw=outline('ACADEMY','Sora500',106,24)

def layout(kind):
    if kind=='symbol':return (1420-PAD,Y0-PAD,568+PAD*2,LOGOH+PAD*2)
    extra=127 if kind in ['pinnacle','academy'] else 0
    return (X0-PAD,Y0-PAD,LOGOW+PAD*2,LOGOH+extra+PAD*2)

THEMES={'original':None,'navy':INK,'black':'#000000','white':WHITE,'electric-blue':BLUE,'frost':None}
def gradient_for(piece,theme):
    if theme=='frost':
        if piece['id']=='N-fold-ribbon':return {'xy':[220,200,620,540],'stops':[[0,'#FFFFFF'],[.7,'#FBFDFF'],[1,'#D9F0FA']]}
        return {'xy':[0,170,0,624],'stops':[[0,'#FFFFFF'],[.5,'#F8FCFF'],[1,'#CAEDFB']]}
    return piece['gradient']

def svg_for(kind,theme):
    bx,by,bw,bh=layout(kind);defs='';body=''
    chosen=[p for p in pieces if kind!='symbol' or p['id'].startswith('Z-')]
    for p in chosen:
        d=p['path'];pid=p['id'];solid=THEMES[theme]
        if pid=='N-fold-ribbon' and solid:continue
        if not solid:
            g=gradient_for(p,theme);xx=g['xy']
            stops=''.join(f'<stop offset="{off:.6f}" stop-color="{col}"/>' for off,col in g['stops'])
            defs+=f'<linearGradient id="g-{pid}" gradientUnits="userSpaceOnUse" x1="{xx[0]:.5f}" y1="{xx[1]:.5f}" x2="{xx[2]:.5f}" y2="{xx[3]:.5f}">{stops}</linearGradient>'
        clip=''
        if p.get('clip'):
            defs+=f'<clipPath id="n-clip"><path d="{pieces[0]["path"]}"/></clipPath>'
            clip=' clip-path="url(#n-clip)"'
        fill=solid or 'url(#g-'+pid+')'
        body+=f'<path id="{pid}" d="{d}" fill="{fill}"{clip}/>'
    if kind in ['pinnacle','academy']:
        d,w=(tag_path,tagw) if kind=='pinnacle' else (academy_path,academyw)
        tx=X0+(LOGOW-w)/2
        col=THEMES[theme] or (WHITE if theme=='frost' else INK)
        body+=f'<path id="{kind}-descriptor" d="{d}" transform="translate({tx:.5f},{TAG_BASE})" fill="{col}"/>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{bw}" height="{bh}" viewBox="{bx} {by} {bw} {bh}"><title>Net Z {kind} / {theme}</title><desc>Traced original uppercase NET Z. Native vector paths and gradients only; no embedded image. Academy and Pinnacle are separate signatures.</desc><defs>{defs}</defs><g id="net-z-{kind}">{body}</g></svg>'

def path_object(d):
    p=PDFPathObject();p.closePath=p.close
    pen=ReportLabPen(None,path=p);parse_path(d,pen);return pen.path

def draw_native(c,kind,theme,x,y,width):
    """Draw all paths in SVG coordinates, positioned from top-left PDF point."""
    bx,by,bw,bh=layout(kind);scale=width/bw
    c.saveState();c.translate(x,y);c.scale(scale,-scale);c.translate(-bx,-by)
    for p in pieces:
        if kind=='symbol' and not p['id'].startswith('Z-'):continue
        solid=THEMES[theme]
        if p['id']=='N-fold-ribbon' and solid:continue
        c.saveState()
        if p.get('clip'):c.clipPath(path_object(pieces[0]['path']),stroke=0,fill=0)
        if solid:
            c.setFillColor(HexColor(solid));c.drawPath(path_object(p['path']),stroke=0,fill=1)
        else:
            c.clipPath(path_object(p['path']),stroke=0,fill=0)
            g=gradient_for(p,theme)
            c.linearGradient(*g['xy'],[HexColor(col) for off,col in g['stops']],[off for off,col in g['stops']])
        c.restoreState()
    if kind in ['pinnacle','academy']:
        d,w=(tag_path,tagw) if kind=='pinnacle' else (academy_path,academyw)
        c.translate(X0+(LOGOW-w)/2,TAG_BASE)
        c.setFillColor(HexColor(THEMES[theme] or (WHITE if theme=='frost' else INK)))
        c.drawPath(path_object(d),stroke=0,fill=1)
    c.restoreState()
    return bh*scale

for kind,folder in [('pinnacle','02-Net-Z-Pinnacle'),('academy','03-Net-Z-Academy'),('master','04-Master-and-Symbol'),('symbol','04-Master-and-Symbol')]:
    for theme in THEMES:
        dest=OUT/folder;name=f'Net-Z-{kind}-{theme}';s=svg_for(kind,theme)
        (dest/f'{name}.svg').write_text(s,encoding='utf-8')
        (dest/f'{name}.png').write_bytes(resvg_py.svg_to_bytes(svg_string=s,width=3600))
        bx,by,bw,bh=layout(kind);pw=720;ph=pw*bh/bw
        pdf=canvas.Canvas(str(dest/f'{name}.pdf'),pagesize=(pw,ph));pdf.setTitle(name+' | native vector')
        draw_native(pdf,kind,theme,0,ph,pw);pdf.save()

# A limited-glyph font from the original traced silhouettes, not a claimed full alphabet.
glyphorder=['.notdef','space','N','E','T','Z','signature']
fb=FontBuilder(2048,isTTF=True);fb.setupGlyphOrder(glyphorder)
glyphs={};metrics={}
groups={'N':([pieces[0]],198,491),'E':([pieces[2],pieces[3]],689,399),'T':([pieces[4]],1088,333),'Z':(pieces[5:],1421,566),'signature':([p for p in pieces if p['id']!='N-fold-ribbon'],198,1789)}
for name in glyphorder:
    pen=TTGlyphPen(None)
    if name in groups:
        chosen,start,adv=groups[name]
        qpen=Cu2QuPen(TransformPen(pen,(2.0,0,0,-2.0,-start*2,1248)),max_err=.5,reverse_direction=True)
        for p in chosen:parse_path(p['path'],qpen)
        metrics[name]=(adv*2,0)
    else:metrics[name]=(350,0)
    glyphs[name]=pen.glyph()
fb.setupCharacterMap({32:'space',78:'N',69:'E',84:'T',90:'Z',0xE000:'signature'})
fb.setupGlyf(glyphs);fb.setupHorizontalMetrics(metrics);fb.setupHorizontalHeader(ascent=1500,descent=-300)
fb.setupNameTable({'familyName':'Net Z Signature','styleName':'Regular','uniqueFontIdentifier':'NetZSignature-2026-11-13','fullName':'Net Z Signature Regular','psName':'NetZSignature-Regular','version':'Version 1.0'})
fb.setupOS2(sTypoAscender=1500,sTypoDescender=-300,usWinAscent=1500,usWinDescent=300);fb.setupPost();fb.setupMaxp()
(OUT/'05-Fonts/Net-Z-Signature').mkdir(exist_ok=True)
fb.save(OUT/'05-Fonts/Net-Z-Signature/Net-Z-Signature-Regular.ttf')
for family,files in [('Sora',[(FD/'Sora.ttf','Sora-Variable.ttf'),(FD/'Sora-OFL.txt','OFL.txt')]),('Manrope',[(ROOT/'netz-mobile-prototype/assets/fonts/Manrope.ttf','Manrope-Variable.ttf'),(ROOT/'netz-mobile-prototype/assets/fonts/OFL.txt','OFL.txt')]),('IBM-Plex-Mono',[(FD/'IBMPlexMono-Regular.ttf','IBMPlexMono-Regular.ttf'),(FD/'IBMPlexMono-Medium.ttf','IBMPlexMono-Medium.ttf'),(FD/'IBMPlexMono-OFL.txt','OFL.txt')])]:
    dest=OUT/'05-Fonts'/family;dest.mkdir(exist_ok=True)
    for a,b in files:shutil.copy2(a,dest/b)

manifest={'source_sha256':hashlib.sha256(SOURCE.read_bytes()).hexdigest(),'source_dimensions':[2172,724],'method':'Smoothed contour trace; source-fitted native linear gradients; no image embedding','pieces':pieces,'geometry':{'art_bounds':[X0,Y0,LOGOW,LOGOH],'clear_space':PAD,'tagline_baseline':TAG_BASE},'tagline':{'font':'Manrope Light 300','size':91,'tracking':11.5,'case':'Pinnacle of Badminton'},'academy':{'font':'Sora Medium 500','size':106,'tracking':24,'case':'ACADEMY'}}
(OUT/'06-Editable-Source/trace-master.json').write_text(json.dumps(manifest,indent=2),encoding='utf-8')

# Review the reconstruction alongside the supplied geometry, outside the deliverable kit.
sv=svg_for('master','original')
render=Image.open(io.BytesIO(resvg_py.svg_to_bytes(svg_string=sv,width=1995))).convert('RGBA')
bg=Image.new('RGBA',render.size,'white');bg.alpha_composite(render)
bg.convert('RGB').save(TMP/'vector-master-review.png')
print('Vector assets ready:',OUT,flush=True)

# The guide is also native vector: every displayed logo is drawn from the same paths.
W,H=1100,780
guide=OUT/'01-Guide/Net-Z-Complete-Logo-Guide.pdf'
c=canvas.Canvas(str(guide),pagesize=(W,H));c.setTitle('Net Z | Original Form | Complete Vector Logo Guide');c.setAuthor('Net Z')

def rect(x,y,w,h,col=WHITE,r=0,border=None):
    c.setFillColor(HexColor(col));c.setStrokeColor(HexColor(border or col))
    if r:c.roundRect(x,H-y-h,w,h,r,fill=1,stroke=bool(border))
    else:c.rect(x,H-y-h,w,h,fill=1,stroke=bool(border))

def text(t,x,y,size=14,font='Manrope400',col=INK,tracking=0):
    c.saveState();o=c.beginText(x,H-y-size*.8);o.setFont(font,size);o.setFillColor(HexColor(col));o.setCharSpace(tracking);o.textOut(t);c.drawText(o);c.restoreState()

def para(t,x,y,width=430,size=14,font='Manrope400',col=MUTED,leading=23):
    lines=[]
    for part in t.split('\n'):
        cur=''
        for word in part.split():
            nxt=(cur+' '+word).strip()
            if cur and pdfmetrics.stringWidth(nxt,font,size)>width:lines.append(cur);cur=word
            else:cur=nxt
        if cur:lines.append(cur)
    for i,l in enumerate(lines):text(l,x,y+leading*i,size,font,col)
    return y+len(lines)*leading

def line(x,y,x2,y2,col=LINE,dash=None):
    c.saveState();c.setStrokeColor(HexColor(col));c.setLineWidth(.75);c.setDash(dash or []);c.line(x,H-y,x2,H-y2);c.restoreState()

def logo(kind,x,y,width,theme='original'):
    return draw_native(c,kind,theme,x,H-y,width)

def label(t,x,y,col=MUTED):text(t,x,y,10,'Plex500',col)

def start(n,title,sub='',dark=False):
    rect(0,0,W,H,INK if dark else WHITE)
    label('NET Z / LOGO STANDARDS',56,34,'#B8C8EA' if dark else MUTED)
    label(f'{n:02d} / 14',969,34,'#B8C8EA' if dark else MUTED)
    text(title,56,91,35,'Sora600',WHITE if dark else INK)
    if sub:para(sub,56,146,972,14,col='#B8C8EA' if dark else MUTED)

def finish(dark=False):
    line(56,724,1044,724,'#3D4874' if dark else LINE)
    label('ORIGINAL FORM / VECTOR EDITION',56,745,'#B8C8EA' if dark else MUTED)
    label('13 NOV 2026 / V3.0',929,745,'#B8C8EA' if dark else MUTED)
    c.showPage()

def note(num,title,body,x,y,w=285):
    label(num,x,y,BLUE);text(title,x,y+27,18,'Sora600');para(body,x,y+61,w,14)

# 01
start(1,'Original form. Two signatures.','A complete logo-only identity guide for Net Z and Net Z Academy.')
for x,kind,lab in [(56,'pinnacle','01 / PINNACLE OF BADMINTON'),(562,'academy','02 / ACADEMY')]:
    rect(x,218,482,316,PAPER,18)
    label(lab,x+26,243)
    logo(kind,x+16,303,450)
text('Your uppercase NET Z, rebuilt as vector artwork.',56,576,23,'Sora500')
para('The original letter shapes, folded N and three-piece Z define the identity. Each signature has one descriptor only. No Academy-plus-tagline logo is included.',56,622,921,16,leading=26)
finish()

# 02
start(2,'Keep the original character.','The lettering is custom artwork. It is not replaced by Sora, Manrope or another standard font.')
logo('master',149,218,802)
line(56,545,1044,545)
note('01 / NET','The folded N','Preserve the original ribbon shape, rounded corners and independent E crossbar.',56,573)
note('02 / Z','The original symbol','Keep the three source pieces in their original positions and proportions.',398,573)
note('03 / VECTOR','Editable paths','Contours and gradients are rebuilt as native vectors. No logo photograph is embedded.',740,573)
finish()

# 03
start(3,'Net Z / Pinnacle of Badminton','The master brand signature. Use this complete lockup for general brand communication.')
logo('pinnacle',145,216,810)
line(56,575,1044,575)
text('One logo. One promise.',56,605,21,'Sora600')
para('Pinnacle of Badminton sits below the original NET Z, centred on the full artwork. Its light, open spacing follows the supplied blue reference. Use the supplied outline file; do not retype the line.',56,645,930,14,leading=22)
finish()

# 04
start(4,'Net Z Academy','A distinct training identity. Academy replaces the tagline; the two descriptors are never combined.')
logo('academy',145,211,810)
line(56,575,1044,575)
text('A clear academy descriptor.',56,605,21,'Sora600')
para('ACADEMY is set in Sora Medium with deliberate tracking. Keep it centred below NET Z. The master lettering and Z symbol stay identical to the Pinnacle signature.',56,645,930,14,leading=22)
finish()

# 05
start(5,'Proportion and breathing room.','H is the visible height of the Z. Clear space is at least 0.20H on every side of the complete signature.')
lx,ly,lw=200,226,700
logo('pinnacle',lx,ly,lw)
bx,by,bw,bh=layout('pinnacle');sc=lw/bw;pad=PAD*sc;ah=LOGOH*sc
for xx in [lx,lx+pad,lx+lw-pad,lx+lw]:line(xx,ly-14,xx,ly+bh*sc+14,LINE,[3,3])
for yy in [ly,ly+pad,ly+pad+ah,ly+bh*sc-pad,ly+bh*sc]:line(lx-18,yy,lx+lw+18,yy,LINE,[3,3])
label('0.20H',lx-77,ly+5);label('H',lx+lw+32,ly+pad+ah*.5,BLUE)
line(lx+lw+20,ly+pad,lx+lw+20,ly+pad+ah,BLUE)
line(56,569,1044,569)
note('ARTWORK','Fixed geometry','Do not adjust the NET-to-Z relationship or the spacing between the Z pieces.',56,596)
note('DESCRIPTOR','Fixed alignment','Both descriptors share a centre and baseline. Scale the complete lockup together.',398,596)
note('EXPORTS','Space included','The exported canvases already contain the required clear space.',740,596)
finish()

# 06
start(6,'The original colour language.','Deep navy lettering, an electric-blue N ribbon and the blue-to-violet Z.')
palette=[('Deep navy',INK),('Electric blue',BLUE),('Indigo',INDIGO),('Cyan',CYAN),('Violet',PURPLE),('White',WHITE)]
for i,(name,hx) in enumerate(palette):
    xx=56+i*167
    rect(xx,219,153,188,hx,12,LINE if hx==WHITE else None)
    text(name,xx,432,15,'Sora500');text(hx,xx,463,14,'Plex400')
    rgbv=tuple(int(hx[j:j+2],16) for j in (1,3,5))
    text('/'.join(map(str,rgbv)),xx,492,11,'Plex400',MUTED)
line(56,541,1044,541)
note('01','Use the master gradient','The supplied original-colour file contains source-fitted gradients for each piece. Do not rebuild them from swatches.',56,570)
note('02','RGB colour references','These solid swatches support the logo palette. They are not a claim that the original contains only six colours.',398,570)
note('03','Print with a proof','Convert using the printer\'s ICC profile. Approve a physical proof; no universal CMYK or Pantone match is specified.',740,570)
finish()

# 07
start(7,'Six controlled colour options.','All options keep the original silhouette. Colour choices are alternatives, not different logo designs.')
opts=[('original',PAPER,'01 / ORIGINAL GRADIENT'),('frost',BLUE,'02 / FROST ON BLUE'),('navy',PAPER,'03 / DEEP NAVY'),('black',WHITE,'04 / BLACK'),('white',INK,'05 / WHITE'),('electric-blue',PAPER,'06 / ELECTRIC BLUE')]
for i,(theme,bg,lab) in enumerate(opts):
    xx=56+(i%3)*337;yy=215+(i//3)*232
    rect(xx,yy,314,210,bg,14,LINE if bg==WHITE else None)
    logo('pinnacle',xx+17,yy+35,280,theme)
    label(lab,xx+20,yy+178,WHITE if bg in [BLUE,INK] else MUTED)
finish()

# 08
start(8,'A disciplined font system.','The logo stays custom. Three supporting typefaces create hierarchy around it.')
rows=[('CUSTOM LOGO','Net Z Signature','Traced NET + Z only','Original outlines; one-colour font convenience.','Sora600'),('PRIMARY / 01','Sora','Confident headings','Academy descriptor; brand headlines and titles.','Sora600'),('SECONDARY / 02','Manrope','Clear, open reading','Pinnacle tagline; descriptions and longer copy.','Manrope500'),('TERTIARY / 03','IBM Plex Mono','Precise details','Numbers, short labels, specifications and file names.','Plex500')]
for i,(lab,fam,role,desc,ff) in enumerate(rows):
    yy=216+i*119
    line(56,yy-13,1044,yy-13)
    label(lab,56,yy+4,BLUE);text(fam,267,yy,28,ff)
    text(role,680,yy+2,16,'Sora500');para(desc,680,yy+34,360,13,leading=20)
text('Fonts and licences are included. None of the supporting fonts claims to be the source NET font.',56,698,12,'Manrope400',MUTED)
finish()

# 09
start(9,'Primary / Sora','Structured, geometric and confident. Reserve it for the strongest level of information.')
text('Sora',56,215,92,'Sora600')
text('Aa Bb Cc Dd Ee',59,335,38,'Sora500')
text('0123456789',59,399,38,'Sora500')
rect(614,211,430,327,PAPER,16)
label('ACADEMY DESCRIPTOR',641,239)
text('A C A D E M Y',641,290,29,'Sora500')
para('Medium 500 / uppercase\n106 artwork units / 24 units tracking\nCentred below the original NET Z',641,362,370,14,leading=28)
line(56,570,1044,570)
text('Recommended hierarchy',56,602,20,'Sora600')
para('Headlines: Sora SemiBold 600. Short titles: Sora Medium 500. Academy descriptor: the supplied fixed outline. Use regular sentence case in normal copy.',56,643,940,15,leading=24)
finish()

# 10
start(10,'Secondary / Manrope','A calm, readable counterpart to the original expressive wordmark.')
text('Manrope',56,216,84,'Manrope500')
text('Pinnacle of Badminton',58,331,35,'Manrope300')
para('Light where the logo needs air. Regular for reading. Medium for emphasis.',58,397,465,22,'Manrope400',INK,32)
rect(614,211,430,327,PAPER,16)
label('TAGLINE DESCRIPTOR',641,239)
text('Light 300',641,286,31,'Manrope300')
para('91 artwork units / 11.5 units tracking\nTitle case: Pinnacle of Badminton\nCentred below the original NET Z',641,362,370,14,leading=28)
line(56,570,1044,570)
text('Keep the tagline intact.',56,602,20,'Sora600')
para('The reference uses lowercase badminton. This delivery follows the requested title-case wording. The original tagline font is not identified; the new descriptor uses Manrope Light. The NET Z artwork itself is traced from the supplied source.',56,643,940,14,leading=22)
finish()

# 11
start(11,'Tertiary / IBM Plex Mono','Use for supporting numbers and short technical details, with a quieter visual presence.')
text('IBM Plex Mono',56,216,48,'Plex500')
text('01 02 03 / 09:30',58,300,34,'Plex400')
text('ABCDEFGHIJKLMNOPQRSTUVWXYZ',58,362,23,'Plex400')
text('abcdefghijklmnopqrstuvwxyz',58,405,23,'Plex400')
rect(56,484,988,190,PAPER,16)
label('CUSTOM LOGO FONT / NET Z SIGNATURE',82,510,BLUE)
para('The extra Net Z Signature font contains N, E, T, Z and a complete-logo glyph. Type NETZ with zero tracking to reproduce the original spacing in one colour. U+E000 inserts the whole mark. This is a limited logo font, not a full alphabet.',82,548,920,15,leading=25)
text('For the original gradients and production artwork, use SVG or PDF instead of the font.',82,641,13,'Manrope500')
finish()

# 12
start(12,'Scale down with care.','Working minimums refer to the whole export width, including its built-in clear space.')
for xx,lab in [(56,'SIGNATURE'),(453,'PREVIEW'),(770,'DIGITAL'),(923,'PRINT')]:label(lab,xx,215)
for i,(name,kind,dig,pr) in enumerate([('Pinnacle of Badminton','pinnacle','320 px','60 mm'),('Academy','academy','260 px','48 mm'),('Master wordmark','master','160 px','30 mm'),('Z symbol','symbol','32 px','8 mm')]):
    yy=264+i*88;line(56,yy-17,1044,yy-17)
    text(name,56,yy+12,17,'Sora500')
    logo(kind,455 if kind!='symbol' else 510,yy-7,194 if kind!='symbol' else 62)
    text(dig,770,yy+14,17,'Plex500');text(pr,923,yy+14,17,'Plex500')
line(56,612,1044,612)
para('Below the minimum, use the master wordmark without a descriptor or the Z symbol in an established brand context. For embroidery, engraving or textured materials, use a one-colour file and approve a production sample.',56,642,950,14,leading=23)
finish()

# 13
start(13,'Protect the logo.','Keep the original form consistent across both separate identities.')
rules=[('01','Do not replace NET.','No substitute typeface, title-case Net or relettered wordmark.'),('02','Do not combine descriptors.','Academy and Pinnacle of Badminton must remain separate logos.'),('03','Do not alter the geometry.','No stretching, rotation, tighter gaps or independently moved Z pieces.'),('04','Do not add effects.','Avoid new shadows, outlines, bevels, glows or extra symbols.'),('05','Do not lose the background contrast.','Use original colour on light surfaces; white or frost on deep blue/navy.'),('06','Do not retype the descriptors.','Use the fixed logo files. Supporting fonts are for other brand copy.')]
for i,(num,title,body) in enumerate(rules):
    xx=56+(i%2)*506;yy=222+(i//2)*157
    label(num,xx,yy,BLUE);text(title,xx+40,yy,18,'Sora600');para(body,xx+40,yy+39,420,14,leading=23)
finish()

# 14
start(14,'A complete, editable handoff.','Organised folders for both separate logos, the shared master, colour options and typography.')
items=[('01','GUIDE','This 14-page PDF and an at-a-glance preview.'),('02','NET Z / PINNACLE','Six colour options, each in native SVG, vector PDF and transparent PNG.'),('03','NET Z ACADEMY','The separate Academy logo, with the same six colour options and formats.'),('04','MASTER + Z SYMBOL','Descriptor-free master and symbol, supplied in all six colour options.'),('05','FONTS','Sora, Manrope, IBM Plex Mono and the custom limited Net Z Signature font.'),('06','EDITABLE SOURCE','Layered SVG paths, trace data and notes for the next designer.')]
for i,(num,title,body) in enumerate(items):
    yy=213+i*65
    label(num,56,yy+2,BLUE);label(title,100,yy+2);text(body,352,yy,13,'Manrope400',MUTED)
rect(56,616,988,82,PAPER,12)
para('Fidelity note: the geometry is traced from your source artwork. Gradients are reconstructed from sampled colours. This is a native-vector restoration, not a pixel-identical copy of the raster or a recovered original design file. No bitmap is embedded in the logo SVGs or PDFs.',76,635,945,12,leading=19)
finish();c.save()

font_note='''Net Z Signature - custom limited logo font
Created from the supplied original NET Z silhouette. No standard font is claimed as the source.
Characters: N, E, T, Z, space; U+E000 is the complete original wordmark.
Type NETZ with zero tracking and no synthetic bold/italic. The built-in advances reproduce the source spacing, including the separation before the Z.
This technical character sequence does not change ordinary visible spelling: Net Z.
The font is monochrome; it cannot reproduce the original multi-colour gradient. Use the supplied SVG/PDF for the definitive colour logo.
This is not a complete alphabet and is not suitable for body text. No missing letters were invented.
Prepared for the brand owner's use. Rights in the supplied logo remain with its owner; this does not grant third parties a licence to use the brand.
'''
(OUT/'05-Fonts/Net-Z-Signature/READ-ME.txt').write_text(font_note,encoding='utf-8')
readme='''# Net Z - native vector logo brand kit / V3

The latest request is fulfilled with traced uppercase NET Z artwork, not a substitute font and not a raster image inside SVG. Academy and Pinnacle of Badminton are two separate logos. There is no combined Academy + tagline version.

## Start here
Open 01-Guide/Net-Z-Complete-Logo-Guide.pdf. Choose 02-Net-Z-Pinnacle or 03-Net-Z-Academy, then select a colour option.

## Formats
- SVG: native editable paths, named pieces and native gradients. No embedded or linked raster image; all descriptors outlined.
- PDF: native paths and gradient shadings, no raster logo. Suitable for placement and print preparation.
- PNG: transparent 3600 px-wide convenience render of the vector artwork.

Six colour options: original (reconstructed source gradients), frost (white-to-ice on a dark background), navy, black, white, electric-blue. Background colours shown in the guide are not baked into the logo exports. White/frost files may look blank on white backgrounds.

04-Master-and-Symbol contains the shared descriptor-free master and the Z symbol. Total: 24 SVG, 24 standalone vector PDF, 24 PNG. All canvases include 0.20H clear space, where H is the Z height.

## Fonts
- Logo lettering: the actual source contours. Optional Net Z Signature TTF is limited to NETZ and U+E000, with no invented alphabet. One colour only; see its READ-ME.
- Primary: Sora Medium/SemiBold, including the Academy descriptor.
- Secondary: Manrope Light for the tagline, Regular/Medium for supporting copy.
- Third: IBM Plex Mono Regular/Medium for short labels, numbers and specifications.
Supporting font files and SIL Open Font licences are bundled.

## Geometry and fidelity
The large attached colour image is the authority for the 7 exterior contours, original proportions, spacing and N fold boundary. The blue attached reference informs tagline position/tracking and the frost colour option. The source NET font and the blue-reference tagline font are unknown. The delivered tagline is Manrope Light, title case Pinnacle of Badminton as requested. The Academy line is Sora Medium, uppercase.
Silhouette outlines are closely traced with subpixel smoothing. Gradients are fitted from source colours and remain editable. Raster noise and fine original shading are not preserved pixel-for-pixel. This is a native-vector restoration, not a claim to have recovered the creator's original vector master. No provided source image is embedded in the deliverable logos or guide.
Minimum export widths: Pinnacle 320px/60mm; Academy 260px/48mm; master 160px/30mm; symbol 32px/8mm. Use one-colour artwork for small physical production and approve a sample. Colour masters are sRGB; convert with the printer's actual profile and approve a proof.

## Source editing
Each SVG names the original N, N ribbon, E outer/crossbar, T and three Z pieces. The descriptor is a separate outlined path. 06-Editable-Source/trace-master.json records contour paths, gradients and typography measurements. The editable source of each logo is the SVG itself. No live app or website asset was changed.
'''
(OUT/'START-HERE.md').write_text(readme,encoding='utf-8')

# Render the PDF itself, then create a preview without raster source artwork.
doc=fitz.open(guide)
for i,page in enumerate(doc):page.get_pixmap(matrix=fitz.Matrix(1.2,1.2),alpha=False).save(TMP/f'guide-{i+1:02d}.png')
shutil.copy2(TMP/'guide-01.png',OUT/'01-Guide/Net-Z-Logo-Preview.png')
sheet=Image.new('RGB',(1100,390*7),'#DFE5EF')
for i in range(len(doc)):
    im=Image.open(TMP/f'guide-{i+1:02d}.png');im.thumbnail((550,390));sheet.paste(im,((i%2)*550,(i//2)*390))
sheet.save(TMP/'contact-sheet.jpg',quality=92)

# Validate vector-only delivery and source silhouette overlap in the original frame.
plain=svg_for('master','black').replace(f'viewBox="{layout("master")[0]} {layout("master")[1]} {layout("master")[2]} {layout("master")[3]}"','viewBox="0 0 2172 724"').replace('width="1995.0" height="721.0"','width="2172" height="724"')
r=Image.open(io.BytesIO(resvg_py.svg_to_bytes(svg_string=plain,width=2172,height=724)))
traced=np.array(r)[:,:,3]>127;original=mask>0
iou=float(np.sum(traced&original)/np.sum(traced|original))
validation={'source_silhouette_intersection_over_union':round(iou,6),'svg_files':24,'standalone_pdf_files':24,'transparent_png_files':24,'guide_pages':len(doc),'embedded_images_in_vector_files':0,'note':'Silhouette overlap measures exterior geometry only, not gradient or descriptor equality.'}
assert iou>.99,iou
for file in OUT.rglob('*.svg'):
    xml=file.read_text();assert '<image' not in xml and 'data:image' not in xml and '<text' not in xml
for file in OUT.rglob('*.pdf'):
    pd=fitz.open(file);assert all(not page.get_images(full=True) for page in pd),file
for page in doc:
    for block in page.get_text('dict')['blocks']:
        for li in block.get('lines',[]):
            for sp in li['spans']:
                x0,y0,x1,y1=sp['bbox'];assert x0>=52 and x1<=1048 and 0<=y0<y1<=780,(page.number,sp)
(OUT/'06-Editable-Source/validation.json').write_text(json.dumps(validation,indent=2))
archive=OUT.with_suffix('.zip')
with zipfile.ZipFile(archive,'w',zipfile.ZIP_DEFLATED) as z:
    for f in sorted(OUT.rglob('*')):
        if f.is_file():z.write(f,Path(OUT.name)/f.relative_to(OUT))
print(json.dumps({'guide':str(guide),'kit':str(archive),'validation':validation},indent=2),flush=True)
