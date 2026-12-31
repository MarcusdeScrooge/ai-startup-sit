"""R163: the second bank of words: the big jobs.  voices163.py <dir with voice/ and lines.json of branch nyd/voice3> OUT.ogg data.lua  (same treatment as voices.py)"""
import sys,json,numpy as np; from pathlib import Path
s=open(Path(__file__).with_name('voices.py')).read(); a=s.index('def read('); b=s.index('# ---------------------------------------------------------------- words')
import subprocess,re; SR=48000; g=np.random.default_rng(163); exec(s[a:b])
src=Path(sys.argv[1]); parts=[]; at=0.; T={}
for q in json.load(open(src/'lines.json',encoding='utf8'))['lines']:
    x=read(src/'voice'/(q['id']+'.wav'),1); x=band(x,70,15000)
    if q['fx'] in('radio','phone'): x=band(x,380,3000,.12); x=np.tanh(loud(x,-14)*1.7)/1.7+g.standard_normal(x.shape)*.0016
    x=limit(loud(x,-16.5)); n=int(.008*SR); x[:n]*=np.linspace(0,1,n)[:,None]; x[-n*4:]*=np.linspace(1,0,n*4)[:,None]; T[q['text']]=(round(at,3),round(len(x)/SR,3)); gap=int(.18*SR); parts+=[x,np.zeros((gap,1))]; at+=(len(x)+gap)/SR
write(Path(sys.argv[2]),np.concatenate(parts),6); open(sys.argv[3],'w',encoding='utf8').write(''.join('    ["%s"]={2,%.3f,%.3f},\n'%(k,*v) for k,v in T.items())); print('%.1f s'%at)
