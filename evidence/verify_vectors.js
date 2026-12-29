// written from the text of LEVEL_GENERATION.md, separately from the Python model
const crypto=require('crypto'),D=[[1,0],[0,1],[-1,0],[0,-1]];
function rng(s){let x=(s>>>0)||0x9E3779B9;const n=()=>{x^=x<<13;x>>>=0;x^=x>>>17;x^=x<<5;x>>>=0;return x};return {n,b:m=>n()%m}}
function cast(p,W,H){const h=p[p.length-1],k=p[p.length-2],d=[h[0]-k[0],h[1]-k[1]],o=[];let x=h[0]+d[0],y=h[1]+d[1];while(x>=0&&x<W&&y>=0&&y<H){o.push(y*W+x);x+=d[0];y+=d[1]}return o}
function analyse(A,W){const H=analyse.H,own={};A.forEach((p,i)=>p.forEach(c=>own[c[1]*W+c[0]]=i));
 const bl=A.map(p=>new Set(cast(p,W,H).filter(c=>c in own).map(c=>own[c]))),dep=A.map(()=>0),done=new Set();let prog=true;
 while(prog){prog=false;A.forEach((_,i)=>{if(!done.has(i)&&[...bl[i]].every(j=>done.has(j))){done.add(i);dep[i]=1+Math.max(0,...[...bl[i]].map(j=>dep[j]));prog=true}})}
 return {ok:done.size===A.length,free:bl.filter(s=>!s.size).length,depth:Math.max(...dep)}}
function gen(seed,W,H,target,lmax){analyse.H=H;const r=rng(seed),occ=Array(W*H).fill(-1),rc=[...Array(W*H)].map(()=>new Set()),free=new Set(),A=[];let fail=0;
 const inside=(x,y)=>x>=0&&x<W&&y>=0&&y<H,open=(x,y)=>inside(x,y)&&occ[y*W+x]<0;
 while(A.length<target&&fail<400){const empty=[];occ.forEach((v,i)=>v<0&&empty.push(i));if(empty.length<2)break;let best=null;
  for(let t=0;t<24;t++){const e=empty[r.b(empty.length)],h=[e%W,Math.floor(e/W)],d=D[r.b(4)],ray=[];let x=h[0]+d[0],y=h[1]+d[1],clear=true;
   while(inside(x,y)){if(occ[y*W+x]>=0){clear=false;break}ray.push(y*W+x);x+=d[0];y+=d[1]}
   if(!clear)continue;const neck=[h[0]-d[0],h[1]-d[1]];if(!open(...neck))continue;
   const path=[h,neck],ids=new Set([h[1]*W+h[0],neck[1]*W+neck[0]]),rs=new Set(ray),want=2+r.b(lmax-2+1);let g=[-d[0],-d[1]];
   while(path.length<want){const [cx,cy]=path[path.length-1];const opts=D.filter(v=>{const a=cx+v[0],b=cy+v[1];return open(a,b)&&!ids.has(b*W+a)&&!rs.has(b*W+a)});
    if(!opts.length)break;let v;const has=opts.find(o=>o[0]===g[0]&&o[1]===g[1]);
    if(has){const q=r.b(100);v=q>=35?has:opts[r.b(opts.length)]}else v=opts[r.b(opts.length)];
    g=v;const p=[cx+v[0],cy+v[1]];path.push(p);ids.add(p[1]*W+p[0])}
   const hit=new Set();ids.forEach(c=>rc[c].forEach(j=>hit.add(j)));const score=10*[...hit].filter(j=>free.has(j)).length+2*hit.size+path.length;
   if(!best||score>best.score)best={score,path,ray,hit,ids}}
  if(!best){fail++;continue}const id=A.length;best.ids.forEach(c=>occ[c]=id);best.ray.forEach(c=>rc[c].add(id));best.hit.forEach(j=>free.delete(j));free.add(id);A.push(best.path.slice().reverse())}
 let s=analyse(A,W);
 for(let pass=0;pass<3;pass++){let ch=false;for(let i=0;i<A.length;i++){const old=A[i],f=old.slice().reverse(),own=new Set(f.map(c=>c[1]*W+c[0]));
   if(cast(f,W,H).some(c=>own.has(c)))continue;A[i]=f;const n=analyse(A,W);
   if(n.ok&&(n.free<s.free||(n.free===s.free&&n.depth>s.depth))){s=n;ch=true}else A[i]=old}if(!ch)break}
 return [A.length,s.free,s.depth,crypto.createHash('sha256').update(JSON.stringify([W,H,A])).digest('hex')]}
for(const a of [[1,5,6,4,4],[12345,8,11,20,6],[949263978,10,14,35,7],[1,30,40,200,3]]) console.log(a.join(),gen(...a).join(' '));
const r=rng(1);console.log([1,2,3,4,5].map(()=>r.n()).join())
console.log('capacity',gen(1,30,40,200,3).join(' '));
