import hashlib, datetime, statistics as st
from model import *
def check(name,cond):
    print(("PASS " if cond else "FAIL ")+name)
    if not cond: check.failed+=1
check.failed=0
r=Rng(1); check("xorshift vector",[r.next() for _ in range(5)]==[270369,67634689,2647435461,307599695,2398689233])
for d,x in [('2027-01-01',949263978),('2027-01-02',4285672021),('2027-12-31',878505878)]:
    check("daily seed "+d,int(hashlib.sha256(f'arrowloom|daily|g1|{d}'.encode()).hexdigest()[:8],16)==x)
V=[('tiny',1,5,6,4,4,4,'df99f84bf13d575380f89d07918dea06e25a79e44ad226a2c15566a6209c15ef'),
   ('mid',12345,8,11,20,6,15,'295db86edc813be43d64319b3cce9f283e04d3d8c5813ac8122542351954778e'),
   ('daily',949263978,10,14,35,7,23,'4e1dc96dd49cb4cb5445e427b6ed9561ed6e9dc3772d1c9e0fa9ee7d884f47bb'),
   ('capacity',1,30,40,200,3,200,'bf08ae380622d8b0c3faa1b8e653a45d075c6101ab93af11e4f0885f00113107')]
for n,s,w,h,t,lm,cnt,hx in V:
    a=generate(s,w,h,t,lm); q=analyse(a,w,h)
    check(f"golden {n}: {len(a)} arrows, free {q['free']}, chain {q['depth']}",len(a)==cnt and q['ok'] and vector_digest(a,w,h)==hx)
    b=generate(s,w,h,t,lm,baseline="first"); print(f"  info {n}: comparing with the FIRST state instead gives same output: {vector_digest(b,w,h)==hx}")
bad=sum(1 for s in range(1,10001) if (a:=generate(s,4+s%9,4+s%11,4+s%20,6)) and not analyse(a,4+s%9,4+s%11)['ok'])
check("10000 seeds solvable",bad==0)
# masks: round board with a central hole
w=h=14; mask={(x,y) for x in range(w) for y in range(h) if 2.2<=((x-6.5)**2+(y-6.5)**2)**.5<=7}
ok=True; counts=[]
for s in range(1,501):
    a=generate(s,w,h,40,6,mask=mask); counts.append(len(a))
    ok&=bool(a) and analyse(a,w,h)['ok'] and all(c in mask for p in a for c in p)
check(f"500 masked seeds solvable and inside mask (arrows {min(counts)}..{max(counts)})",ok)
full={(x,y) for x in range(10) for y in range(14)}
check("full mask equals no mask, 20 seeds",all(generate(s,10,14,35,7,mask=full)==generate(s,10,14,35,7) for s in range(1,21)))
ok=True
for s in range(1,101):
    a=generate(s,8,11,20,6); k=shape_key(a,8,11); base=analyse(a,8,11)
    for t in range(8):
        b,W,H,_=transform(a,8,11,None,t)
        ok&=shape_key(b,W,H)==k and analyse(b,W,H)['ok'] and analyse(b,W,H)['free']==base['free']
check("shape key equal under 8 symmetries, 100 levels",ok)
# 200 arrow repeatability
c=[len(generate(s,30,40,200,3)) for s in range(1,21)]
print(f"INFO 30x40 lmax 3, 20 seeds: min {min(c)} median {st.median(c)} max {max(c)}; seeds reaching 200: {sum(x==200 for x in c)}/20")
# daily: does the first seed reach 18 arrows?
d=datetime.date(2027,1,1); low=[]; mins=99; n=0
while d<datetime.date(2030,1,1):
    seed=int(hashlib.sha256(f'arrowloom|daily|g1|{d}'.encode()).hexdigest()[:8],16)
    a=generate(seed,10,14,35,7); mins=min(mins,len(a)); n+=1
    if len(a)<18: low.append(str(d))
    d+=datetime.timedelta(1)
print(f"INFO daily 2027-2029: {n} dates, fewest arrows on first seed {mins}, dates under 18: {len(low)}")
# difficulty metrics and proposed bands
BANDS=[(0,20,'beginner'),(20,32,'easy'),(32,45,'normal'),(45,58,'hard'),(58,70,'expert'),(70,101,'master')]
def score(a,w,h,playable=None):
    q=analyse(a,w,h); N=len(a); bl=q['blockers']; left=set(range(N)); S=[]
    for x in q['order']:
        f=sum(1 for i in left if not set(bl[i])&left); S.append((len(left)+1)/(f+1)); left.discard(x)
    bends=sum(sum(1 for i in range(2,len(p)) if (p[i][0]-p[i-1][0],p[i][1]-p[i-1][1])!=(p[i-1][0]-p[i-2][0],p[i-1][1]-p[i-2][1])) for p in a)/N
    R=sum(map(len,a))/(playable or w*h); Sm=sum(S)/len(S)
    return 100*(.20*min(1,N/115)+.20*(1-q['free']/N)+.25*min(1,q['depth']/40)+.10*min(1,bends/4)+.10*R+.15*min(1,(Sm-1)/9))
TIERS=[('beginner',5,6,8,4,3,10,.60,1),('easy',8,11,20,6,8,18,.45,3),('normal',10,14,35,7,16,35,.40,6),
 ('hard',14,20,70,7,30,65,.38,9),('expert',18,26,120,7,55,90,.36,14),('master',30,40,200,9,85,115,.35,20)]
for name,w,h,t,lm,lo,hi,fm,dm in TIERS:
    sc=[];acc=0
    for s in range(1,101):
        a=generate(s,w,h,t,lm); q=analyse(a,w,h); sc.append(score(a,w,h))
        acc+= lo<=len(a)<=hi and q['free']/len(a)<=fm and q['depth']>=dm and sum(map(len,a))/(w*h)>=.5
    inband=sum(1 for x in sc for l,u,nm in BANDS if nm==name and l<=x<u)
    print(f"INFO tier {name} {w}x{h}: score min {min(sc):.1f} median {st.median(sc):.1f} max {max(sc):.1f}; in proposed band {inband}/100; pass tier bounds + fill {acc}/100")
print("FAILED CHECKS:",check.failed)
