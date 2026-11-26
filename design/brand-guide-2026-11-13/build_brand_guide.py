"""Build the proposed Net Z logo family and its review guide from local assets."""
from pathlib import Path
import io, json, math, shutil, zipfile
import cv2
import numpy as np
from PIL import Image, ImageDraw
import fitz
import resvg_py
from fontTools.ttLib import TTFont as Font
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from reportlab.pdfgen import canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor, Color
from reportlab.lib.utils import ImageReader

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'output' / 'net-z-logo-brand-guide'
TMP = ROOT / 'tmp' / 'pdfs' / 'net-z-brand-guide'
for p in [OUT, TMP, OUT/'SVG', OUT/'PNG', OUT/'fonts', OUT/'originals']:
    p.mkdir(parents=True, exist_ok=True)
INK='#111A45'; BLUE='#168BFF'; INDIGO='#3436FF'; VIOLET='#9A52EE'
WHITE='#FFFFFF'; PAPER='#F5F6FA'; MUTED='#65708A'; LINE='#DFE3EF'
FONT_SOURCE=ROOT/'netz-mobile-prototype/assets/fonts/Manrope.ttf'
fonts={}
for weight in [400,500,600,700,800]:
    f=instantiateVariableFont(Font(FONT_SOURCE), {'wght':weight}, inplace=True)
    for name_id,value in [(1,f'Manrope Guide {weight}'),(2,'Regular'),(4,f'Manrope Guide {weight}'),(6,f'ManropeGuide-{weight}')]:
        for record in f['name'].names:
            if record.nameID==name_id:
                record.string=value.encode(record.getEncoding())
    fp=TMP/f'Manrope-{weight}.ttf'; f.save(fp)
    fonts[weight]=f
    pdfmetrics.registerFont(TTFont(f'M{weight}',str(fp)))
shutil.copy2(FONT_SOURCE,OUT/'fonts/Manrope.ttf')
shutil.copy2(FONT_SOURCE.parent/'OFL.txt', OUT/'fonts/OFL.txt')
for name in ['logo.png','net-z-original-wordmark.png']:
    shutil.copy2(ROOT/'netz-mobile-prototype/assets'/name,OUT/'originals'/name)

# A smooth production tracing of the supplied transparent Z silhouette.
# It is explicitly labelled as a reconstruction, not the unchanged source artwork.
src=Image.open(ROOT/'netz-mobile-prototype/assets/logo.png')
alpha=np.array(src)[:,:,3]
contours,_=cv2.findContours((alpha>127).astype('uint8')*255,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_SIMPLE)
contours=sorted([c for c in contours if cv2.contourArea(c)>100],key=lambda c:cv2.boundingRect(c)[0])
assert len(contours)==3
symbol_paths=[]
for contour in contours:
    pts=cv2.approxPolyDP(contour,0.45,True).reshape(-1,2).astype(float)
    mid=(pts[-1]+pts[0])/2
    d=f'M{mid[0]:.3f},{mid[1]:.3f}'
    for i,p in enumerate(pts):
        end=(p+pts[(i+1)%len(pts)])/2
        d+=f' Q{p[0]:.3f},{p[1]:.3f} {end[0]:.3f},{end[1]:.3f}'
    symbol_paths.append(d+' Z')

def outlined(text,size,weight,x=0,baseline=0,tracking=0):
    f=fonts[weight]; gs=f.getGlyphSet(); cm=f.getBestCmap(); scale=size/f['head'].unitsPerEm
    pen=SVGPathPen(gs); cursor=x
    for ch in text:
        name=cm[ord(ch)]
        gs[name].draw(TransformPen(pen,(scale,0,0,-scale,cursor,baseline)))
        cursor+=f['hmtx'][name][0]*scale+tracking
    return pen.getCommands(),cursor-x-(tracking if text else 0)

def text_width(text,size,weight,tracking=0):
    return outlined(text,size,weight,tracking=tracking)[1]

