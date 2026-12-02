#!/usr/bin/env python3
"""Gera sprites pixel art (busto de balcão + corpo inteiro do mapa) e ícones de UI.
Uso: python3 tools/gen_sprites.py   (requer Pillow + numpy)"""
import os, random, math
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BUST_DIR = os.path.join(PROJ, "assets/sprites/bust")
WALK_DIR = os.path.join(PROJ, "assets/sprites/walk")
UI_DIR = os.path.join(PROJ, "assets/ui")
for d in (BUST_DIR, WALK_DIR, UI_DIR):
    os.makedirs(d, exist_ok=True)

BUST_SCALE = 5   # 120x80 -> 600x400
WALK_SCALE = 4   # 32x48  -> 128x192 por quadro
OUT = (22, 12, 20, 255)

def C(h, a=255):
    h = h.lstrip('#'); return (int(h[0:2],16), int(h[2:4],16), int(h[4:6],16), a)
def shade(c, f):
    return (min(255,int(c[0]*f)), min(255,int(c[1]*f)), min(255,int(c[2]*f)), c[3])

class Canvas:
    def __init__(s, w, h):
        s.w, s.h = w, h
        s.im = Image.new("RGBA", (w, h), (0,0,0,0)); s.d = ImageDraw.Draw(s.im)
    def rect(s,x0,y0,x1,y1,c): s.d.rectangle([x0,y0,x1,y1], fill=c)
    def ell(s,x0,y0,x1,y1,c): s.d.ellipse([x0,y0,x1,y1], fill=c)
    def poly(s,pts,c): s.d.polygon(pts, fill=c)
    def line(s,pts,c,w=1): s.d.line(pts, fill=c, width=w)
    def pix(s,x,y,c):
        if 0 <= x < s.w and 0 <= y < s.h: s.im.putpixel((int(x),int(y)), c)
    def recolor(s, box, src, dst):
        x0,y0,x1,y1 = box; px = s.im.load()
        for y in range(max(0,y0), min(s.h,y1+1)):
            for x in range(max(0,x0), min(s.w,x1+1)):
                if px[x,y] == src: px[x,y] = dst

def outline(im, color=OUT):
    w,h = im.size; px = im.load(); out = Image.new("RGBA",(w,h),(0,0,0,0)); op = out.load()
    for y in range(h):
        for x in range(w):
            if px[x,y][3] == 0:
                for dx,dy in ((1,0),(-1,0),(0,1),(0,-1)):
                    nx,ny = x+dx,y+dy
                    if 0<=nx<w and 0<=ny<h and px[nx,ny][3] > 200:
                        op[x,y] = color; break
    out.alpha_composite(im); return out

def silhouette(im, color, alpha):
    s = Image.new("RGBA", im.size, color)
    s.putalpha(im.split()[3].point(lambda v: alpha if v > 0 else 0)); return s

def shift(im, dx, dy):
    a = np.array(im); out = np.zeros_like(a); h,w = a.shape[:2]
    xd0,xd1 = max(0,dx), min(w,w+dx); xs0,xs1 = max(0,-dx), min(w,w-dx)
    yd0,yd1 = max(0,dy), min(h,h+dy); ys0,ys1 = max(0,-dy), min(h,h-dy)
    if xd1>xd0 and yd1>yd0: out[yd0:yd1, xd0:xd1] = a[ys0:ys1, xs0:xs1]
    return Image.fromarray(out)

def glow(im, color, radius=3, strength=0.75):
    m = im.split()[3].filter(ImageFilter.MaxFilter(2*radius+1)).filter(ImageFilter.GaussianBlur(radius))
    g = Image.new("RGBA", im.size, color); g.putalpha(m.point(lambda v: int(v*strength))); return g

SK = dict(light=C('#f0c8a0'), tan=C('#d8a07a'), mid=C('#c68a64'), brown=C('#a06a46'),
          dark=C('#7a4a32'), deep=C('#5e3a28'), pale=C('#f3d2b0'))
