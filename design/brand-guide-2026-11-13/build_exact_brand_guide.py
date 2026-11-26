"""Exact-source Net Z identity kit. The supplied logo pixels are never redrawn."""
from pathlib import Path
import base64, hashlib, json, shutil, zipfile
import numpy as np
from PIL import Image
import pymupdf as fitz
import resvg_py
from fontTools.ttLib import TTFont as Font
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from reportlab.pdfgen import canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor

ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'output/Net-Z-Exact-Logo-Brand-Kit'
TMP=ROOT/'tmp/pdfs/net-z-exact-brand'
FONTDIR=Path(__file__).parent/'exact-source-fonts'
for p in [OUT,TMP,OUT/'01-Brand-Guide',OUT/'02-Pinnacle-of-Badminton',OUT/'03-Academy',OUT/'04-Original-Artwork',OUT/'05-Fonts/Sora',OUT/'05-Fonts/Manrope',OUT/'05-Fonts/IBM-Plex-Mono']:
    p.mkdir(parents=True,exist_ok=True)

original=Path('C:/Users/admin/AppData/Local/Temp/codex-clipboard-f8a0d584-1ae9-4c70-a930-799985c1de37.png')
blue_source=Path('C:/Users/admin/AppData/Local/Temp/codex-clipboard-07954a47-953b-44d1-8a87-ba8723110d64.png')
source=OUT/'04-Original-Artwork/Net-Z-Original-Colour.png'
blue=OUT/'04-Original-Artwork/Net-Z-Original-Blue-Tagline.png'
for a,b in [(original,source),(blue_source,blue)]:
    if a.exists():shutil.copy2(a,b)
    assert b.exists()
shutil.copy2(FONTDIR/'Sora.ttf',OUT/'05-Fonts/Sora/Sora-Variable.ttf')
shutil.copy2(FONTDIR/'Sora-OFL.txt',OUT/'05-Fonts/Sora/OFL.txt')
shutil.copy2(ROOT/'netz-mobile-prototype/assets/fonts/Manrope.ttf',OUT/'05-Fonts/Manrope/Manrope-Variable.ttf')
shutil.copy2(ROOT/'netz-mobile-prototype/assets/fonts/OFL.txt',OUT/'05-Fonts/Manrope/OFL.txt')
for name in ['IBMPlexMono-Regular.ttf','IBMPlexMono-Medium.ttf']:
    shutil.copy2(FONTDIR/name,OUT/'05-Fonts/IBM-Plex-Mono'/name)
shutil.copy2(FONTDIR/'IBMPlexMono-OFL.txt',OUT/'05-Fonts/IBM-Plex-Mono/OFL.txt')

fonts={}
for family,file,weights in [('Sora',FONTDIR/'Sora.ttf',[400,500,600,700]),('Manrope',ROOT/'netz-mobile-prototype/assets/fonts/Manrope.ttf',[400,500,600,700])]:
    for weight in weights:
        f=instantiateVariableFont(Font(file),{'wght':weight},inplace=True)
        key=f'{family}{weight}'
        for name_id,val in [(1,key),(2,'Regular'),(4,key),(6,key)]:
            for record in f['name'].names:
                if record.nameID==name_id:record.string=val.encode(record.getEncoding())
        fp=TMP/f'{key}.ttf';f.save(fp);fonts[key]=f
        pdfmetrics.registerFont(TTFont(key,str(fp)))
for wt,name in [(400,'Regular'),(500,'Medium')]:
    fp=FONTDIR/f'IBMPlexMono-{name}.ttf';key=f'Plex{wt}';fonts[key]=Font(fp)
    pdfmetrics.registerFont(TTFont(key,str(fp)))

INK='#111A45';MUTED='#59657D';LINE='#E1E5EE';PAPER='#F5F7FA';WHITE='#FFFFFF';ACCENT='#245BFF'
SW,SH=2172,724
LW,LH=2172,960
centre=(198+1987)/2

def outline(t,fname,size,tracking=0):
    f=fonts[fname];gs=f.getGlyphSet();cm=f.getBestCmap();s=size/f['head'].unitsPerEm
    pen=SVGPathPen(gs);x=0
    for ch in t:
        n=cm[ord(ch)];gs[n].draw(TransformPen(pen,(s,0,0,-s,x,0)))
        x+=f['hmtx'][n][0]*s+tracking
    return pen.getCommands(),x-tracking