NET_SIZE=260
_,NET_W=outlined('Net',NET_SIZE,800)
CAP=NET_SIZE*fonts[800]['OS/2'].sCapHeight/fonts[800]['head'].unitsPerEm
SYMBOL_H=CAP*1.04; SYMBOL_W=277/267*SYMBOL_H
GAP=CAP*.20
CORE_W=NET_W+GAP+SYMBOL_W
CORE_H=SYMBOL_H
PAD=CAP*.25

def make_svg(kind='tagline',theme='colour'):
    colour=theme=='colour'; fill=WHITE if theme=='white' else (INK if theme=='colour' else '#000000')
    if kind=='symbol':
        width=277; height=267; inner=''
        for i,d in enumerate(symbol_paths):
            inner+=f'<path d="{d}" fill="url(#g{i})"/>' if colour else f'<path d="{d}" fill="{fill}"/>'
        pad=267*.25
    else:
        width=CORE_W; height=CORE_H
        net,_=outlined('Net',NET_SIZE,800,0,CAP+(SYMBOL_H-CAP)/2)
        inner=f'<path d="{net}" fill="{fill}"/>'
        inner+=f'<g transform="translate({NET_W+GAP},0) scale({SYMBOL_H/267})">'
        for i,d in enumerate(symbol_paths):
            inner+=f'<path d="{d}" fill="url(#g{i})"/>' if colour else f'<path d="{d}" fill="{fill}"/>'
        inner+='</g>'
        if kind in ['academy','academy-tagline']:
            sz=45; tr=11
            tw=text_width('ACADEMY',sz,700,tr)
            d,_=outlined('ACADEMY',sz,700,(CORE_W-tw)/2,CORE_H+70,tr)
            inner+=f'<path d="{d}" fill="{fill}"/>'
            height=CORE_H+70
        if kind in ['tagline','academy-tagline']:
            sz=30; tr=.6
            tw=text_width('Pinnacle of Badminton',sz,500,tr)
            baseline=CORE_H+64 if kind=='tagline' else CORE_H+122
            d,_=outlined('Pinnacle of Badminton',sz,500,(CORE_W-tw)/2,baseline,tr)
            inner+=f'<path d="{d}" fill="{fill}"/>'
            height=baseline
        pad=PAD
    gradients=''
    for i,(x1,y1,x2,y2) in enumerate([(100,15,5,124),(145,0,120,267),(250,140,157,232)]):
        gradients+=f'<linearGradient id="g{i}" gradientUnits="userSpaceOnUse" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}"><stop offset="0" stop-color="{VIOLET}"/><stop offset=".46" stop-color="{INDIGO}"/><stop offset="1" stop-color="{BLUE}"/></linearGradient>'
    svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="{width+2*pad:.3f}" height="{height+2*pad:.3f}" viewBox="{-pad:.3f} {-pad:.3f} {width+2*pad:.3f} {height+2*pad:.3f}"><title>Net Z {kind} - {theme}</title><desc>Proposed logo family. Outlined Manrope lettering. Reconstructed vector of original Z silhouette.</desc><defs>{gradients}</defs>{inner}</svg>'
    return svg,(width+2*pad,height+2*pad)

assets={}
for kind in ['primary','tagline','academy','academy-tagline','symbol']:
    for theme in ['colour','black','white']:
        name=f'net-z-{kind}-{theme}'
        svg,dims=make_svg(kind,theme)
        (OUT/'SVG'/f'{name}.svg').write_text(svg,encoding='utf-8')
        (OUT/'PNG'/f'{name}.png').write_bytes(resvg_py.svg_to_bytes(svg_string=svg,width=3000))
        assets[(kind,theme)]=(str(OUT/'PNG'/f'{name}.png'),dims)

W,H=960,680
pdf=OUT/'Net-Z-Logo-Brand-Guide.pdf'
c=canvas.Canvas(str(pdf),pagesize=(W,H))
c.setTitle('Net Z | Logo Brand Guide | Net Z Academy')
c.setAuthor('Net Z')

def rect(x,y,w,h,col,r=0,stroke=None):
    c.setFillColor(HexColor(col))
    c.setStrokeColor(HexColor(stroke or col))
    if r:c.roundRect(x,H-y-h,w,h,r,fill=1,stroke=bool(stroke))
    else:c.rect(x,H-y-h,w,h,fill=1,stroke=bool(stroke))

