"""기준을 올린 태그를, 첫 판정에서 보지 않은 test 사진으로 다시 확인하는 그림을 만든다. 2026-12-30 판정에 쓴 그대로다.
사용법: python unseen_check.py <작업 폴더> <새 tags.json>  (첫 기준의 파일은 <작업 폴더>/work/tags_round1.json)"""
import sys, json, base64, random
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
root=Path(sys.argv[1]); z=np.load(root/'work/hy_test.npz'); ids=[str(i) for i in z['ids']]
q=np.round(z['v']/np.abs(z['v']).max(1,keepdims=True)*127); q/=np.linalg.norm(q,axis=1,keepdims=True)
def hits(p):
    tags=json.loads(Path(p).read_text(encoding='utf8'))['tags']
    h={t['key']:q@(np.frombuffer(base64.b64decode(t['vector']),np.int8)*t['scale'])>=t['threshold'] for t in tags}
    for t in tags:
        for u in t.get('unless',[]): h[t['key']]=h[t['key']]&~h[u]
    return h
old,new=hits(root/'work/tags_round1.json'),hits(sys.argv[2]); W=150; picks={}
for k in ['person','selfie','mountain','sky','building','animal','sports','screenshot']:
    a=list(np.flatnonzero(old[k])); seen=set(random.Random(k+'final').sample(a,min(50,len(a))))
    h=[i for i in np.flatnonzero(new[k]) if i not in seen]; p=random.Random(k+'2').sample(h,min(50,len(h))); picks[k]=[ids[i] for i in p]
    im=Image.new('RGB',(10*W,5*W),'white'); d=ImageDraw.Draw(im)
    for n,i in enumerate(p):
        t=Image.open(root/f'images/{ids[i]}.jpg').convert('RGB'); t.thumbnail((W-4,W-4)); im.paste(t,(n%10*W,n//10*W)); d.rectangle((n%10*W,n//10*W,n%10*W+18,n//10*W+12),fill='white'); d.text((n%10*W+2,n//10*W),str(n+1),fill='red')
    im.save(root/f'sheets/r2_{k}.jpg',quality=88); print(k,'unseen hits',len(h),'shown',len(p))
json.dump(picks,open(root/'work/round2.json','w'))