specs={
    'Pinnacle':{'folder':'02-Pinnacle-of-Badminton','name':'Net-Z-Pinnacle-of-Badminton','text':'Pinnacle of Badminton','font':'Manrope400','size':84,'tracking':6,'baseline':800},
    'Academy':{'folder':'03-Academy','name':'Net-Z-Academy','text':'ACADEMY','font':'Sora500','size':88,'tracking':24,'baseline':800}
}
b64=base64.b64encode(source.read_bytes()).decode()
logo_files={}
for key,s in specs.items():
    out=OUT/s['folder'];name=s['name']
    path,tw=outline(s['text'],s['font'],s['size'],s['tracking'])
    xx=centre-tw/2
    svg=f'''<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="{LW}" height="{LH}" viewBox="0 0 {LW} {LH}">
<title>{name}</title><desc>Original supplied NET Z raster artwork embedded unchanged. Only the separate descriptor is new outlined typography. This is a hybrid SVG, not a fully vector logo. Opaque white background.</desc>
<rect width="2172" height="960" fill="white"/>
<image x="0" y="0" width="2172" height="724" xlink:href="data:image/png;base64,{b64}"/>
<path d="{path}" transform="translate({xx},{s['baseline']})" fill="{INK}"/>
</svg>'''
    (out/f'{name}-Hybrid.svg').write_text(svg,encoding='utf-8')
    png=out/f'{name}.png';png.write_bytes(resvg_py.svg_to_bytes(svg_string=svg,width=2172))
    # The output must retain every source logo pixel, including its original background.
    assert np.array_equal(np.array(Image.open(png).convert('RGB'))[:724,:],np.array(Image.open(source)))
    cp=canvas.Canvas(str(out/f'{name}.pdf'),pagesize=(LW/6,LH/6))
    cp.setTitle(name+' | original artwork preserved')
    cp.setFillColor(HexColor(WHITE));cp.rect(0,0,LW/6,LH/6,fill=1,stroke=0)
    cp.drawImage(str(source),0,(LH-SH)/6,width=SW/6,height=SH/6)
    ob=cp.beginText(xx/6,(LH-s['baseline'])/6);ob.setFont(s['font'],s['size']/6);ob.setFillColor(HexColor(INK));ob.setCharSpace(s['tracking']/6);ob.textOut(s['text']);cp.drawText(ob)
    cp.save()
    logo_files[key]=png

W,H=960,680
guide=OUT/'01-Brand-Guide/Net-Z-Complete-Brand-Guide.pdf'
c=canvas.Canvas(str(guide),pagesize=(W,H))
c.setTitle('Net Z | Complete Logo and Typography Guide | Exact Original Artwork')
c.setAuthor('Net Z')

def rect(x,y,w,h,col=WHITE,r=0,stroke=None):
    c.setFillColor(HexColor(col));c.setStrokeColor(HexColor(stroke or col))
    if r:c.roundRect(x,H-y-h,w,h,r,fill=1,stroke=bool(stroke))
    else:c.rect(x,H-y-h,w,h,fill=1,stroke=bool(stroke))

def text(t,x,y,size=14,font='Manrope400',col=INK,tracking=0):
    c.saveState();o=c.beginText(x,H-y-size*.8);o.setFont(font,size);o.setFillColor(HexColor(col));o.setCharSpace(tracking);o.textOut(t);c.drawText(o);c.restoreState()

def para(t,x,y,width=390,size=14,font='Manrope400',col=MUTED,leading=22):
    lines=[]
    for part in t.split('\n'):
        s=''
        for word in part.split():
            new=(s+' '+word).strip()
            if s and pdfmetrics.stringWidth(new,font,size)>width:lines.append(s);s=word
            else:s=new
        if s:lines.append(s)
    for i,l in enumerate(lines):text(l,x,y+i*leading,size,font,col)
    return y+len(lines)*leading

