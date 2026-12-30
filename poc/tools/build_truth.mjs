// 정답 세트 생성(Dart 구현과 독립). 단순화하지 않은 행정동 경계로 판정한다.
import fs from 'fs';
const [,, G, OUT] = process.argv;
const feats=JSON.parse(fs.readFileSync(`${G}/adm/hjd.geojson`,'utf8')).features.map(f=>{const polys=f.geometry.type==='Polygon'?[f.geometry.coordinates]:f.geometry.coordinates;
 let b=[999,999,-999,-999];for(const p of polys)for(const [x,y] of p[0]){b=[Math.min(b[0],x),Math.min(b[1],y),Math.max(b[2],x),Math.max(b[3],y)]}return{c:f.properties.sgg,polys,b}});
const inR=(x,y,r)=>{let i=false;for(let a=0,b=r.length-1;a<r.length;b=a++){const[xa,ya]=r[a],[xb,yb]=r[b];if((ya>y)!==(yb>y)&&x<(xb-xa)*(y-ya)/(yb-ya)+xa)i=!i}return i};
const find=(x,y)=>{for(const f of feats){if(x<f.b[0]||x>f.b[2]||y<f.b[1]||y>f.b[3])continue;for(const p of f.polys)if(inR(x,y,p[0])&&!p.slice(1).some(h=>inR(x,y,h)))return f.c}return ''};
let seed=20261230;const rnd=()=>{seed=(seed*1103515245+12345)&0x7fffffff;return seed/0x7fffffff};
const pick=(a,n)=>{a=[...a];for(let i=a.length-1;i>0;i--){const j=Math.floor(rnd()*(i+1));[a[i],a[j]]=[a[j],a[i]]}return a.slice(0,n)};
const ko=new Map();for(const l of fs.readFileSync(`${G}/altkr/KR.txt`,'utf8').split('\n')){const c=l.split('\t');if(c[2]==='ko'&&(!ko.has(c[1])||c[4]==='1'))ko.set(c[1],c[3])}
const kr=fs.readFileSync(`${G}/kr/KR.txt`,'utf8').split('\n').filter(Boolean).map(l=>l.split('\t'));
const adm2=new Map();for(const c of kr)if(c[7]==='ADM2')adm2.set(c[10]+'.'+c[11],ko.get(c[0])||'');
const land=[],coast=[];
for(const [set,re,n] of [['village',/^PPL/,3000],['building',/^(BLDG|RSTN|HTL|SCH|MUS|TMPL|HSP|STDM)/,3000],['mountain',/^(MT|PK|HLL)$/,1500]])
 for(const c of pick(kr.filter(c=>re.test(c[7])),n)){const t=find(+c[5],+c[4]);if(t)land.push([set,c[4],c[5],t])}
for(let i=0,k=0;k<3000&&i<20000;i++){const x=126.76+rnd()*.42,y=37.42+rnd()*.28,t=find(x,y);if(t.startsWith('11')){land.push(['seoul',y.toFixed(6),x.toFixed(6),t]);k++}}
for(const c of kr.filter(c=>/^(BCH|CAPE|HBR|PRT|PIER|ISL|PT|BAY|COVE)$/.test(c[7]))){const t=find(+c[5],+c[4]);const g=adm2.get(c[10]+'.'+c[11])||'';
 if(t)coast.push(['in',c[4],c[5],t,g,c[1]]);else if(g)coast.push(['out',c[4],c[5],'',g,c[1]])}
fs.writeFileSync(`${OUT}/land.csv`,land.map(r=>r.join(',')).join('\n'));
fs.writeFileSync(`${OUT}/coast.csv`,[...pick(coast.filter(c=>c[0]==='in'),1500),...pick(coast.filter(c=>c[0]==='out'),1500)].map(r=>r.map(s=>s.replace(/,/g,' ')).join(',')).join('\n'));
console.log('land',land.length,'coast',coast.length,'out',coast.filter(c=>c[0]==='out').length);
