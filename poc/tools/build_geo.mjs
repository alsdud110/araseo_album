// 원자료(GeoJSON/GeoNames) -> 앱용 바이너리. 사용: node build_geo.mjs <원자료폴더> <출력폴더>
// 형식(LE): "AGEO" u32 버전 u32 구역수, 구역마다: str code,str name,str parent,u16 링수, 링마다 u32 점수, i32 lon*1e5, i32 lat*1e5 ...
import fs from 'fs';
const [,, G, OUT] = process.argv;
class W{constructor(){this.b=[]}u16(v){const x=Buffer.alloc(2);x.writeUInt16LE(v);this.b.push(x)}u32(v){const x=Buffer.alloc(4);x.writeUInt32LE(v);this.b.push(x)}
 str(s){const x=Buffer.from(s??'','utf8');this.u16(x.length);this.b.push(x)}i32s(a){const x=Buffer.alloc(a.length*4);a.forEach((v,i)=>x.writeInt32LE(v,i*4));this.b.push(x)}out(f){fs.writeFileSync(f,Buffer.concat(this.b));return fs.statSync(f).size}}
const rd=f=>JSON.parse(fs.readFileSync(f,'utf8'));
function layer(feats,map,file){const w=new W();w.b.push(Buffer.from('AGEO'));w.u32(1);
 const fs2=feats.filter(f=>f.geometry);w.u32(fs2.length);
 for(const f of fs2){const [c,n,p]=map(f.properties);const polys=f.geometry.type==='Polygon'?[f.geometry.coordinates]:f.geometry.coordinates;
  const rings=polys.flat();w.str(c);w.str(n);w.str(p);w.u16(rings.length);
  for(const r of rings){w.u32(r.length);w.i32s(r.flatMap(([x,y])=>[Math.round(x*1e5),Math.round(y*1e5)]))}}
 console.log(file,fs2.length,w.out(`${OUT}/${file}`))}
layer(rd(`${G}/out/sgg_20.geojson`).features,p=>[p.sgg,p.sggnm,p.sidonm],'kr_sgg.bin');
// 표기 재정의: 데이터 기본값을 그대로 쓰지 않는다
const NAME={CHN:'중국',PRK:'북한',TWN:'대만',HKG:'홍콩',MAC:'마카오'}, ISO={TWN:'TW'};
const iso=p=>ISO[p.ADM0_A3]??(p.ISO_A2_EH!=='-99'?p.ISO_A2_EH:p.ADM0_A3);
// 2,000km² 미만 국가는 단순화하지 않은 경계를 쓰고 앞에 둔다(바티칸 등이 이웃 나라에 묻히지 않게)
const small=rd(`${G}/b/small.geojson`).features.filter(f=>f.geometry),ids=new Set(small.map(f=>f.properties.ADM0_A3));
layer([...small,...rd(`${G}/b/c0.geojson`).features.filter(f=>!ids.has(f.properties.ADM0_A3))],p=>[iso(p),NAME[p.ADM0_A3]??(p.NAME_KO||p.NAME),''],'country.bin');
layer(rd(`${G}/b/a1.geojson`).features.filter(f=>f.properties.iso_a2!=='KR'),p=>[p.iso_3166_2??'',p.name_ko||p.name||'',/^CN-TW$/.test(p.iso_a2)?'TW':(p.iso_a2??'')],'admin1.bin');
// 해외 도시: 위도순 정렬. 한글 별칭은 언어 표시가 없는 목록에서 첫 번째 한글 이름을 쓴다(품질 미보장)
const cities=fs.readFileSync(`${G}/c500/cities500.txt`,'utf8').split('\n').filter(Boolean).map(l=>l.split('\t')).filter(c=>c[8]!=='KR'&&c[7]!=='PPLX')
 .map(c=>({n:c[3].split(',').find(a=>/^[가-힣 ]+$/.test(a))||c[1],lat:+c[4],lon:+c[5],cc:c[8],pop:+c[14]})).sort((a,b)=>a.lat-b.lat);
const w=new W();w.b.push(Buffer.from('ACTY'));w.u32(1);w.u32(cities.length);
for(const c of cities){w.i32s([Math.round(c.lon*1e5),Math.round(c.lat*1e5),c.pop]);w.str(c.cc);w.str(c.n)}
console.log('cities.bin',cities.length,w.out(`${OUT}/cities.bin`));