def line(x,y,x2,y2,col=LINE,dash=None):
    c.saveState();c.setStrokeColor(HexColor(col));c.setLineWidth(.7);c.setDash(dash or []);c.line(x,H-y,x2,H-y2);c.restoreState()

def pic(path,x,y,width):
    im=Image.open(path);height=width*im.height/im.width
    c.drawImage(str(path),x,H-y-height,width=width,height=height)
    return height

def logo(key,x,y,width):return pic(logo_files[key],x,y,width)

def header(n,title,sub=''):
    rect(0,0,W,H)
    text('NET Z / BRAND GUIDELINES',48,32,10,'Plex500',MUTED)
    text(f'{n:02d} / 14',854,32,10,'Plex400',MUTED)
    text(title,48,78,33,'Sora600')
    if sub:para(sub,48,131,850,13,leading=20)

def footer():
    line(48,628,912,628)
    text('NET Z / ORIGINAL ARTWORK EDITION',48,648,9,'Plex400',MUTED)
    text('13 NOV 2026 / VERSION 2.0',727,648,9,'Plex400',MUTED)
    c.showPage()

def caption(num,title,body,x,y,w=250):
    text(num,x,y,11,'Plex500',ACCENT);text(title,x,y+27,17,'Sora600');para(body,x,y+60,w,13,leading=21)

# 1: unmistakably the supplied artwork, two identities only.
header(1,'Your logo. Exactly your identity.','A complete logo and typography system built around the original NET Z artwork.')
for x,key,label in [(48,'Pinnacle','01 / PINNACLE OF BADMINTON'),(492,'Academy','02 / ACADEMY')]:
    rect(x,200,420,285,WHITE,16,LINE)
    text(label,x+24,224,10,'Plex500',MUTED)
    logo(key,x+18,276,384)
text('Two separate signatures. One unchanged master logo.',48,526,21,'Sora500')
para('Original uppercase lettering, Z symbol, proportions and gradients are preserved. The tagline and Academy descriptor each have their own logo file.',48,568,820,14,leading=22)
footer()

# 2: source fidelity.
header(2,'The original is the master.','The logo is supplied artwork. It is never recreated by typing NET in a different font.')
pic(source,102,192,756)
line(48,462,912,462)
caption('01','Lettering stays intact.','Preserve the curved NET construction and the folded blue treatment in the N.',48,485)
caption('02','The Z stays intact.','Keep all three original pieces, their positions and the full gradient treatment.',350,485)
caption('03','No approximations.','Do not trace, regenerate, simplify or recolour this master for routine use.',652,485)
footer()

# 3: brand signature.
header(3,'NET Z + Pinnacle of Badminton.','The brand signature for general Net Z communication. Academy never appears in this lockup.')
logo('Pinnacle',160,183,640)
line(48,487,912,487)
text('Purpose',48,513,17,'Sora600')
para('Use for the master brand, venue communications and broad badminton-facing material.',48,546,365,14,leading=22)
text('Tagline treatment',504,513,17,'Sora600')
para('Manrope Regular, carefully spaced and centred under the complete original artwork. Wording: Pinnacle of Badminton.',504,546,408,14,leading=22)
footer()

# 4: Academy signature.
header(4,'NET Z + Academy.','A distinct academy signature. The Pinnacle of Badminton tagline is not added beneath it.')
logo('Academy',160,183,640)
line(48,487,912,487)
text('Purpose',48,513,17,'Sora600')
para('Use for academy communications, coaching programmes and student training material.',48,546,365,14,leading=22)
text('Academy treatment',504,513,17,'Sora600')
para('Sora Medium, uppercase with generous tracking. The descriptor sits below the unchanged NET Z master.',504,546,408,14,leading=22)
footer()

# 5: separate logo family.
header(5,'Separate logos. Clear roles.','Select one signature for each placement. Do not make a three-line Academy-plus-tagline logo.')
for x,key in [(48,'Pinnacle'),(492,'Academy')]:
    rect(x,191,420,204,PAPER,14)
    logo(key,x+24,206,372)
