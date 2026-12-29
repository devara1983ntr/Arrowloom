import hashlib, datetime, statistics as st
from model import *
d=datetime.date(2027,1,1); worst=1; fail=0
while d<datetime.date(2030,1,1):
    base=int(hashlib.sha256(f'arrowloom|daily|g1|{d}'.encode()).hexdigest()[:8],16)
    for i in range(20):
        if len(generate((base+i)&0xffffffff,10,14,35,7))>=18: worst=max(worst,i+1); break
    else: fail+=1
    d+=datetime.timedelta(1)
print(f"daily 2027-2029: worst tries needed {worst}, dates failing all 20: {fail}")
for w,h,t,lm in [(5,6,4,4),(8,11,20,6),(10,14,35,7),(14,20,70,7),(18,26,120,7),(30,40,200,9)]:
    a_=[];b_=[]
    for s in range(1,51):
        p=place(w,h,s,t,2,lm); a_.append(analyse(p,w,h)['free']/len(p))
        q=harden(p,w,h); b_.append(analyse(q,w,h)['free']/len(q))
    print(f"{w}x{h}: median free share, placement only {st.median(a_):.2f}, with orientation pass {st.median(b_):.2f}")
