// P3 증분·재개 시험. 에뮬레이터 전용(합성 사진). 사용: node sync_test.mjs <apk> [seed|sync|kill]
import {execFileSync} from 'child_process';import path from 'path';
const ADB=path.join(process.env.LOCALAPPDATA,'Android/Sdk/platform-tools/adb.exe'),P='dev.poc.photo_probe',apk=process.argv[2],part=process.argv[3];
const adb=(...a)=>{try{return execFileSync(ADB,['-e',...a],{encoding:'utf8',stdio:['ignore','pipe','pipe'],timeout:200000})}catch(e){return (e.stdout||'')+(e.stderr||'')}};
const sh=c=>adb('shell',c).trim(),sleep=ms=>new Promise(r=>setTimeout(r,ms));
if(!/ranchu|goldfish/.test(sh('getprop ro.hardware')))throw Error('에뮬레이터가 아니면 실행하지 않는다');
let k=0;const stopApp=()=>sh(`am force-stop ${P}`);
const start=(cmd,x='')=>{const tag=`t${Date.now()}_${k++}`;sh(`am start -n ${P}/.MainActivity --es cmd ${cmd} --es tag ${tag} ${x}`);return tag};
async function run(cmd,x='',wait=90000){const tag=start(cmd,x),t=Date.now();while(Date.now()-t<wait){const l=sh('logcat -d -s PROBE:I').split('\n').find(l=>l.includes(`"${tag}"`));if(l)return JSON.parse(l.slice(l.indexOf('{')));await sleep(300)}throw Error('시간 초과 '+cmd)}
const G=p=>sh(`pm grant ${P} android.permission.${p}`),R=p=>sh(`pm revoke ${P} android.permission.${p}`);
let fail=0;const ck=(n,ok,d='')=>{if(!ok)fail++;console.log(ok?'통과':'실패',n,typeof d==='string'?d:JSON.stringify(d))};
const install=()=>console.log(adb('install','-r',apk).trim().split('\n').pop());
const ids=()=>[...sh('content query --uri content://media/external/images/media --projection _id:_data').matchAll(/_id=(\d+), _data=(\S+)/g)].map(m=>[+m[1],m[2]]);
if(part==='seed'){install();
 // 부팅 직후 화면 재생성으로 명령이 두 번 실행되지 않게, 먼저 앱을 안정시킨다.
 sh(`am start -n ${P}/.MainActivity`);await sleep(6000);const n0=ids().length,want=+(process.argv[4]||600),r=await run('seed','--ei n '+want,170000);console.log(r);
 if(r.error||ids().length!==n0+want)throw Error('합성 사진 준비 실패: 이후 시험은 무효');sh(`pm uninstall ${P}`);console.log('사진',ids().length)}