def text(t,x,y,size=14,weight=400,col=INK):
    ob=c.beginText(x,H-y-size*.8);ob.setFont(f'M{weight}',size);ob.setFillColor(HexColor(col));ob.setCharSpace(0);ob.textOut(t);c.drawText(ob)

def tracked(t,x,y,size=11,spacing=2,col=MUTED,weight=700):
    c.saveState()
    ob=c.beginText(x,H-y-size*.8);ob.setFont(f'M{weight}',size);ob.setFillColor(HexColor(col));ob.setCharSpace(spacing);ob.textOut(t);c.drawText(ob)
    c.restoreState()

def para(t,x,y,width=370,size=14,col=MUTED,leading=22,weight=400):
    lines=[];line=''
    for word in t.split():
        trial=(line+' '+word).strip()
        if pdfmetrics.stringWidth(trial,f'M{weight}',size)>width and line:lines.append(line);line=word
        else:line=trial
    if line:lines.append(line)
    for i,l in enumerate(lines):text(l,x,y+i*leading,size,weight,col)
    return y+len(lines)*leading

def line(x,y,x2,y2,col=LINE,dash=None):
    c.setStrokeColor(HexColor(col));c.setLineWidth(.7);c.setDash(dash or [])
    c.line(x,H-y,x2,H-y2);c.setDash([])

def logo(kind,x,y,width,theme='colour'):
    path,dims=assets[(kind,theme)];height=width*dims[1]/dims[0]
    c.drawImage(path,x,H-y-height,width=width,height=height,mask='auto')
    return height

def header(n,title,subtitle=None,dark=False):
    rect(0,0,W,H,INK if dark else WHITE)
    tracked('NET Z  /  LOGO IDENTITY',48,32,10,1.7, '#BCC8EB' if dark else MUTED)
    text(f'{n:02d} / 10',854,32,11,500,'#BCC8EB' if dark else MUTED)
    text(title,48,78,34,700,WHITE if dark else INK)
    if subtitle:para(subtitle,48,128,820,13,'#BCC8EB' if dark else MUTED,20)

def footer(n,dark=False):
    co='#54618B' if dark else LINE;line(48,628,912,628,co)
    text('Net Z  /  Pinnacle of Badminton',48,646,10,500,'#BCC8EB' if dark else MUTED)
    text('Logo proposal  /  13 November 2026',701,646,10,500,'#BCC8EB' if dark else MUTED)
    c.showPage()

# 01. Cover: two deliberately equal identities, no mockups or unrelated collateral.
header(1,'One identity. Two signatures.','A focused logo system for Net Z and Net Z Academy.')
rect(48,196,420,326,PAPER,20);rect(484,196,428,326,PAPER,20)
logo('tagline',80,270,356)
logo('academy',521,251,354)
tracked('MASTER BRAND',76,220,10,1.5)
tracked('ACADEMY',512,220,10,1.5)
text('Net Z',76,470,18,700);text('Net Z Academy',512,470,18,700)
para('Original Z character. Refined Manrope lettering. A clear family resemblance.',48,557,720,17,INK,26)
footer(1)

# 02. Master logo.
header(2,'The master signature.','The preferred expression: Net Z with the tagline Pinnacle of Badminton.')
logo('tagline',208,192,544)
line(48,460,912,460)
for x,ttl,body in [(48,'01  Name','Always write Net Z with a space. The Z symbol is the final letter of the logo.'),(350,'02  Lettering','Manrope ExtraBold brings a confident, open and contemporary voice to the word Net.'),(652,'03  Tagline','Use Pinnacle of Badminton in title case. Keep it centred below the complete wordmark.')]:
    text(ttl,x,492,15,700);para(body,x,526,252,13,leading=21)
footer(2)