text('MASTER BRAND',72,422,11,'Plex500',ACCENT)
para('NET Z artwork\nPinnacle of Badminton',72,451,360,20,'Sora500',INK,30)
text('ACADEMY BRAND',516,422,11,'Plex500',ACCENT)
para('NET Z artwork\nAcademy',516,451,360,20,'Sora500',INK,30)
line(48,532,912,532)
para('In ordinary written copy, use Net Z and Net Z Academy with spaces. The original uppercase NET artwork is a deliberate exception: never replace it with title-case lettering.',48,557,850,14,leading=22)
footer()

# 6: type hierarchy.
header(6,'Three fonts. Three clear jobs.','These fonts support the logo. None of them replaces its original NET lettering.')
rows=[('01 / PRIMARY','Sora','Sora600','Headlines, campaign titles and the Academy descriptor.','600 / 700 headings; 500 Academy'),('02 / SECONDARY','Manrope','Manrope500','Tagline, body text, captions and everyday communication.','400 body + tagline; 500 / 600 emphasis'),('03 / TERTIARY','IBM Plex Mono','Plex500','Scores, schedules, timings, numbers and compact labels.','400 / 500; short functional details')]
for i,(role,name,font,body,weights) in enumerate(rows):
    y=195+i*134;line(48,y-10,912,y-10)
    text(role,48,y+8,10,'Plex500',ACCENT)
    text(name,48,y+38,34 if name!='IBM Plex Mono' else 29,font)
    para(body,472,y+15,420,15,leading=23)
    text(weights,472,y+76,11,'Plex400',MUTED)
footer()

# 7: primary font.
header(7,'01 / Sora','Primary typeface: modern geometry and clear forms for confident brand headlines.')
text('Sora',48,194,88,'Sora600')
text('Play with purpose.',48,310,42,'Sora600')
text('Train with precision.',48,366,34,'Sora500')
text('Aa Bb Cc Dd Ee Ff Gg',48,437,23,'Sora400')
text('0123456789  /  &  +  ( )',48,478,23,'Sora400')
rect(646,191,266,341,PAPER,14)
for y,ttl,body in [(216,'WEIGHTS','600 / 700: headings\n500: Academy descriptor'),(317,'CASE','Sentence case in headlines.\nUppercase only for short labels.'),(418,'SPACING','Normal tracking in headings.\nUse the supplied Academy logo.')]:
    text(ttl,668,y,10,'Plex500',ACCENT);para(body,668,y+29,222,13,leading=21)
para('Use for short, decisive messages. Avoid long all-caps headlines and very light display weights.',48,563,840,14,leading=22)
footer()

# 8: secondary font.
header(8,'02 / Manrope','Secondary typeface: calm, readable text that complements the original rounded logo.')
text('Manrope',48,194,74,'Manrope500')
text('Pinnacle of Badminton',48,302,30,'Manrope400',tracking=1.3)
para('Good communication should feel as clear as a well-placed shot. Use Manrope for programme details, training information, captions and longer brand messages.',48,368,490,19,'Manrope400',INK,30)
rect(596,191,316,341,PAPER,14)
text('READING RHYTHM',620,216,10,'Plex500',ACCENT)
text('Body / 400',620,253,25,'Manrope400')
text('Emphasis / 500',620,298,25,'Manrope500')
text('Subheading / 600',620,343,25,'Manrope600')
para('Suggested digital body: 16 px / 24 px line height. Suggested print body: 10-12 pt / 15-18 pt line height.',620,407,264,13,leading=21)
text('Aa Bb Cc  0123456789',48,544,25,'Manrope400')
text('Keep long copy in sentence case, with normal letter spacing.',48,590,13,'Manrope500',MUTED)
footer()

# 9: tertiary font.
header(9,'03 / IBM Plex Mono','Tertiary typeface: a precise, functional accent for numbers and compact information.')
text('21 : 19',48,208,88,'Plex500')
text('COURT 03 / 18:30',48,330,27,'Plex500')
text('MON  WED  FRI',48,385,24,'Plex400')
text('0123456789',48,440,27,'Plex400')
rect(596,191,316,341,PAPER,14)
text('USE SPARINGLY',620,216,10,'Plex500',ACCENT)
para('Use for scores, session times, court numbers and brief system labels. The even character widths give numerical information a consistent rhythm.',620,257,263,16,leading=25)
text('REGULAR 400 / MEDIUM 500',620,419,10,'Plex500',INK)
para('Do not use it for the main logo, Academy descriptor, tagline or long paragraphs.',620,453,264,13,leading=21)
para('Keep this font as the smallest supporting voice. Sora leads; Manrope explains; IBM Plex Mono organises.',48,561,840,15,leading=24)
footer()

