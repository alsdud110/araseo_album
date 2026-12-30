// GeoNames cities500.txt -> assets/cities.bin. 사용: node tool/build_cities.mjs <cities500.txt>
// 형식(LE): "ACT2" u32 개수, i32 lon[] lat[](1e5배, 위도순), i32 인구[], 나라 코드 2바이트[], u32 이름 위치[개수+1], UTF-8 이름
import fs from 'fs';
// 한글 이름이 목록에 없거나 어색한 여행지. GeoNames 번호 기준.
const KO={12253704:'푸꾸옥',1569973:'푸꾸옥',1581298:'하이퐁',1586203:'껀터',1586896:'부온마투옷',1707267:'라푸라푸',1692192:'케손시티',1703417:'마카티',1684308:'타기그',1711005:'일로일로',1622846:'우붓',1655087:'방비엥',1653316:'사반나케트',1831142:'시아누크빌',4043909:'데데도',4038794:'이고',4038659:'타무닝',7268049:'망길라오',13527050:'가라판',2111149:'센다이',6940394:'사이타마',1849876:'도야마',1856717:'미야자키',1606250:'시라차',1611110:'촌부리',2165087:'골드코스트',2191562:'더니든',2735943:'포르투',2740637:'코임브라',734077:'테살로니키',261745:'이라클리오',3201047:'두브로브니크',311046:'이즈미르',2542997:'마라케시',2548885:'페스',2530335:'탕헤르',360995:'기자',2659994:'로잔',2990969:'낭트',2525068:'카타니아',6324729:'핼리팩스',4140963:'워싱턴',1734759:'말라카',1821263:'타이파'};
const ko=c=>KO[c[0]]??c[3].split(',').find(a=>/^[가-힣 ]+$/.test(a));
const tidy=(n,cc)=>cc==='JP'?n.replace(/\s(시|정|촌)$/,''):n;
const l=fs.readFileSync(process.argv[2],'utf8').split('\n').filter(Boolean).map(x=>x.split('\t')).filter(c=>c[8]!=='KR'&&c[7]!=='PPLX').sort((a,b)=>a[4]-b[4]);
const i32=f=>{const b=Buffer.alloc(l.length*4);l.forEach((c,i)=>b.writeInt32LE(f(c),i*4));return b};
const names=l.map(c=>Buffer.from(tidy(ko(c)||c[1],c[8]),'utf8')),off=Buffer.alloc((l.length+1)*4);let p=0;names.forEach((n,i)=>{off.writeUInt32LE(p,i*4);p+=n.length});off.writeUInt32LE(p,l.length*4);
const n=Buffer.alloc(4);n.writeUInt32LE(l.length);
const out=new URL('../assets/cities.bin',import.meta.url);
fs.writeFileSync(out,Buffer.concat([Buffer.from('ACT2'),n,i32(c=>Math.round(c[5]*1e5)),i32(c=>Math.round(c[4]*1e5)),i32(c=>+c[14]),Buffer.from(l.map(c=>c[8].padEnd(2)).join(''),'latin1'),off,...names]));
console.log(l.length,fs.statSync(out).size);