if(part!=='seed'&&ids().length<300)throw Error('사진이 부족해 시험할 수 없다');
if(part==='sync'){
 install();const N=ids().length;
 let r=await run('sync');ck('권한 없음: 오류 없이 0건',r.scope==='none'&&!r.error,r);
 G('READ_MEDIA_IMAGES');stopApp();r=await run('sync');ck('최초 색인: 전부 추가',r.full&&r.added===N,{N,...r});
 r=await run('analyze');let s=await run('stats');ck('위치 권한 없음: GPS 0건, 분석은 완료',s.done===N&&s.gps===0,s);
 ck('촬영일 없는 카메라 사진을 EXIF로 보완',s.exifDate>0,{exifDate:s.exifDate,noDate:s.noDate});
 r=await run('sync');ck('변경 없음: 추가·변경 0',!r.full&&!r.added&&!r.changed&&!r.gone,r);
 const L=ids(),[a,b,c,d]=[L[0],L[1],L[2],L[3]];
 sh(`content update --uri content://media/external/images/media/${a[0]} --bind is_favorite:i:1`);
 r=await run('sync');ck('즐겨찾기만 변경: 재분석 없음',r.changed===0&&r.added===0,r);
 {const n=ids().length,o=sh(`content delete --uri content://media/external/images/media/${b[0]}`);if(ids().length!==n-1)console.log('주의: 단건 URI 삭제가 적용되지 않음',o,'→ where 방식으로 삭제'),sh(`content delete --uri content://media/external/images/media --where '_id=${b[0]}'`);if(ids().length!==n-1)throw Error('시험 준비 실패: 삭제 안 됨')}
 r=await run('sync');s=await run('stats');ck('삭제 감지 1건',r.gone===1&&s.deleted===1,r);
 sh(`cp ${d[1]} ${c[1]}`);sh(`touch ${c[1]}`);sh(`content call --uri content://media --method scan_file --arg ${c[1]}`);sh(`am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file://${c[1]}`);await sleep(1500);
 r=await run('sync');s=await run('stats');ck('내용 수정: 그 사진만 재분석 대기',s.pending===1,{r,s});
 await run('analyze');const before=await run('stats');
 R('READ_MEDIA_IMAGES');await sleep(800);G('READ_MEDIA_VISUAL_USER_SELECTED');r=await run('sync');s=await run('stats');
 ck('일부 접근으로 축소: 삭제로 처리하지 않고 숨김',r.scope==='partial'&&s.hidden>0&&s.deleted===before.deleted,{r,s});
 G('READ_MEDIA_IMAGES');stopApp();r=await run('sync');s=await run('stats');ck('권한 복구: 결과 보존, 재분석 0',s.done===before.done&&s.pending===0&&s.runs===before.runs,{r,s});
 const old=new Map(ids().map(([i,p])=>[p,i]));const pkg=(sh('pm list packages').match(/package:(\S*providers\.media\.module)/)||[])[1];
 console.log('MediaStore 초기화',pkg,sh(`pm clear ${pkg}`));stopApp();
 for(let i=0;i<60;i++){await sleep(1000);if(i===1)sh('content call --uri content://media --method scan_volume --arg external_primary');if(ids().length>=old.size)break}
 const now=ids(),moved=now.filter(([i,p])=>old.has(p)&&old.get(p)!==i).length;
 G('READ_MEDIA_IMAGES');r=await run('sync');s=await run('stats');ck('MediaStore 재구축: 지문으로 결과 재연결',r.full&&s.pending===0&&s.done===before.done,{'ID가 바뀐 사진':moved,전체:now.length,r,s});
}
if(part==='loc'){
 sh(`pm clear ${P}`);G('READ_MEDIA_IMAGES');const N=ids().length;await run('sync');await run('analyze');let s=await run('stats');ck('권한 전 GPS 0건',s.gps===0&&s.done===N);
 G('ACCESS_MEDIA_LOCATION');stopApp();let r=await run('sync');ck('위치 권한을 받으면 다시 읽기 대기',r.reread===N,r);await run('analyze');s=await run('stats');ck('GPS 반영',s.gps>0&&s.done===N,{gps:s.gps,N});
 r=await run('sync');ck('다시 읽기는 한 번뿐',r.reread===0,r);
}
if(part==='renumber'){ // DB의 ID와 버전을 바꿔 'MediaStore가 ID를 새로 매긴 상황'을 흉내 낸다(root 에뮬레이터)
 adb('root');await sleep(2500);sh(`pm clear ${P}`);G('READ_MEDIA_IMAGES');G('ACCESS_MEDIA_LOCATION');await run('sync');await run('analyze');const b=await run('stats');stopApp();
 console.log(sh(`sqlite3 /data/data/${P}/no_backup/probe.db "UPDATE asset SET id=id+1000000; UPDATE sync SET version='old'; SELECT 'ID 변경', COUNT(*) FROM asset WHERE id>1000000;"`));
 const r=await run('sync'),s=await run('stats');ck('ID가 모두 바뀌어도 결과 재연결, 재분석 0',r.relinked===b.done&&s.pending===0&&s.gps===b.gps&&s.runs===b.runs,{r,gps:s.gps});
}
if(part==='kill'){
 sh(`pm clear ${P}`);G('READ_MEDIA_IMAGES');G('ACCESS_MEDIA_LOCATION');const N=ids().length;await run('sync');const trail=[];
 for(let i=0;i<20;i++){stopApp();start('analyze','--ei workers 1');await sleep(700+Math.random()*900);stopApp();const s=await run('stats');trail.push(s.pending)}
 const mid=await run('stats');await run('analyze');const s=await run('stats');
 console.log('강제 종료마다 남은 수',trail.join(' '));ck('종료가 분석 도중에 일어남',new Set(trail).size>=5);
 ck('20회 강제 종료 후 누락 0, 중복 저장 0',s.pending===0&&s.failed===0&&s.done===N&&s.runs===N,{N,...s});
 console.log('GPS 비율',s.gps+'/'+N);
}
process.exit(fail?1:0);
