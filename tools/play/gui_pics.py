import sys,os,re,shutil,subprocess,base64,zlib
os.makedirs('/tmp/gui',exist_ok=True); shutil.copy('/home/claude/ai-startup-sit/tools/play/guns_ui.py','/tmp/gui/guns_ui.py')
raw=open('/home/claude/ai-startup-sit/.tools/raw.txt',encoding='utf8').read()
b=''.join(re.findall(r'DUMPZ ([A-Za-z0-9+/=]+)',raw)); t=zlib.decompress(base64.b64decode(b)).decode('utf8'); open('/tmp/gui/raw.txt','w',encoding='utf8').write(t+'\n')
print(len(t)); subprocess.run(['python3','/tmp/gui/guns_ui.py',sys.argv[1]]+sys.argv[2:],env={**os.environ,'NYD_ROOT':'/home/claude/ai-startup-sit'})