LOOKS = {
 "student_0": dict(skin=SK['light'], hair=C('#2a1b14'), style='short', shirt=C('#3b6ea8'), neck='crew', glasses=True, acc='backpack', pants=C('#2b3140'), shoes=C('#e6e0d0')),
 "student_1": dict(skin=SK['brown'], hair=C('#150f0d'), style='curly', shirt=C('#d9a441'), neck='crew', acc='lanyard', pants=C('#3a3a46'), shoes=C('#222222')),
 "student_2": dict(skin=SK['tan'], hair=C('#5a2e1a'), style='long', shirt=C('#8b3f6b'), neck='v', acc='headphones', pants=C('#222a3a'), shoes=C('#dddddd')),
 "student_3": dict(skin=SK['dark'], hair=C('#1b1210'), style='bun', shirt=C('#e8e4da'), neck='crew', glasses=True, acc='lanyard', pants=C('#4a3a2a'), shoes=C('#3a2a20')),
 "student_4": dict(skin=SK['pale'], hair=C('#c9a063'), style='short', shirt=C('#2f4f3f'), neck='collar', acc='backpack', pants=C('#c2b49a'), shoes=C('#5a4030')),
 "student_5": dict(skin=SK['deep'], hair=C('#0f0b0a'), style='buzz', shirt=C('#a33a3a'), neck='crew', acc='headphones', pants=C('#1f1f26'), shoes=C('#e8e8e8')),
 "student_6": dict(skin=SK['mid'], hair=C('#3a2a1e'), style='long', shirt=C('#2e2e3a'), neck='hood', glasses=True, acc='lanyard', pants=C('#2a2a30'), shoes=C('#111111')),
 "student_7": dict(skin=SK['tan'], hair=C('#222222'), style='cap', cap=C('#2a5a7a'), shirt=C('#c7c3b8'), neck='crew', acc='backpack', pants=C('#35405a'), shoes=C('#dddddd')),
 "caipora":  dict(skin=C('#8c5a3a'), hair=C('#d8451c'), style='long', shirt=C('#5b6b3a'), neck='crew', pants=C('#3a3a2a'), shoes=C('#4a3a28'), ent='caipora'),
 "curupira": dict(skin=C('#d7a27c'), hair=C('#c9301c'), style='curly', shirt=C('#7a5a3a'), neck='v', pants=C('#3a3a40'), shoes=C('#4a3a28'), ent='curupira'),
 "matinta":  dict(skin=C('#b88b6e'), hair=C('#bdbdc4'), style='bun', shirt=C('#3a2a45'), neck='crew', pants=C('#2a2230'), shoes=C('#1a1418'), ent='matinta'),
 "saci":     dict(skin=C('#4a2a1e'), hair=C('#150f0d'), style='none', shirt=C('#e8e0cc'), neck='crew', pants=C('#e8e0cc'), shoes=C('#4a2a1e'), ent='saci'),
 "boitata":  dict(skin=C('#e6c3a8'), hair=C('#201418'), style='short', shirt=C('#242028'), neck='crew', pants=C('#1c1a22'), shoes=C('#111111'), ent='boitata'),
}

def hair_cap(cv, cx, col, rng, cy=22, rx=17, ry=15, hy=21, side=1.2):
    hl, hd = shade(col,1.3), shade(col,.72)
    for y in range(0, 40):
        for x in range(cx-rx-1, cx+rx+2):
            dx=(x-cx)/rx; dy=(y-cy)/ry
            if dx*dx+dy*dy <= 1.0 and y < hy + max(0,abs(x-cx)-8)*side:
                c = hl if y < cy-ry+3 else col
                if rng.random() < .07: c = hd
                cv.pix(x,y,c)

