// 앱(release APK)을 에뮬레이터에서 시험한다. 합성 사진 전용이며 사진을 지우고 앱 데이터를 초기화한다.
// 다른 작업이 쓰는 에뮬레이터를 건드리지 않도록 시리얼을 직접 적고, -read-only로 켠 것에서만 돌린다.
// 사용: node tools/device_test.mjs <시리얼> <first|sync|renumber|kill>
import {execFileSync} from 'child_process';import path from 'path';
const ADB=path.join(process.env.LOCALAPPDATA,'Android/Sdk/platform-tools/adb.exe'),P='com.araseoalbum.app',serial=process.argv[2],part=process.argv[3];
if(!/^emulator-\d+$/.test(serial||'')||!['first','sync','renumber','kill'].includes(part))throw Error('사용: node tools/device_test.mjs <시리얼> <first|sync|renumber|kill>');
const adb=(...a)=>{try{return execFileSync(ADB,['-s',serial,...a],{encoding:'utf8',stdio:['ignore','pipe','pipe'],timeout:120000})}catch(e){return (e.stdout||'')+(e.stderr||'')}};
const sh=c=>adb('shell',c).trim(),sleep=ms=>new Promise(r=>setTimeout(r,ms));
if(!/ranchu|goldfish/.test(sh('getprop ro.hardware')))throw Error('에뮬레이터가 아니면 실행하지 않는다');
const others=sh('pm list packages -3').split('\n').map(l=>l.replace('package:','').trim()).filter(p=>p&&p!==P&&p!=='dev.poc.photo_probe');
if(others.length&&process.env.ALLOW_SHARED!=='read-only')throw Error(`다른 앱이 설치돼 있다(${others.length}개). -read-only로 켠 에뮬레이터가 맞으면 ALLOW_SHARED=read-only를 붙인다`);
if(sh('id -u')!=='0'){adb('root');await sleep(2500)}
const DB=`/data/data/${P}/no_backup/album.db`,sql=q=>sh(`sqlite3 -cmd '.timeout 5000' ${DB} "${q}"`);
const stop=()=>sh(`am force-stop ${P}`),open=()=>sh(`am start -n ${P}/.MainActivity`),G=p=>sh(`pm grant ${P} android.permission.${p}`),R=p=>sh(`pm revoke ${P} android.permission.${p}`);
let fail=0;const ck=(n,ok,d='')=>{if(!ok)fail++;console.log(ok?'통과':'실패',n,JSON.stringify(d))};
const ids=()=>[...sh('content query --uri content://media/external/images/media --projection _id:_data').matchAll(/_id=(\d+), _data=(\S+)/g)].map(m=>[+m[1],m[2]]);
const st=()=>{const v=sql("SELECT SUM(visibility=0),SUM(visibility=1),SUM(visibility=2),SUM(visibility=0 AND latitude IS NOT NULL),SUM(visibility=0 AND taken_at IS NULL),SUM(visibility=0 AND taken_from_file),(SELECT COUNT(*) FROM stages JOIN assets ON id=asset_id WHERE visibility=0 AND stage=1 AND state=1),(SELECT COUNT(*) FROM stages JOIN assets ON id=asset_id WHERE visibility=0 AND state=0),(SELECT COUNT(*) FROM stages WHERE stage=1 AND state=2),(SELECT SUM(attempts) FROM stages WHERE stage=1),(SELECT COALESCE(SUM(generation),0) FROM sync_points WHERE scope IS NOT NULL),SUM(visibility=0 AND place_id IS NOT NULL) FROM assets").split('|').map(Number);return Object.fromEntries(['visible','hidden','deleted','gps','noDate','fromFile','done','pending','failed','attempts','gen','placed'].map((k,i)=>[k,v[i]]))};
async function until(f,ms=60000){const t=Date.now();let s;while(Date.now()-t<ms){s=st();if(f(s))return{ok:true,ms:Date.now()-t,...s};await sleep(400)}return{ok:false,...s}}
const N=()=>ids().length,finished=n=>s=>s.visible===n&&s.pending===0&&s.done+s.failed===n;
async function fresh(...grants){sh(`pm clear ${P}`);for(const g of grants)G(g);open();await sleep(2500);stop();sql("INSERT OR REPLACE INTO settings VALUES('started','1')")}
if(ids().length<300)throw Error('사진이 부족하다');
if(part==='first'){
 await fresh('READ_MEDIA_IMAGES');const n=N();open();let s=await until(finished(n));ck('위치 권한 없이 최초 색인과 분석',s.ok&&s.gps===0,{n,...s});
 stop();G('ACCESS_MEDIA_LOCATION');open();s=await until(x=>x.gps>0&&x.pending===0);ck('위치 권한을 받으면 GPS와 장소가 채워진다',s.ok&&s.done===n&&s.placed===s.gps,s);
 const a=s.attempts;stop();open();await sleep(4000);s=st();ck('다시 열어도 재분석 없음',s.attempts===a,{a,now:s.attempts});
 ck('촬영일을 파일에서 보완',s.fromFile>0,{fromFile:s.fromFile,noDate:s.noDate});
 ck('INTERNET 권한 없음',!/android.permission.INTERNET/.test(sh(`dumpsys package ${P}`)));
}
if(part==='sync'){
 await fresh('READ_MEDIA_IMAGES','ACCESS_MEDIA_LOCATION');let n=N();open();let s=await until(finished(n));ck('준비',s.ok,s);
 const L=ids(),del=L[1],mod=L[2],src=L[3];
 sh(`content delete --uri content://media/external/images/media --where '_id=${del[0]}'`);if(N()!==n-1)throw Error('준비 실패: 삭제 안 됨');
 s=await until(x=>x.deleted===1,20000);ck('앱이 켜진 채 삭제 감지',s.ok&&s.visible===n-1,s);
 const m0=sql(`SELECT modified_at,size FROM assets WHERE platform_id='${mod[0]}'`);
 stop();sh(`cp ${src[1]} ${mod[1]}`);sh(`touch ${mod[1]}`);sh('content call --uri content://media --method scan_volume --arg external_primary');await sleep(1500);
 const g=st();open();s=await until(x=>x.pending===0&&x.gen!==g.gen,20000);const m1=sql(`SELECT modified_at,size FROM assets WHERE platform_id='${mod[0]}'`);ck('꺼진 동안 바뀐 사진만 다시 분석',s.ok&&m0!==m1&&s.done===n-1&&s.visible===n-1,{m0,m1,...s});
 const add=mod[1].replace(/[^/]+$/,'added_1.jpg');sh(`cp ${src[1]} ${add}`);sh('content call --uri content://media --method scan_volume --arg external_primary');s=await until(finished(n),20000);ck('앱이 켜진 채 추가 감지',s.ok,s);
 stop();R('READ_MEDIA_IMAGES');G('READ_MEDIA_VISUAL_USER_SELECTED');open();s=await until(x=>x.hidden>0,20000);ck('일부 접근: 삭제가 아니라 숨김',s.ok&&s.deleted===1,s);
 const a=s.attempts;stop();G('READ_MEDIA_IMAGES');open();s=await until(finished(n),20000);ck('권한 복구: 재분석 없이 결과 복원',s.ok&&s.attempts===a,s);
}
if(part==='renumber'){
 await fresh('READ_MEDIA_IMAGES','ACCESS_MEDIA_LOCATION');const n=N();open();let s=await until(finished(n));ck('준비',s.ok,s);stop();
 sql("UPDATE assets SET platform_id=platform_id+1000000; UPDATE sync_points SET version='old'");const before=sql('SELECT SUM(id) FROM assets'),a=s.attempts;
 open();s=await until(x=>x.visible===n&&x.gen>0&&+sql('SELECT COUNT(*) FROM assets WHERE CAST(platform_id AS INTEGER)<1000000')===n,30000);await sleep(1500);
 ck('ID가 모두 바뀌어도 앱 번호와 결과 유지',s.ok&&sql('SELECT SUM(id) FROM assets')===before&&st().attempts===a,{...s,rows:sql('SELECT COUNT(*) FROM assets')});
}
if(part==='kill'){
 await fresh('READ_MEDIA_IMAGES','ACCESS_MEDIA_LOCATION');const n=N(),trail=[];
 for(let i=0;i<15;i++){open();await sleep(900+Math.random()*900);stop();const s=st();trail.push(s.pending)}
 console.log('강제 종료 뒤 남은 수',trail.join(' '));ck('종료가 처리 도중에 일어남',new Set(trail).size>=5);
 open();const s=await until(finished(n));ck('15회 강제 종료 뒤 누락·중복 없음',s.ok&&+sql('SELECT COUNT(*) FROM assets')===n&&s.failed===0,{n,...s});
 ck('DB 무결성',sql('PRAGMA integrity_check')==='ok');
}
process.exit(fail?1:0);
