"""R140: the voices of the scenes. Own voices, made from a description (nobody real is copied) with Qwen3-TTS (Apache 2.0).
voice.py design            a sample of every character -> refs/<who>.wav
voice.py speak <i> <n>     the lines of share i of n, spoken with the sample -> out/<id>.wav, out/report_<i>.json
Every take is written down again by a speech recogniser and compared with the text: the best one is kept."""
import sys,json,re,os,difflib,numpy as np,soundfile as sf,torch
D=json.load(open('assets/voice/lines.json',encoding='utf8')); torch.set_num_threads(os.cpu_count() or 4); torch.manual_seed(140)
def clean(s): return re.sub(r'[^а-яa-z0-9 ]','',s.lower().replace('ё','е')).split()
_asr=None
def heard(path):
    global _asr
    if _asr is None:
        from faster_whisper import WhisperModel
        _asr=WhisperModel('medium',device='cpu',compute_type='int8',cpu_threads=os.cpu_count() or 4)
    import librosa
    a,_=librosa.load(path,sr=16000,mono=True) # as numbers: its own reader of files does not go with the new PyAV
    return ' '.join(s.text.strip() for s in _asr.transcribe(a.astype(np.float32),language='ru',beam_size=5,condition_on_previous_text=False)[0])
def likeness(a,b): return difflib.SequenceMatcher(None,''.join(clean(a)),''.join(clean(b))).ratio()
def pitch(w,sr):
    import librosa
    f=librosa.yin(w.astype(np.float32),fmin=50,fmax=420,sr=sr,frame_length=2048); e=librosa.feature.rms(y=w.astype(np.float32),frame_length=2048)[0]; n=min(len(f),len(e)); k=e[:n]>e.max()*.25
    return float(np.median(f[:n][k])) if k.any() else 0
def trim(w,sr):
    e=np.convolve(np.abs(w),np.ones(int(sr*.02))/int(sr*.02),'same'); k=np.where(e>max(e.max()*.03,.002))[0]
    return w[max(0,k[0]-int(sr*.03)):k[-1]+int(sr*.12)] if len(k) else w
def load(name):
    from qwen_tts import Qwen3TTSModel
    return Qwen3TTSModel.from_pretrained('Qwen/Qwen3-TTS-12Hz-1.7B-'+name,device_map='cpu',dtype=torch.float32)
if sys.argv[1]=='design':
    os.makedirs('refs',exist_ok=True); m=load('VoiceDesign'); rep={}
    for who,v in D['voices'].items():
        if os.path.exists(f'refs/{who}.wav'): continue # R163: the voice is known already
        best=None
        for t in range(3):
            w,sr=m.generate_voice_design(text=v['ref'],language='Russian',instruct=v['instruct'],max_new_tokens=220); w=trim(np.asarray(w[0]),sr); sf.write('/tmp/r.wav',w,sr)
            h=heard('/tmp/r.wav'); r=likeness(v['ref'],h); p=pitch(w,sr); lo,hi=v['f0']; s=r-(0 if lo<=p<=hi else .15)
            print(who,t,'match %.2f pitch %.0f len %.1f'%(r,p,len(w)/sr),h,flush=True)
            if best is None or s>best[0]: best=(s,w,sr,r,p)
            if s>.97: break
        sf.write(f'refs/{who}.wav',best[1],best[2]); rep[who]=dict(match=round(best[3],3),pitch=round(best[4]))
    json.dump(rep,open('refs/refs.json','w'),indent=1)
else:
    i,n=int(sys.argv[2]),int(sys.argv[3]); os.makedirs('out',exist_ok=True); m=load('Base'); rep={}; prompts={}
    for k,q in enumerate(D['lines']):
        if k%n!=i: continue
        who=q['who']
        if who not in prompts: prompts[who]=m.create_voice_clone_prompt(ref_audio=f'refs/{who}.wav',ref_text=D['voices'][who]['ref'])
        best=None; words=len(q['read'])
        for t in range(5):
            w,sr=m.generate_voice_clone(text=q['read'],language='Russian',voice_clone_prompt=prompts[who],max_new_tokens=int(40+words*1.9)); w=trim(np.asarray(w[0]),sr); d=len(w)/sr; sf.write('/tmp/l.wav',w,sr)
            h=heard('/tmp/l.wav'); r=likeness(q['read'],h); rate=words/d; s=r-(0 if 7<=rate<=21 or words<14 else .12)-(.1 if d>words/7+1.6 else 0)
            print(q['id'],t,'match %.2f len %.2f signs/s %.1f |'%(r,d,rate),h,flush=True)
            if best is None or s>best[0]: best=(s,w,sr,r,h,d)
            if s>.96 and t>=1: break
        sf.write(f"out/{q['id']}.wav",best[1],best[2]); rep[q['id']]=dict(text=q['text'],heard=best[4],match=round(best[3],3),len=round(best[5],2),pitch=round(pitch(best[1],best[2])))
    json.dump(rep,open(f'out/report_{i}.json','w'),ensure_ascii=False,indent=1)