def draw_bust(name, p):
    W,H,cx = 120,80,60
    rng = random.Random(name); cv = Canvas(W,H)
    skin=p['skin']; sd=shade(skin,.82)
    hair=p['hair']; hd=shade(hair,.7); hl=shade(hair,1.3)
    shirt=p['shirt']; shd=shade(shirt,.76); shl=shade(shirt,1.18)
    ent=p.get('ent'); style=p['style']
    if ent=='saci': pre_saci(cv,cx)
    cv.d.rounded_rectangle([cx-36,56,cx+36,100], radius=14, fill=shirt)
    cv.recolor((cx+16,56,W,H), shirt, shd); cv.recolor((cx-36,56,cx-27,H), shirt, shl)
    for fx in (-14,6,20): cv.line([(cx+fx,72),(cx+fx+3,80)], shd)
    if p['neck']=='hood':
        cv.ell(cx-22,50,cx+22,68, shd); cv.line([(cx-5,64),(cx-5,76)], C('#dddddd')); cv.line([(cx+5,64),(cx+5,76)], C('#dddddd'))
    if style=='long':
        cv.d.rounded_rectangle([cx-20,12,cx+20,70], radius=10, fill=hair)
        cv.recolor((cx+8,12,cx+20,70), hair, hd)
    cv.rect(cx-6,44,cx+6,58,sd)
    cv.ell(cx-18,28,cx-13,36,skin); cv.ell(cx+13,28,cx+18,36,sd)
    cv.ell(cx-15,10,cx+15,47,skin); cv.recolor((cx+9,10,cx+16,48), skin, sd)
    cv.rect(cx-9,46,cx+9,47,sd)
    if p['neck']=='v': cv.poly([(cx-8,56),(cx+8,56),(cx,68)], sd)
    elif p['neck']=='crew': cv.ell(cx-8,52,cx+8,62, sd)
    elif p['neck']=='collar':
        cv.poly([(cx-9,55),(cx,56),(cx-3,66)], C('#eeeeee')); cv.poly([(cx+9,55),(cx,56),(cx+3,66)], C('#dddddd')); cv.rect(cx-1,56,cx+1,70,shd)
    eye = p.get('eye', C('#1b1218'))
    for ex in (-12,7):
        cv.rect(cx+ex,28,cx+ex+5,30,C('#f4f0e8')); cv.rect(cx+ex+2,28,cx+ex+3,30,eye)
    cv.rect(cx-13,25,cx-6,25,hd); cv.rect(cx+6,25,cx+13,25,hd)
    for (x,y) in ((0,32),(0,33),(1,34),(-1,34)): cv.pix(cx+x,y,sd)
    mc = C('#6b2c2c')
    cv.rect(cx-4,40,cx+4,40,mc); cv.pix(cx-5,39,mc); cv.pix(cx+5,39,mc)
    blush = (min(255,skin[0]+8),max(0,skin[1]-18),max(0,skin[2]-18),255)
    cv.rect(cx-11,35,cx-8,36,blush)
    if style in ('short','long','bun'): hair_cap(cv,cx,hair,rng)
    if style=='bun': cv.ell(cx-6,1,cx+6,11,hair); cv.rect(cx-6,10,cx+6,11,hd)
    if style=='buzz': hair_cap(cv,cx,hair,rng,cy=20,ry=12,hy=16,side=1.0)
    if style=='curly':
        hair_cap(cv,cx,hair,rng,cy=19,rx=21,ry=16,hy=22,side=1.0)
        for a in range(0,360,30):
            bx=cx+int(21*math.cos(math.radians(a))); by=19+int(15*math.sin(math.radians(a)))
            if by<30: cv.ell(bx-4,by-4,bx+4,by+4, hair if a%60 else hl)
        hair_cap(cv,cx,hair,rng,cy=21,rx=16,ry=14,hy=21,side=1.0)
    if style=='long':
        cv.rect(cx-19,22,cx-13,64,hair); cv.rect(cx+13,22,cx+19,64,hd)
    if style=='cap':
        for y in range(0,23):
            for x in range(cx-18,cx+19):
                dx=(x-cx)/18; dy=(y-20)/15
                if dx*dx+dy*dy<=1: cv.pix(x,y,p['cap'] if y>4 else shade(p['cap'],1.2))
        cv.rect(cx-19,22,cx+19,25,shade(p['cap'],.7)); cv.rect(cx-17,26,cx+17,26,sd)
        cv.rect(cx-17,24,cx-14,31,hair); cv.rect(cx+14,24,cx+17,31,hd)
        cv.rect(cx-3,11,cx+3,16,C('#e9e3d0'))
    if p.get('glasses'):
        gc=C('#1d1a22')
        cv.d.rectangle([cx-13,26,cx-5,32],outline=gc); cv.d.rectangle([cx+5,26,cx+13,32],outline=gc); cv.line([(cx-5,28),(cx+5,28)],gc)
    acc=p.get('acc')
    if acc=='backpack':
        cv.rect(cx-30,60,cx-24,100,C('#2a2630')); cv.rect(cx+24,60,cx+30,100,C('#2a2630'))
    elif acc=='lanyard':
        cv.line([(cx-6,56),(cx-1,70)],C('#2f9a8a'),2); cv.line([(cx+6,56),(cx+1,70)],C('#2f9a8a'),2)
        cv.rect(cx-5,70,cx+4,79,C('#f2f2ea')); cv.rect(cx-5,70,cx+4,72,C('#3a5fa0'))
    elif acc=='headphones':
        hc=C('#25232b'); cv.d.arc([cx-19,4,cx+19,40],200,340,fill=hc,width=3)
        cv.rect(cx-21,26,cx-17,38,hc); cv.rect(cx+17,26,cx+21,38,hc)
    if ent: globals()['post_'+ent](cv,cx,p,rng)
    main = outline(cv.im)
    final = Image.new("RGBA",(W,H),(0,0,0,0))
    sil = silhouette(cv.im,(10,6,14,255),80)
    if ent=='caipora':
        sh = shift(sil.rotate(9, resample=Image.NEAREST, center=(cx,80)), -26, 0)
    else:
        sh = shift(sil, 11, 2)
    final.alpha_composite(sh)
    if ent=='boitata': final.alpha_composite(glow(cv.im, (255,110,20,255), 4, .85))
    final.alpha_composite(main)
    if ent=='boitata': post_boitata_embers(final, rng)
    return final.resize((W*BUST_SCALE,H*BUST_SCALE), Image.NEAREST)