# 03. Academy family.
header(3,'An academy with the same DNA.','The same wordmark, with a disciplined descriptor that makes the training identity clear.')
rect(48,188,420,290,PAPER,18);rect(484,188,428,290,PAPER,18)
logo('academy',83,218,350);logo('academy-tagline',530,210,336)
text('Preferred academy logo',72,495,17,700)
para('Use for academy communications, coaching material and training apparel.',72,526,362,13,leading=21)
text('Academy + brand tagline',508,495,17,700)
para('Use where the brand promise matters and there is enough room for three readable lines.',508,526,362,13,leading=21)
footer(3)

# 04. Typography.
header(4,'Typography with purpose.','One family, three jobs. Keep the logo lettering distinct from everyday brand copy.')
text('Manrope',48,199,72,800)
text('Aa Bb Cc  0123456789',50,294,28,500)
para('Geometric clarity, generous counters and strong weight. A precise match for the rounded energy of the Z symbol.',48,354,398,16,leading=25)
rect(504,190,408,390,PAPER,16)
for y,label,sample,wt,desc in [(218,'WORDMARK / 800','Net',800,'ExtraBold; supplied as outlined artwork.'),(338,'DESCRIPTOR / 700','ACADEMY',700,'Bold; 11 units tracking at 45 units type.'),(458,'TAGLINE / 500','Pinnacle of Badminton',500,'Medium; 0.6 units tracking at 30 units type.')]:
    tracked(label,532,y,9,1.2)
    text(sample,532,y+27,30 if wt==800 else 22,wt)
    text(desc,532,y+69,11,400,MUTED)
text('Font included: Manrope variable TTF + SIL Open Font License.',48,567,12,500)
text('Use the supplied logo files; do not retype or substitute the wordmark.',48,590,12,400,MUTED)
footer(4)

# 05. Colour.
header(5,'Electric colour. Grounded in ink.','A blue-to-violet symbol paired with deep navy lettering. White gives the identity room to breathe.')
swatches=[('Deep ink',INK,'17 / 26 / 69'),('Electric blue',BLUE,'22 / 139 / 255'),('Signal indigo',INDIGO,'52 / 54 / 255'),('Violet',VIOLET,'154 / 82 / 238'),('White',WHITE,'255 / 255 / 255')]
for i,(name,hx,rgb) in enumerate(swatches):
    x=48+i*175
    rect(x,196,164,170,hx,12,LINE if hx==WHITE else None)
    text(name,x,387,15,700);text(hx,x,414,14,500);text('RGB '+rgb,x,440,11,400,MUTED)
line(48,484,912,484)
text('Gradient discipline',48,510,18,700)
para('Use the gradient already built into the supplied colour SVG. Its direction follows each of the three Z pieces; do not rotate or rebuild it.',48,544,405,13,leading=21)
text('Print production',510,510,18,700)
para('These are sRGB master colours. For print, convert using the printer\'s ICC profile and approve a proof. No universal CMYK or Pantone match is specified.',510,544,402,13,leading=21)
footer(5)

# 06. Clear space.
header(6,'Space is part of the logo.','Measure H as the visible height of the Z symbol. Protect every signature with at least 0.25H clear space.')
logo_w=520;dims=assets[('primary','colour')][1];sc=logo_w/dims[0]
lx=215;ly=210;logo('primary',lx,ly,logo_w)
px=PAD*sc; bw=CORE_W*sc; bh=CORE_H*sc
for xx in [lx,lx+px,lx+px+bw,lx+logo_w]:line(xx,ly-18,xx,ly+bh+2*px+20,LINE,[3,3])
for yy in [ly,ly+px,ly+px+bh,ly+bh+2*px]:line(lx-20,yy,lx+logo_w+20,yy,LINE,[3,3])
text('0.25H',lx-60,ly+6,11,600,MUTED)
text('H',lx+logo_w+30,ly+px+bh/2,14,700,INDIGO)
line(lx+logo_w+20,ly+px,lx+logo_w+20,ly+px+bh,INDIGO)
line(48,469,912,469)
for x,title,body in [(48,'Original order','Net first. A deliberate gap. The Z symbol on the right, acting as the final letter.'),(350,'Fixed relationships','Wordmark gap is 0.20 of the Net capital height. Symbol height is 1.04 of that capital height.'),(652,'Protected lockups','Keep descriptors and tagline centred. Clear space sits outside the lowest line of each logo.')]:
    text(title,x,497,16,700);para(body,x,532,253,13,leading=21)
