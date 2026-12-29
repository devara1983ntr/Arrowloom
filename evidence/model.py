"""Reference MODEL of Arrowloom generator 1, for checking the documents only.
Not game code. Python 3 standard library."""
import hashlib, json
DIRS=[(1,0),(0,1),(-1,0),(0,-1)]
MASK32=0xffffffff
class Rng:
    def __init__(s,seed): s.s=(seed&MASK32) or 0x9E3779B9
    def next(s):
        x=s.s; x^=(x<<13)&MASK32; x^=x>>17; x^=(x<<5)&MASK32; s.s=x; return x
    def below(s,n): return s.next()%n
def ray(a,w,h):
    (px,py),(x,y)=a[-2],a[-1]; dx,dy=x-px,y-py; x+=dx; y+=dy
    while 0<=x<w and 0<=y<h: yield (x,y); x+=dx; y+=dy
def analyse(arrows,w,h):
    own={c:i for i,a in enumerate(arrows) for c in a}
    assert len(own)==sum(map(len,arrows)),"overlap"
    bl=[]
    for i,a in enumerate(arrows):
        s=[]
        for c in ray(a,w,h):
            assert own.get(c)!=i,"own ray"
            j=own.get(c)
            if j is not None and j not in s: s.append(j)
        bl.append(s)
    rem=[len(s) for s in bl]; rev=[[] for _ in arrows]
    for i,s in enumerate(bl):
        for j in s: rev[j].append(i)
    q=[i for i,n in enumerate(rem) if n==0]; free=len(q); depth=[1]*len(arrows); k=0
    while k<len(q):
        j=q[k]; k+=1
        for i in rev[j]:
            rem[i]-=1; depth[i]=max(depth[i],depth[j]+1)
            if rem[i]==0: q.append(i)
    return dict(ok=len(q)==len(arrows),free=free,depth=max(depth),order=q,blockers=bl)
def place(w,h,seed,target,lmin,lmax,mask=None,turn=35,K=24,maxfail=400):
    r=Rng(seed); arrows=[]; free=set(); raycells=[set() for _ in range(w*h)]
    occ=[-1 if mask is None or (i%w,i//w) in mask else -2 for i in range(w*h)]
    inb=lambda x,y:0<=x<w and 0<=y<h
    opn=lambda x,y:inb(x,y) and occ[y*w+x]==-1
    fail=0
    while len(arrows)<target and fail<maxfail:
        empty=[i for i in range(w*h) if occ[i]==-1]
        if len(empty)<2: break
        best=None
        for _ in range(K):
            i=empty[r.below(len(empty))]; hx,hy=i%w,i//w; dx,dy=DIRS[r.below(4)]
            cells=[]; x,y=hx+dx,hy+dy; clear=True
            while inb(x,y):
                if occ[y*w+x]>=0: clear=False; break
                cells.append((x,y)); x+=dx; y+=dy
            if not clear: continue
            neck=(hx-dx,hy-dy)
            if not opn(*neck): continue
            rs=set(cells); path=[(hx,hy),neck]; used=set(path); want=lmin+r.below(lmax-lmin+1); g=(-dx,-dy)
            while len(path)<want:
                cx,cy=path[-1]
                opts=[v for v in DIRS if opn(cx+v[0],cy+v[1]) and (cx+v[0],cy+v[1]) not in used and (cx+v[0],cy+v[1]) not in rs]
                if not opts: break
                v=g if g in opts and r.below(100)>=turn else opts[r.below(len(opts))]
                g=v; p=(cx+v[0],cy+v[1]); path.append(p); used.add(p)
            hit=set()
            for x,y in path: hit|=raycells[y*w+x]
            score=10*len(hit&free)+2*len(hit)+len(path)
            if best is None or score>best[0]: best=(score,path,cells,hit)
        if best is None: fail+=1; continue
        _,path,cells,hit=best; k=len(arrows)
        for x,y in path: occ[y*w+x]=k
        for x,y in cells: raycells[y*w+x].add(k)
        arrows.append(path[::-1]); free-=hit; free.add(k)
    return arrows
def harden(arrows,w,h,passes=3,baseline="latest"):
    a=[list(p) for p in arrows]; s=analyse(a,w,h); first=(s['free'],s['depth']); cur=first
    for _ in range(passes):
        changed=False
        for i in range(len(a)):
            old=a[i]; new=old[::-1]
            if set(ray(new,w,h))&set(new): continue
            a[i]=new; n=analyse(a,w,h); ref=cur if baseline=="latest" else first
            if n['ok'] and (n['free']<ref[0] or (n['free']==ref[0] and n['depth']>ref[1])):
                cur=(n['free'],n['depth']); changed=True
            else: a[i]=old
        if not changed: break
    return a
def generate(seed,w,h,target,lmax,lmin=2,mask=None,**kw):
    return harden(place(w,h,seed,target,lmin,lmax,mask),w,h,**kw)
def digest(obj): return hashlib.sha256(json.dumps(obj,separators=(',',':')).encode()).hexdigest()
def as_lists(a): return [[list(c) for c in p] for p in a]
def vector_digest(a,w,h): return digest([w,h,as_lists(a)])
T=[lambda x,y,w,h:(x,y),lambda x,y,w,h:(w-1-x,y),lambda x,y,w,h:(x,h-1-y),lambda x,y,w,h:(w-1-x,h-1-y),
   lambda x,y,w,h:(y,x),lambda x,y,w,h:(h-1-y,x),lambda x,y,w,h:(y,w-1-x),lambda x,y,w,h:(h-1-y,w-1-x)]
def transform(a,w,h,mask,t):
    W,H=(w,h) if t<4 else (h,w)
    return [[T[t](x,y,w,h) for x,y in p] for p in a],W,H,(None if mask is None else {T[t](x,y,w,h) for x,y in mask})
def shape_key(a,w,h,mask=None):
    forms=[]
    for t in range(8):
        b,W,H,m=transform(a,w,h,mask,t)
        b=sorted(as_lists(b),key=lambda p:(p[0][1],p[0][0]))
        full=m is None or len(m)==W*H
        ml=None if full else sorted([list(c) for c in m],key=lambda c:(c[1],c[0]))
        forms.append(json.dumps([W,H,ml,b],separators=(',',':')))
    return hashlib.sha256(min(forms).encode()).hexdigest()