def pre_saci(cv,cx):
    col=(196,168,120,200); widths=[13,12,10,9,7,6,4]
    r = random.Random(7)
    for k,wd in enumerate(widths):
        y=16+k*8; x=16+(k%2)*2
        cv.d.ellipse([x-wd,y,x+wd,y+4], outline=col)
    for _ in range(18): cv.pix(r.randint(2,32), r.randint(14,78), (206,178,130,190))

def post_caipora(cv,cx,p,rng):
    for ex in (-12,7):
        cv.rect(cx+ex,28,cx+ex+5,30,C('#17301f')); cv.rect(cx+ex+1,28,cx+ex+4,30,C('#7dff9a')); cv.pix(cx+ex+2,28,C('#eaffee'))
    for pts,c in (([(cx-17,14),(cx-11,9),(cx-8,15),(cx-14,19)],'#3f8a3a'), ([(cx+12,10),(cx+19,12),(cx+16,19),(cx+10,15)],'#2f6e32')):
        cv.poly(pts,C(c))
    for t in range(-9,10,3):
        cv.pix(cx+t,55+abs(t)//3,C('#3f8a3a')); cv.pix(cx+t,56+abs(t)//3,C('#7a4a22'))
    for (x,y) in [(cx+14,38),(cx+16,34),(cx+15,30),(cx+18,26),(cx+17,22)]:
        cv.pix(x,y,(190,190,200,200)); cv.pix(x+1,y,(160,160,170,150))

def post_curupira(cv,cx,p,rng):
    sk=p['skin']
    cv.poly([(cx-16,27),(cx-25,20),(cx-16,35)],sk); cv.poly([(cx+16,27),(cx+25,20),(cx+16,35)],shade(sk,.82))
    cv.rect(cx-7,39,cx+7,43,C('#3a1010'))
    for x in range(cx-6,cx+7,2): cv.rect(x,39,x,40,C('#f4f0e8'))
    cv.line([(cx-13,24),(cx-6,26)],shade(p['hair'],.7)); cv.line([(cx+13,24),(cx+6,26)],shade(p['hair'],.7))
    for ex in (-12,7): cv.rect(cx+ex+2,28,cx+ex+3,30,C('#d8601a'))
    for x,y in ((cx-8,8),(cx+6,6),(cx-1,4)): cv.poly([(x,y),(x+4,y-4),(x+6,y+2)],C('#3f8a3a'))

def post_matinta(cv,cx,p,rng):
    sd=shade(p['skin'],.75)
    for y in (21,23): cv.line([(cx-9,y),(cx+9,y)],sd)
    cv.line([(cx-9,34),(cx-8,38)],sd); cv.line([(cx+9,34),(cx+8,38)],sd)
    cv.poly([(cx-40,100),(cx-38,58),(cx-24,52),(cx-8,58),(cx,76),(cx+8,58),(cx+24,52),(cx+38,58),(cx+40,100)],C('#2d2038'))
    cv.line([(cx-38,58),(cx-24,52),(cx-8,58),(cx,76),(cx+8,58),(cx+24,52),(cx+38,58)],C('#7a4a6a'),2)
    for x in range(cx-34,cx+36,6): cv.line([(x,84),(x+2,100)],C('#4a3858'))
    for ex in (-12,7):
        cv.rect(cx+ex,28,cx+ex+5,30,C('#f2d34a')); cv.rect(cx+ex+2,28,cx+ex+3,30,C('#2a1a00'))
    cv.rect(cx-2,39,cx+2,42,C('#3a1010'))
    cv.ell(cx+24,44,cx+42,58,C('#14101a')); cv.ell(cx+34,36,cx+43,46,C('#14101a'))
    cv.poly([(cx+43,40),(cx+49,42),(cx+43,44)],C('#e0b030')); cv.pix(cx+39,40,C('#f2d34a'))
    cv.line([(cx+27,50),(cx+38,54)],C('#2a2236'))
    for (x,y) in ((cx-24,30),(cx-30,24)):
        cv.rect(x,y,x+2,y+1,C('#e8d9a8')); cv.line([(x+2,y),(x+2,y-5)],C('#e8d9a8'))

def post_saci(cv,cx,p,rng):
    red=C('#c91f2b')
    cv.poly([(cx-16,23),(cx-15,12),(cx-8,5),(cx+2,2),(cx+14,4),(cx+19,12),(cx+16,23)],red)
    cv.poly([(cx+14,4),(cx+26,12),(cx+23,24),(cx+18,13)],shade(red,.75))
    cv.rect(cx-16,20,cx+16,23,shade(red,.7)); cv.rect(cx-8,8,cx-4,9,shade(red,1.3))
    for ex in (-12,7): cv.rect(cx+ex+1,27,cx+ex+4,31,C('#f4f0e8')); cv.rect(cx+ex+2,28,cx+ex+3,30,C('#150f0d'))
    cv.rect(cx+3,41,cx+22,42,C('#7a4a22')); cv.rect(cx+21,35,cx+26,42,C('#3a2410')); cv.pix(cx+23,35,C('#ff9a2a'))
    for (x,y) in ((cx+24,31),(cx+26,27),(cx+24,23),(cx+27,19)): cv.pix(x,y,(190,190,200,190))
    cv.rect(cx-36,60,cx-26,100,p['skin']); cv.rect(cx+26,60,cx+36,100,shade(p['skin'],.8))
    cv.ell(cx-8,52,cx+8,62,shade(p['skin'],.8))

def post_boitata(cv,cx,p,rng):
    for ex in (-12,7):
        cv.rect(cx+ex,28,cx+ex+5,30,C('#ffb02e')); cv.rect(cx+ex+2,27,cx+ex+2,31,C('#2a0a00')); cv.pix(cx+ex+4,28,C('#fff2a0'))
    og=C('#e07a2a')
    for y in range(46,57,3):
        for x in range(cx-6+((y//3)%2)*2,cx+7,4): cv.pix(x,y,og); cv.pix(x,y+1,shade(og,.7))
    for x in range(cx-14,cx-9,2): cv.pix(x,33,og)
    for x in range(cx+10,cx+15,2): cv.pix(x,33,og)
    for x in range(cx-13,cx+14,3): cv.pix(x,22+abs(x-cx)//5,C('#ff8a2a'))

def post_boitata_embers(img, rng):
    px=img.load(); w,h=img.size
    for _ in range(26):
        x=rng.randint(4,w-4); y=rng.randint(2,h-8)
        if px[x,y][3] < 60: px[x,y]=rng.choice([(255,160,40,255),(255,220,90,255),(255,100,20,230)])

def draw_full(name, p, frame):
    W,H,cx = 32,48,16
    rng = random.Random(name+str(frame)); cv = Canvas(W,H)
    skin=p['skin']; sd=shade(skin,.82); hair=p['hair']
    shirt=p['shirt']; shd=shade(shirt,.78); ent=p.get('ent'); style=p['style']
    oy = 0 if frame==1 else 1
    lift = {0:(0,2),1:(0,0),2:(2,0)}[frame]
    def leg(x0,x1,lf,back=False,bare=False):
        cv.rect(x0,28,x1,43-lf,p['pants'])
        if bare: cv.rect(x0,40-lf,x1,43-lf,skin)
        sh = (x0-2,44-lf,x1,46-lf) if back else (x0,44-lf,x1+2,46-lf)
        cv.rect(*sh, p['shoes'] if not bare else skin)
    if ent=='saci':
        leg(cx-1,cx+2,lift[0] if frame!=1 else 0,bare=True)
    else:
        sx = {0:(-1,1),1:(0,0),2:(1,-1)}[frame]
        leg(cx-4+sx[0],cx-1+sx[0],lift[0],back=(ent=='curupira'))
        leg(cx+1+sx[1],cx+4+sx[1],lift[1],back=(ent=='curupira'))
    if p.get('acc')=='backpack': cv.rect(cx-8,16+oy,cx-4,28+oy,C('#2a2630'))
    a = {0:1,1:0,2:-1}[frame]
    cv.rect(cx-5,15+oy,cx+5,29+oy,shirt); cv.rect(cx+2,15+oy,cx+5,29+oy,shd)
    cv.rect(cx-8,16+oy+a,cx-6,24+oy+a,shirt); cv.rect(cx-8,25+oy+a,cx-6,27+oy+a,skin)
    cv.rect(cx+6,16+oy-a,cx+8,24+oy-a,shd); cv.rect(cx+6,25+oy-a,cx+8,27+oy-a,sd)
    if ent=='saci':
        cv.rect(cx-5,15+oy,cx+5,29+oy,C('#e8e0cc')); cv.rect(cx-8,16+oy+a,cx-6,27+oy+a,skin); cv.rect(cx+6,16+oy-a,cx+8,27+oy-a,sd)
    cv.rect(cx-1,13+oy,cx+1,15+oy,sd); cv.ell(cx-5,2+oy,cx+5,13+oy,skin); cv.rect(cx+3,4+oy,cx+5,12+oy,sd)
    if style=='long': cv.rect(cx-7,5+oy,cx-4,22+oy,hair)
    if style=='curly': cv.ell(cx-7,0+oy,cx+7,9+oy,hair)
    elif style=='bun': cv.rect(cx-5,2+oy,cx+5,6+oy,hair); cv.ell(cx-2,-1+oy,cx+2,2+oy,hair)
    elif style=='cap': cv.rect(cx-5,2+oy,cx+5,6+oy,p['cap']); cv.rect(cx+2,5+oy,cx+8,6+oy,shade(p['cap'],.7))
    elif style!='none': cv.rect(cx-5,2+oy,cx+5,6+oy,hair); cv.rect(cx-5,6+oy,cx-4,9+oy,hair)
    cv.pix(cx+1,8+oy,C('#1b1218')); cv.pix(cx+3,8+oy,C('#1b1218')); cv.pix(cx+2,11+oy,C('#6b2c2c'))
    if p.get('glasses'): cv.d.rectangle([cx,7+oy,cx+4,9+oy],outline=C('#1d1a22'))
    if ent=='caipora':
        cv.pix(cx+1,8+oy,C('#7dff9a')); cv.pix(cx+3,8+oy,C('#7dff9a')); cv.poly([(cx-6,3+oy),(cx-9,1+oy),(cx-7,6+oy)],C('#3f8a3a'))
        cv.rect(cx+8,10+oy,cx+9,11+oy,(190,190,200,200))
    elif ent=='curupira':
        cv.poly([(cx-5,6+oy),(cx-8,3+oy),(cx-5,9+oy)],skin); cv.rect(cx,11+oy,cx+4,11+oy,C('#f4f0e8')); cv.pix(cx+1,8+oy,C('#d8601a')); cv.pix(cx+3,8+oy,C('#d8601a'))
    elif ent=='matinta':
        cv.poly([(cx-7,14+oy),(cx+7,14+oy),(cx+8,34+oy),(cx-8,34+oy)],C('#2d2038')); cv.rect(cx-7,14+oy,cx+7,15+oy,C('#7a4a6a'))
        cv.rect(cx+8,20+oy,cx+9,46,C('#6a4a2a')); cv.pix(cx+1,8+oy,C('#f2d34a')); cv.pix(cx+3,8+oy,C('#f2d34a'))
    elif ent=='saci':
        red=C('#c91f2b'); cv.poly([(cx-5,5+oy),(cx-3,0+oy),(cx+3,-1+oy),(cx+6,5+oy)],red); cv.rect(cx-5,4+oy,cx+5,6+oy,shade(red,.7))
        cv.poly([(cx+3,0+oy),(cx+8,2+oy),(cx+7,6+oy)],shade(red,.75)); cv.rect(cx+4,11+oy,cx+9,11+oy,C('#7a4a22')); cv.pix(cx+9,10+oy,C('#ff9a2a'))
    elif ent=='boitata':
        cv.pix(cx+1,8+oy,C('#ffb02e')); cv.pix(cx+3,8+oy,C('#ffb02e'))
        for x in range(cx-4,cx+5,2): cv.pix(x,2+oy,C('#ff8a2a'))
        for y in range(16,28,3): cv.pix(cx-4,y+oy,C('#e07a2a')); cv.pix(cx+4,y+oy,C('#e07a2a'))
    main = outline(cv.im)
    final = Image.new("RGBA",(W,H),(0,0,0,0)); sh = ImageDraw.Draw(final)
    if ent=='caipora': sh.ellipse([cx-2,45,cx+16,47], fill=(10,6,14,120))
    else: sh.ellipse([cx-9,45,cx+9,47], fill=(10,6,14,110))
    if ent=='boitata': final.alpha_composite(glow(cv.im,(255,110,20,255),3,.8))
    final.alpha_composite(main)
    if ent=='boitata': post_boitata_embers(final, rng)
    return final

HEART = ["..XX....XX..", ".XXXX..XXXX.", "XXXXXXXXXXXX", "XXXXXXXXXXXX", "XXXXXXXXXXXX", ".XXXXXXXXXX.", "..XXXXXXXX..", "...XXXXXX...", "....XXXX....", ".....XX....."]
def heart(full):
    cv = Canvas(14,12)
    for y,row in enumerate(HEART):
        for x,ch in enumerate(row):
            if ch=='X': cv.pix(x+1,y+1, C('#d6453d') if full else C('#2a1c20'))
    if full:
        for x,y in ((3,3),(4,3),(3,4)): cv.pix(x+1,y+1,C('#ff9a8a'))
    im = outline(cv.im, C('#120a0c') if full else C('#5a3a40'))
    return im.resize((14*3,12*3), Image.NEAREST)

if __name__ == "__main__":
    for name,p in LOOKS.items():
        draw_bust(name,p).save(os.path.join(BUST_DIR,name+".png"))
        sheet = Image.new("RGBA",(32*3*WALK_SCALE, 48*WALK_SCALE),(0,0,0,0))
        for f in range(3):
            fr = draw_full(name,p,f).resize((32*WALK_SCALE,48*WALK_SCALE), Image.NEAREST)
            sheet.paste(fr,(f*32*WALK_SCALE,0))
        sheet.save(os.path.join(WALK_DIR,name+".png"))
    heart(True).save(os.path.join(UI_DIR,"heart_full.png")); heart(False).save(os.path.join(UI_DIR,"heart_empty.png"))
    print("sprites ok")