footer(6)

# 07. Variants/backgrounds.
header(7,'The right logo for the surface.','Full colour on light backgrounds. White on dark backgrounds. Black for one-colour production.')
for x,y,bg,theme,kind,label in [(48,187,PAPER,'colour','tagline','FULL COLOUR / LIGHT'),(492,187,INK,'white','tagline','WHITE / DARK'),(48,388,WHITE,'black','academy','BLACK / SINGLE INK'),(492,388,INDIGO,'white','academy','WHITE / COLOUR')]:
    rect(x,y,420,185,bg,15,LINE if bg==WHITE else None)
    logo(kind,x+92,y+26,236,theme)
    tracked(label,x+22,y+157,9,1.1,WHITE if theme=='white' else MUTED)
footer(7)

# 08. Size.
header(8,'Legibility at every size.','Working minimums refer to the total exported canvas width, including the built-in clear space.')
rows=[('Master + tagline','tagline','240 px','45 mm'),('Academy','academy','180 px','35 mm'),('Academy + tagline','academy-tagline','280 px','52 mm'),('Wordmark only','primary','120 px','23 mm'),('Z symbol only','symbol','32 px','7 mm')]
for x,t in [(48,'SIGNATURE'),(410,'PREVIEW'),(694,'DIGITAL'),(806,'PRINT')]:tracked(t,x,189,10,1)
for i,(label,kind,dp,pr) in enumerate(rows):
    y=226+i*68
    line(48,y-9,912,y-9)
    text(label,48,y+13,14,600)
    if kind=='symbol':logo(kind,458,y-1,49)
    else:logo(kind,410,y-8,139)
    text(dp,694,y+13,14,600);text(pr,806,y+13,14,600)
text('Below these widths, simplify the signature. Never shrink a tagline until it becomes decoration.',48,586,12,500,MUTED)
footer(8)