# 10: sampled colours; core logo is never recoloured.
header(10,'Colour comes from the artwork.','The original gradients are locked. These sampled colours are supporting accents, not instructions to recolour the logo.')
arr=np.array(Image.open(source))
samples=[('Deep navy',(1250,400)),('Electric blue',(300,230)),('Violet',(1700,130)),('Cyan blue',(1680,600))]
palette=[]
for i,(name,(sx,sy)) in enumerate(samples):
    rgb=tuple(int(x) for x in arr[sy,sx]);hx='#'+''.join(f'{a:02X}' for a in rgb);palette.append((name,hx,rgb,(sx,sy)))
    x=48+i*220;rect(x,200,204,169,hx,12)
    text(name,x,393,18,'Sora500');text(hx,x,428,15,'Plex500')
    text('RGB '+ ' / '.join(str(a) for a in rgb),x,458,11,'Plex400',MUTED)
line(48,501,912,501)
para('Use white and deep navy as the main supporting surfaces. Use blue, cyan and violet selectively for emphasis. Sample values do not recreate the complete gradient.',48,528,408,14,leading=22)
para('Digital master: RGB. For print, convert a copy using the printer\'s ICC profile and approve a physical proof. No exact Pantone or universal CMYK match is claimed.',504,528,408,14,leading=22)
footer()

# 11: measurable practical clear space.
header(11,'Protect the space. Respect the size.','Measure H as the visible Z height. Keep at least 0.20H clear around the complete logo and descriptor.')
xx,yy,ww=80,190,490
hh=logo('Academy',xx,yy,ww);sc=ww/LW
left=xx+198*sc;right=xx+1987*sc;top=yy+110*sc;bottom=yy+800*sc
space=514*.2*sc
for x1 in [left-space,left,right,right+space]:line(x1,top-space,x1,bottom+space,LINE,[3,3])
for y1 in [top-space,top,bottom,bottom+space]:line(left-space,y1,right+space,y1,LINE,[3,3])
text('0.20H',left-space,top-space-22,10,'Plex500',ACCENT)
text('H = visible Z height',80,446,11,'Plex400',MUTED)
rect(616,190,296,293,PAPER,14)
text('WORKING MINIMUMS',638,215,10,'Plex500',ACCENT)
text('Pinnacle signature',638,251,16,'Sora500')
text('320 px / 60 mm',638,280,14,'Plex500')
text('Academy signature',638,325,16,'Sora500')
text('240 px / 45 mm',638,354,14,'Plex500')
para('Widths include the full export canvas. Confirm descriptor readability at final size.',638,400,252,12,leading=19)
line(48,508,912,508)
para('Scale the complete file proportionally. The supplied canvas already contains the required safety space. Keep the descriptor centred; never move the Z or change its gap.',48,536,408,14,leading=22)
para('At 300 ppi, the 2172 px source supports about 184 mm total width. Larger output needs a viewing-distance check or the original vector master, not an automatic trace.',504,536,408,14,leading=22)
footer()

# 12: original alternate background kept intact.
header(12,'Two supplied colour treatments.','The original colour-on-light artwork and the original white-on-blue reference are kept as separate source files.')
rect(48,191,420,268,WHITE,14,LINE);pic(source,67,240,382)
pic(blue,492,213,420)
text('COLOUR MASTER',48,486,11,'Plex500',ACCENT)
para('Use the supplied colour logo with its own light background. Both new descriptor files preserve that entire image.',48,516,406,14,leading=22)
text('ORIGINAL BLUE REFERENCE',492,486,11,'Plex500',ACCENT)
para('The supplied reference remains untouched, including its original lowercase badminton. It is 649 x 243 px; do not treat it as a large-format master.',492,516,420,14,leading=22)
footer()

