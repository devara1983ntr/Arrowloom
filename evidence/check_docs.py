"""Documentation checks. Usage: python3 check_docs.py <Arrow-Puzzle-Docs dir> [v1.1 dir]"""
import os,re,sys,json
R=sys.argv[1]; fails=[]
def rel(p): return os.path.relpath(p,R)
files=sorted(os.path.join(d,n) for d,_,fs in os.walk(R) for n in fs)
T={rel(p):open(p,encoding='utf-8').read() for p in files}
def rep(name,bad,n):
    print(f"{'PASS' if not bad else 'FAIL'} {name} (checked {n})"+(f": {bad[:8]}" if bad else ''))
    if bad: fails.append(name)
EXP=['README.md','CHANGELOG.md','docs/DOCUMENTATION-INDEX.md','docs/DOCUMENTATION_AUDIT.md']+['docs/'+x for x in '01-product/PRD.md 01-product/RESEARCH.md 01-product/GROWTH_AND_STORE.md 02-design/GAME_DESIGN.md 02-design/DESIGN_SYSTEM.md 02-design/SCREENS_AND_FLOWS.md 02-design/ASSETS.md 03-engineering/RULES_AND_ALGORITHMS.md 03-engineering/LEVEL_SYSTEM.md 03-engineering/ARCHITECTURE.md 03-engineering/PLATFORMS_AND_PERFORMANCE.md 03-engineering/SECURITY_AND_PRIVACY.md 04-quality/TESTING_AND_RELEASE.md 05-delivery/ROADMAP.md 05-delivery/AGENT.md 05-delivery/TRACEABILITY.md 05-delivery/RISKS_AND_DECISIONS.md'.split()]
rep('21 expected documents, no extras',sorted(set(EXP)^set(T)),len(T))
def anchors(t):
    seen={};out=set();fence=False
    for l in t.splitlines():
        if l.startswith('```'): fence=not fence
        m=None if fence else re.match(r'#{1,6} (.*)',l)
        if m:
            s=re.sub(r'[^\w\- ]','',re.sub(r'\[([^\]]*)\]\([^)]*\)',r'\1',m[1]).strip().lower()).replace(' ','-')
            k=seen.get(s,0); seen[s]=k+1; out.add(s if not k else f'{s}-{k}')
    return out
bad=[];n=0;ext=set()
for f,t in T.items():
    for u in re.findall(r'\]\(([^)\s]+)\)',t):
        if u.startswith('http'): ext.add(u); continue
        n+=1; path,_,a=u.partition('#')
        tgt=os.path.normpath(os.path.join(os.path.dirname(f),path)) if path else f
        if tgt not in T or (a and a not in anchors(T[tgt])): bad.append((f,u))
rep('relative links and anchors',bad,n)
rep('code fences balanced',[f for f,t in T.items() if len(re.findall(r'^```',t,re.M))%2],len(T))
rep('no image references',[f for f,t in T.items() if '![' in t],len(T))
m=[(f,b) for f,t in T.items() for b in re.findall(r'```mermaid\n(.*?)```',t,re.S)]
rep('mermaid blocks start with a known diagram type (NOT a syntax parse)',[f for f,b in m if not re.match(r'\s*(flowchart|sequenceDiagram|stateDiagram-v2)',b)],len(m))
rep('no TODO/FIXME/TBD/lorem markers',[f for f,t in T.items() if re.search(r'\b(TODO|FIXME|TBD)\b|lorem ipsum',t) and 'AUDIT' not in f],len(T))
rep('no secrets (token/key patterns)',[f for f,t in T.items() if re.search(r'gh[pousr]_[A-Za-z0-9]{20,}|github_pat_\w{20,}|AKIA[0-9A-Z]{16}|BEGIN [A-Z ]*PRIVATE KEY|AIza[\w-]{30,}',t)],len(T))
pr=re.findall(r'^\| (R-\d\d) \|',T['docs/01-product/PRD.md'],re.M); tr=re.findall(r'^\| (R-\d\d) \|',T['docs/05-delivery/TRACEABILITY.md'],re.M)
rep('requirement ids unique and identical in PRD and traceability',[x for x in pr+tr if pr.count(x)!=1 or tr.count(x)!=1],len(pr))
q=T['docs/04-quality/TESTING_AND_RELEASE.md']; active=q.split('### Retired cases')[0]
have=re.findall(r'^\| (T-\d\d) \|',active,re.M)
m2=re.search(r'\| T-18 to T-24 \|',active)
if m2: have+=[f'T-{i}' for i in range(18,25)]
retired=re.findall(r'^\| (T-\d\d) \|',q.split('### Retired cases')[1],re.M)
def expand(s):
    out=set(re.findall(r'T-\d\d',s))
    for a,b in re.findall(r'T-(\d\d) to T-(\d\d)',s): out|={f'T-{i:02d}' for i in range(int(a),int(b)+1)}
    return out