# 09. Rules.
header(9,'A few rules. A stronger identity.','Consistency matters more than effects. Use the supplied artwork as a complete unit.')
rules=[('01','Keep the proportions.','Scale uniformly. Never stretch, squeeze, rotate or skew the wordmark.'),('02','Keep the symbol on the right.','Do not place the Z before Net or add another Z after the symbol.'),('03','Protect the colours.','Do not recolour individual pieces, add outlines, shadows, bevels or glow.'),('04','Keep the wording exact.','Net Z. Net Z Academy. Pinnacle of Badminton. Avoid Netz and NetZ in visible copy.'),('05','Keep every line readable.','Do not change tracking, close the gap, or enlarge Academy above the master name.'),('06','Choose a quiet background.','Use a clean light or dark surface. Avoid placing the logo directly on busy photography.')]
for i,(num,title,body) in enumerate(rules):
    x=48+(i%2)*444;y=195+(i//2)*135
    rect(x,y,34,34,PAPER,8);text(num,x+8,y+9,12,700,INDIGO)
    text(title,x+48,y+3,16,700);para(body,x+48,y+34,349,13,leading=21)
footer(9)

# 10. Handoff / provenance.
header(10,'Ready to use. Easy to keep consistent.','A complete logo family with practical exports, font files and a record of the design decisions.')
for y,num,title,body in [(193,'01','SVG / scalable masters','15 outlined vector files: five signatures in colour, black and white. Use for layout, signage and scalable digital artwork.'),(299,'02','PNG / transparent exports','15 transparent PNGs, each 3000 px wide. Use for presentations and everyday placements. White logos are intended for dark surfaces.'),(405,'03','Font + original artwork','Manrope variable TTF and its OFL licence, plus unchanged copies of the supplied Z icon and original uppercase wordmark.')]:
    text(num,48,y,18,700,INDIGO);text(title,100,y,20,700);para(body,100,y+35,740,14,leading=22)
rect(48,519,864,89,PAPER,12)
para('Design status: proposed logo refinement for review. Net lettering and the Academy lockup are new. The vector Z follows the supplied icon silhouette with a reconstructed gradient; it is not the original vector master. Existing app artwork is unchanged.',68,537,820,12,leading=19)
footer(10)
c.save()

readme='''# Net Z - logo family

Prepared 13 November 2026. Proposed identity refinement for review; not an approved replacement of existing app artwork.

## Contents
- Net-Z-Logo-Brand-Guide.pdf: ten-page logo-only guide.
- SVG/: 15 outlined, scalable logos. No external font dependency.
- PNG/: 15 transparent 3000-pixel-wide exports in sRGB.
- fonts/: Manrope variable TTF and SIL Open Font License.
- originals/: unchanged supplied transparent Z icon and uppercase source wordmark.

## Choose a logo
- net-z-tagline: preferred master signature, "Pinnacle of Badminton".
- net-z-primary: master wordmark when space is limited.
- net-z-academy: preferred Net Z Academy signature.
- net-z-academy-tagline: academy plus brand tagline for larger placements.
- net-z-symbol: compact icon for established brand contexts.

Use colour on white/light surfaces, white on dark surfaces, black for single-ink work.
All export canvases include 0.25 times the symbol height as clear space. Minimum export widths: tagline 240px/45mm; academy 180px/35mm; academy-tagline 280px/52mm; primary 120px/23mm; symbol 32px/7mm. Validate readability at actual size for your production method; embroidery may require a larger size.

## Typography and colour
Net: Manrope ExtraBold 800. Academy: Manrope Bold 700, uppercase. Tagline: Manrope Medium 500, title case. Lettering is outlined in every SVG; install the bundled font only to typeset other material.
Deep ink #111A45; electric blue #168BFF; signal indigo #3436FF; violet #9A52EE; white #FFFFFF. All RGB/sRGB; convert to the printer's ICC profile and approve a proof for print. No Pantone or universal CMYK equivalence is claimed.

## Source fidelity
The existing transparent logo.png supplies the three-part Z silhouette. The vector master is a smoothed tracing with reconstructed gradients, so it is not a pixel-identical replacement or recovered original vector. The supplied originals remain unmodified in originals/. The existing full uppercase wordmark is retained there for historical/specific approved application uses; the new title-case Net lettering is a proposal consistent with the shared header naming direction. No app, website, animation or published asset was changed by this guide.

The original Z stays to the right of Net. Visible names are Net Z and Net Z Academy. Never add a second textual Z after the symbol.
'''
(OUT/'README.md').write_text(readme,encoding='utf-8')

# Render the actual PDF for visual review and create a cover preview.
doc=fitz.open(pdf)
for i,page in enumerate(doc):
    page.get_pixmap(matrix=fitz.Matrix(1.35,1.35),alpha=False).save(TMP/f'page-{i+1:02d}.png')
shutil.copy2(TMP/'page-01.png',OUT/'Net-Z-Logo-Preview.png')
thumbs=[]
for i in range(len(doc)):
    im=Image.open(TMP/f'page-{i+1:02d}.png').convert('RGB');im.thumbnail((480,340));thumbs.append(im)
sheet=Image.new('RGB',(960,340*5),'#DEE3EF')
for i,im in enumerate(thumbs):sheet.paste(im,((i%2)*480,(i//2)*340))
sheet.save(TMP/'contact-sheet.jpg',quality=90)
zip_path=OUT.parent/'Net-Z-Complete-Logo-Kit.zip'
with zipfile.ZipFile(zip_path,'w',zipfile.ZIP_DEFLATED) as z:
    for file in sorted(OUT.rglob('*')):
        if file.is_file():z.write(file,Path('Net-Z-Logo-Kit')/file.relative_to(OUT))
print(json.dumps({'guide':str(pdf),'kit':str(zip_path),'pages':len(doc),'svg_count':len(list((OUT/'SVG').glob('*.svg'))),'png_count':len(list((OUT/'PNG').glob('*.png'))),'review':str(TMP/'contact-sheet.jpg')},indent=2))