# 13: misuse and hierarchy.
header(13,'Consistency is the design rule.','Use the files in this kit as complete signatures. Do not rebuild them from separate pieces.')
rules=[('01','Do not change NET.','No replacement font, title-case Net, outline, extrusion or redraw of the original lettering.'),('02','Do not change the Z.','No new gradients, simplified pieces, rotation, spacing changes or alternate symbol.'),('03','Do not combine the two.','Academy and Pinnacle of Badminton belong in separate logos. Never stack both descriptors.'),('04','Do not add effects.','No new shadow, glow, bevel or texture. Preserve the original shading already in the artwork.'),('05','Do not remove the background.','These are opaque source files. Automatic cutouts can damage the original edges and gradients.'),('06','Do not force small placements.','Keep descriptors readable and scale uniformly. Use another placement when the full logo will not fit.')]
for i,(n,ttl,body) in enumerate(rules):
    x=48+(i%2)*444;y=192+(i//2)*135
    text(n,x,y,13,'Plex500',ACCENT);text(ttl,x+42,y,17,'Sora600');para(body,x+42,y+35,355,13,leading=21)
footer()

# 14: file production and transparent disclosure.
header(14,'A complete, organised brand folder.','Choose the correct signature first, then use the format that suits the placement.')
items=[('01-Brand-Guide','This guide and the two-logo preview.'),('02-Pinnacle-of-Badminton','Standalone PNG, PDF and hybrid SVG for the tagline logo.'),('03-Academy','Standalone PNG, PDF and hybrid SVG for the academy logo.'),('04-Original-Artwork','Both supplied images, preserved byte-for-byte.'),('05-Fonts','Sora, Manrope and IBM Plex Mono with their OFL licences.')]
for i,(name,desc) in enumerate(items):
    y=190+i*52;text(name,48,y,12,'Plex500',INK);text(desc,365,y,13,'Manrope400',MUTED)
rect(48,468,864,95,PAPER,12)
para('Production note: PNGs are opaque, not transparent. PDFs contain the original raster artwork plus new type. Hybrid SVGs embed the original PNG and outline only the descriptor; they are not fully vector logos. Native source resolution remains the limit.',68,488,824,13,leading=21)
text('FONT SOURCES',48,584,9,'Plex500',MUTED)
for x,label,url in [(179,'Sora','https://github.com/sora-xor/sora-font'),(278,'Manrope','https://github.com/googlefonts/manrope'),(413,'IBM Plex Mono','https://github.com/IBM/plex')]:
    text(label,x,581,12,'Manrope500',ACCENT)
    c.linkURL(url,(x,H-599,x+110,H-578),relative=0,thickness=0)
footer()
c.save()

sources={
 'Sora':'https://github.com/google/fonts/tree/main/ofl/sora',
 'Manrope':'https://github.com/googlefonts/manrope',
 'IBM Plex Mono':'https://github.com/google/fonts/tree/main/ofl/ibmplexmono'
}
readme='''# Net Z - exact original logo brand kit

Version 2.0 | 13 November 2026

This replaces the earlier title-case Manrope Net / traced-Z proposal. The original uppercase NET Z artwork must remain exactly as supplied.

## Two separate logos
1. NET Z + Pinnacle of Badminton: 02-Pinnacle-of-Badminton/
2. NET Z + Academy: 03-Academy/

There is no Academy + Pinnacle of Badminton combined lockup in this kit.
Both new lockups embed the complete original 2172 x 724 colour image at native size without cropping, tracing, recolouring, retouching or changing its lettering. Only a descriptor is added below it on an extended canvas. Native PNG export dimensions are 2172 x 960. The first 724 rows are pixel-identical to the original source.

The supplied blue reference is also kept byte-for-byte, including its original wording Pinnacle of badminton. The new colour tagline lockup uses title-case Pinnacle of Badminton as requested. The new descriptor typography is a designed addition; the original logo's typeface and the source blue tagline's exact font have not been identified.

## Typography
- Primary: Sora. 600/700 for headlines; 500 for the Academy descriptor.
- Secondary: Manrope. 400 for body and tagline; 500/600 for emphasis.
- Tertiary: IBM Plex Mono. 400/500 for scores, numbers, schedules and brief labels.
- The logo's NET lettering is artwork, never replaced with any of these fonts.

Install the supplied TTFs when you need to create new supporting text. Keep each font's OFL licence with redistributed font files. The hybrid SVG descriptors are already outlined; font installation is not required to display them.

## Descriptor construction at native canvas size
Canvas: 2172 x 960. Original 2172 x 724 image at x=0,y=0, unchanged.
Both descriptors are optically centred at x=1092.5 and use baseline y=800.
Pinnacle of Badminton: Manrope Regular 400, size 84, letter spacing 6.
ACADEMY: Sora Medium 500, size 88, letter spacing 24.
Descriptor colour #111A45. Do not retype lockups for routine use.

## Formats
- PNG: native-resolution, opaque background, exact source artwork pixels.
- PDF: original raster artwork embedded losslessly plus descriptor text; physical canvas approximately 127.7 x 56.4 mm, with 432 ppi artwork at that size.
- Hybrid SVG: original PNG embedded unchanged as a data URI; descriptor converted to paths. This is NOT a fully vector master and does not gain unlimited resolution.
- Originals: byte-for-byte copies of both user attachments.

No traced/recoloured/transparent/AI-redrawn substitutes are included. For very large signage or production that requires editable logo paths, obtain the original vector artwork. This kit does not claim to recover it.

## Spacing and size
H = visible height of the original Z, approximately 514 source pixels. Clear space: at least 0.20H around the complete artwork and descriptor; supplied export canvas includes this.
Working minimum full canvas widths: tagline 320px/60mm; Academy 240px/45mm. Check final-size readability for the production process.
At 300 ppi, 2172px supports about 184mm full canvas width. The original blue reference is only 649x243px (about 55mm wide at 300 ppi).

## Colour
Keep original logo colours intact. Supporting palette sampled from the source is recorded in source-manifest.json and the guide. Gradient samples are not a replacement gradient recipe. Print output requires the printer's ICC profile and a proof; no Pantone or universal CMYK match is asserted.

## Sources and validation
Font source links and the original file hashes are in source-manifest.json. The two supplied source files are preserved byte-for-byte; the original logo region in both native PNG lockups is pixel-identical. Guide pages were rendered and visually reviewed. This delivery changes no app or website.
'''
(OUT/'START-HERE.md').write_text(readme,encoding='utf-8')
manifest={'version':'2.0','date':'2026-11-13','logo_policy':'Original supplied logo unchanged. Two separate descriptors, never combined.','sources':{},'font_sources':sources,'support_palette':palette,'png_validation':'Native logo region (2172 x 724) is pixel-identical in both new lockups.'}
for fp in [source,blue]:manifest['sources'][fp.name]={'sha256':hashlib.sha256(fp.read_bytes()).hexdigest(),'dimensions':Image.open(fp).size}
(OUT/'source-manifest.json').write_text(json.dumps(manifest,indent=2),encoding='utf-8')

doc=fitz.open(guide)
for i,page in enumerate(doc):page.get_pixmap(matrix=fitz.Matrix(1.35,1.35),alpha=False).save(TMP/f'page-{i+1:02d}.png')
shutil.copy2(TMP/'page-01.png',OUT/'01-Brand-Guide/Net-Z-Two-Logo-Preview.png')
sheet=Image.new('RGB',(960,340*7),'#DDE3EF')
for i in range(len(doc)):
    im=Image.open(TMP/f'page-{i+1:02d}.png').convert('RGB');im.thumbnail((480,340));sheet.paste(im,((i%2)*480,(i//2)*340))
sheet.save(TMP/'contact-sheet.jpg',quality=92)
zip_path=OUT.parent/'Net-Z-Exact-Logo-Brand-Kit.zip'
with zipfile.ZipFile(zip_path,'w',zipfile.ZIP_DEFLATED) as z:
    for fp in sorted(OUT.rglob('*')):
        if fp.is_file():z.write(fp,Path(OUT.name)/fp.relative_to(OUT))
print(json.dumps({'guide':str(guide),'folder':str(OUT),'zip':str(zip_path),'pages':len(doc),'source_pixel_equality':True,'review':str(TMP/'contact-sheet.jpg')},indent=2))