used=set().union(*(expand(t) for t in T.values()))
rep('every referenced test is defined or retired',sorted(used-set(have)-set(retired)),len(used))
road=T['docs/05-delivery/ROADMAP.md']
assigned=expand(' '.join(re.findall(r'\*\*Done when:\*\*(.*)',road)))
rep('every active test is in a phase exit',sorted(set(have)-assigned),len(set(have)))
rep('no duplicate test ids',sorted({x for x in have if have.count(x)>1}),len(have))
stale=[]
for f,t in T.items():
    if f in('CHANGELOG.md','docs/DOCUMENTATION_AUDIT.md'): continue
    for l in t.splitlines():
        if l.startswith('| C-09 |'): continue
        if re.search(r'documentation 1\.[012]\b|Documentation-v1\.[012]|100 or more|Phases 0-4 are approved\.',l): stale.append((f,l[:60]))
rep('no stale version or level-count wording',stale,len(T))
undo=[(f,l[:70]) for f,t in T.items() if not re.search(r'RISKS|INDEX|CHANGELOG|AUDIT',f) for l in t.splitlines() if re.search(r'\bundo',l,re.I) and not re.search(r'remove|retired|excluded|C-01|No Undo|T-11|cannot be undone',l,re.I)]
rep('no active Undo feature',undo,len(T))
j=json.loads(T['docs/03-engineering/LEVEL_SYSTEM.md'].split('```json\n')[1].split('```')[0])
act={a['id']:[tuple(c) for c in a['cells']] for a in j['arrows']}; order=[]
def ray(c):
    (px,py),(x,y)=c[-2],c[-1]; dx,dy=x-px,y-py; x+=dx;y+=dy
    while 0<=x<j['columns'] and 0<=y<j['rows']: yield (x,y); x+=dx;y+=dy
while act:
    free=[i for i,c in act.items() if not any(set(ray(c))&set(o) for k,o in act.items() if k!=i)]
    if not free: break
    order.append(min(free)); del act[order[-1]]
rep('example level solves in documented order 2,3,1,0',[] if order==[2,3,1,0] else order,1)
title=re.search(r'\*\*Title \(30 of 30 characters\):\*\* (.*?)\. Name',T['docs/01-product/GROWTH_AND_STORE.md'])[1]
short=re.search(r'\*\*Short description \(under 80\):\*\* (.*)',T['docs/01-product/GROWTH_AND_STORE.md'])[1]
rep('store text limits',[] if len(title)==30 and len(short)<=80 else [len(title),len(short)],2)
comp=re.findall(r'^\| [1-8] \| \[',T['docs/01-product/RESEARCH.md'],re.M); rep('eight comparable games listed',[] if len(comp)==8 else [len(comp)],len(comp))
if len(sys.argv)>2:
    old=[os.path.relpath(os.path.join(d,n),sys.argv[2]) for d,_,fs in os.walk(sys.argv[2]) for n in fs]
    idx=T['docs/DOCUMENTATION-INDEX.md']
    rep('every 1.1 file is in the index mapping',[o for o in old if not re.search(r'\| (docs/)?'+re.escape(o.replace('docs/','',1) if o.startswith('docs/0') else o)+r' \|',idx)],len(old))
print(f"External links in documents: {len(ext)} (not fetched by this script)")
open('external_links.txt','w').write('\n'.join(sorted(ext))+'\n')
print("FAILED:",fails)
